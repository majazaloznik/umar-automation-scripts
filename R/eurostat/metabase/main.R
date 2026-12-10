#' Run the Eurostat metabase structure monitor
#'
#' Entry point called by the scheduled batch job. Connects, takes a singleton
#' advisory lock, configures email, refreshes subscriptions, ingests the
#' metabase, and — if the structure changed — sends per-subscriber structural
#' alerts and new-period alerts. Every stage is wrapped so failures email the maintainer and are
#' recorded in the log rather than failing silently.
#'
#' @return Invisibly, the ingest result list.
main <- function() {
  con <- DBI::dbConnect(RPostgres::Postgres(),
                        dbname = "platform", host = "localhost", port = 5432,
                        user = "postgres", password = Sys.getenv("PG_PG_PSW"),
                        client_encoding = "utf8")
  on.exit(DBI::dbDisconnect(con), add = TRUE)

  if (!DBI::dbGetQuery(con,
                       "SELECT pg_try_advisory_lock(hashtext('eurostat_metabase_ingest'))")[[1]]) {
    message("another ingest holds the lock; exiting"); return(invisible())
  }

  init_email()
  # a bad sheet keeps the previous subscriptions in the database and emails the
  # maintainer, but must not stop the monitoring itself
  tryCatch(
    load_subscriptions(con),
    error = function(e) {
      send_failure_email(sprintf("subscription sheet not loaded, previous subscriptions kept: %s",
                                 conditionMessage(e)))
      warning("subscription sheet not loaded: ", conditionMessage(e), call. = FALSE)
    })
  subscribe_bot_to_ingested(con)      # bot's own dependency subscriptions, after the Excel load

  # --- TOC ingest: keeps the folder tree fresh for resolution. Isolated so a
  #     TOC failure emails the maintainer but does NOT block metabase alerts. ---
  tryCatch(
    ingest_toc(con),
    error = function(e) {
      send_failure_email(sprintf("TOC ingest failed: %s", conditionMessage(e)))
      # swallow — do not re-raise: metabase monitoring must continue
    })


  res <- tryCatch(
    ingest(con),
    error = function(e) { send_failure_email(conditionMessage(e)); stop(e) })

  if (identical(res$status, "unchanged")) {
    message("unchanged since last run; exiting")
    return(invisible(res))
  }

  if (isTRUE(res$rolled_back))
    warning(sprintf("metabase reverted to a previously-seen structure (snapshot %s)",
                    format(res$snapshot_id)))
  message(sprintf("ingested snapshot %s: %d rows", format(res$snapshot_id), res$n_rows))

  # Two independent alert streams off the same snapshot. Each is isolated so a
  # failure in one does not block the other; failures are re-raised together at
  # the end so the run still errors visibly in the log.
  sid <- res$snapshot_id
  failed <- character(0)

  tryCatch(
    send_alerts_perperson(con,
                          UMARaccessR::sql_get_eurostat_metabase_changes_from_snapshot(con, sid, "eurostat"),
                          sid),
    error = function(e) {
      send_failure_email(sprintf("structural alert stage failed for snapshot %s: %s",
                                 format(sid), conditionMessage(e)))
      failed <<- c(failed, paste("structural:", conditionMessage(e)))
    })

  tryCatch(
    send_period_alerts(con,
                       UMARaccessR::sql_get_eurostat_new_periods_from_snapshot(con, sid, "eurostat"),
                       sid),
    error = function(e) {
      send_failure_email(sprintf("period alert stage failed for snapshot %s: %s",
                                 format(sid), conditionMessage(e)))
      failed <<- c(failed, paste("periods:", conditionMessage(e)))
    })

  if (length(failed))
    stop(paste(c("alert stage(s) failed:", failed), collapse = "\n  "))

  invisible(res)
}
