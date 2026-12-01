#' Configure Gmail authentication for the bot account
#'
#' Configures gmailr with the bot's OAuth credentials and token cache. Must be
#' called once per session before any email is sent; both the failure and
#' alert senders assume auth is already configured.
#'
#' @return Invisibly NULL; called for its side effect.

init_email <- function() {
  gmailr::gm_auth_configure(
    path = "\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\data\\gmailr\\credentials.json")
  gmailr::gm_auth(email = "umar.data.bot@gmail.com",
                  cache = "\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\.secret")
}


#' Email an operational failure to the maintainer
#'
#' Sends a plain-text failure notice to the maintainer address. Wrapped so a
#' send failure (e.g. auth problem) is caught and logged rather than masking
#' the original error. Requires `init_email()` to have run.
#'
#' @param msg Character message describing the failure.
#'
#' @return Invisibly NULL; called for its side effect.
send_failure_email <- function(msg) {
  tryCatch({
    email <- gmailr::gm_mime() |>
      gmailr::gm_to("maja.zaloznik@gmail.com") |>
      gmailr::gm_subject("[UMAR-BOT] Eurostat metabase ingest FAILED") |>
      gmailr::gm_text_body(sprintf("%s  on  %s\n\n%s",
                                   Sys.time(), Sys.info()[["nodename"]], msg))
    gmailr::gm_send_message(email)
  }, error = function(e) message("email send failed: ", conditionMessage(e)))
}


#' Build the HTML body for a subscriber's alert email
#'
#' Formats one subscriber's matched change rows into a monospace HTML table,
#' with a listing of specifically removed levels and a rename hint on any
#' removed dataset.
#'
#' @param con Database connection object (needed for the removed-levels lookup)
#' @param rows A data frame of this subscriber's matched change rows.
#' @param sid Snapshot identifier.
#'
#' @return A single character string of HTML for the email body.
format_alert_body <- function(con, rows, sid) {
  out <- c(sprintf("Eurostat strukturne spremembe — snapshot %s, %s\n",
                   format(sid), format(Sys.time(), "%Y-%m-%d %H:%M")))

  tbl <- rows[, c("dataset", "event", "dim_changes", "level_added", "level_removed")]
  tbl[] <- lapply(tbl, function(c) ifelse(is.na(c), "", as.character(c)))
  colnames(tbl) <- c("tabela", "dogodek", "dim_spremembe", "level_dodan", "level_izbrisan")
  out <- c(out, paste(knitr::kable(tbl, align = "l", format = "pipe", row.names = TRUE), collapse = "\n"))

  # hint for removed datasets — the rename case we can't yet link automatically
  removed <- rows[rows$event == "dataset_removed", "dataset"]
  if (length(removed))
    out <- c(out, sprintf(
      "\nNote: %s tabela izbrisana. Mogoče so jo preimenovali, preveri na Eurostatu.",
      paste(unique(removed), collapse = ", ")))
  # removed levels
  removed <- UMARaccessR::sql_get_eurostat_removed_levels_from_snapshot(
    con, sid, unique(rows$dataset), "eurostat")

  if (nrow(removed))
    out <- c(out, "\nIzbrisani levelsi (lahko breaknejo poizvedbe, ki jih izrecno uporabljajo):",
             sprintf("  %s / %s: %s", removed$dataset, removed$dim, removed$removed))
  out <- c(out,
           "\n\nTvoj Umar Data Bot &#129302;")
  paste(out, collapse = "\n")
}



#' Send per-subscriber alert emails for a snapshot
#'
#' Filters the run's changes to each subscriber and sends one digest email per
#' affected subscriber, containing only their matched datasets. Sends nothing
#' to subscribers with no matches. Requires `init_email()` to have run.
#'
#' @param con Database connection object
#' @param alerts A data frame of change rows for the current snapshot.
#' @param sid Snapshot identifier.
#'
#' @return Invisibly, the number of emails sent.
send_alerts_perperson <- function(con, alerts, sid) {
  matched <- filter_alerts(con, alerts)
  if (nrow(matched) == 0) {
    message("no subscribers matched this run's changes")
    return(invisible(0))
  }

  emails <- unique(matched$email)
  sent <- 0
  for (addr in emails) {
    rows <- matched[matched$email == addr, ]
    rownames(rows) <- seq(nrow(rows))
    body <- format_alert_body(con, rows, sid)
    ok <- send_subscriber_email(addr, sprintf(
      "[Umar-Data-Bot] Eurostat strukturne spremembe - st. spremenjenih tabel: %d",
      length(unique(rows$dataset))), body)
    if (ok) sent <- sent + 1
  }
  message(sprintf("sent %d/%d subscriber emails", sent, length(emails)))
  invisible(sent)
}



#' Send one monospace HTML email to a subscriber
#'
#' Shared by the structural and new-period alert streams. Failures are caught
#' and logged so one bad address does not stop the rest of the run. Requires
#' `init_email()` to have run.
#'
#' @param addr Character recipient address.
#' @param subject Character subject line.
#' @param body Character body; rendered with explicit line breaks and a plain-text alternative.
#'
#' @return TRUE if sent, FALSE otherwise.
send_subscriber_email <- function(addr, subject, body) {
  # explicit layout so nothing depends on <pre> surviving the recipient's
  # client or mail gateway: newlines -> <br>, spaces -> &nbsp;
  html <- gsub("\n", "<br>", gsub(" ", "&nbsp;", body, fixed = TRUE), fixed = TRUE)
  html <- sprintf(
    "<div style=\"font-family:Consolas,'Courier New',monospace;font-size:13px\">%s</div>",
    html)
  text <- gsub("&#129302;", "\U0001F916", body, fixed = TRUE)   # entity is HTML-only

  tryCatch({
    msg <- gmailr::gm_mime() |>
      gmailr::gm_to(addr) |>
      gmailr::gm_subject(subject) |>
      gmailr::gm_text_body(text) |>
      gmailr::gm_html_body(html)
    gmailr::gm_send_message(msg)
    TRUE
  }, error = function(e) {
    message(sprintf("send to %s failed: %s", addr, conditionMessage(e)))
    FALSE
  })
}


#' Build the body for a subscriber's new-period email
#'
#' @param rows A data frame of this subscriber's matched new-period rows
#'   (`dataset`, `new_periods`).
#' @param sid Snapshot identifier.
#'
#' @return A single character string for the email body.
format_period_body <- function(rows, sid) {
  tbl <- rows[, c("dataset", "new_periods")]
  colnames(tbl) <- c("tabela", "novo_obdobje")
  paste(c(
    sprintf("Eurostat nova obdobja — snapshot %s, %s\n",
            format(sid), format(Sys.time(), "%Y-%m-%d %H:%M")),
    paste(knitr::kable(tbl, align = "l", format = "pipe", row.names = TRUE),
          collapse = "\n"),
    "\nObdobje je odprto takoj, ko ga Eurostat doda v tabelo; podatki za posamezne",
    "države lahko še prihajajo.",
    "\n\nTvoj Umar Data Bot &#129302;"), collapse = "\n")
}


#' Send per-subscriber new-period emails for a snapshot
#'
#' Sends one email per subscriber with `periods = TRUE` whose datasets (directly,
#' via a folder, or via '*') gained a new time period in this snapshot. Separate
#' from the structural email so the two can be filtered and prioritised
#' independently. Requires `init_email()` to have run.
#'
#' @param con Database connection object
#' @param new_periods A data frame of new-period rows for the current snapshot.
#' @param sid Snapshot identifier.
#'
#' @return Invisibly, the number of emails sent.
send_period_alerts <- function(con, new_periods, sid) {
  matched <- filter_period_alerts(con, new_periods)
  if (nrow(matched) == 0) {
    message("no subscribers matched this run's new periods")
    return(invisible(0))
  }
  emails <- unique(matched$email)
  sent <- sum(vapply(emails, function(addr) {
    rows <- matched[matched$email == addr, ]
    rownames(rows) <- seq(nrow(rows))
    send_subscriber_email(addr, sprintf(
      "[Umar-Data-Bot] Eurostat nova obdobja - st. tabel: %d",
      length(unique(rows$dataset))), format_period_body(rows, sid))
  }, logical(1)))
  message(sprintf("sent %d/%d period emails", sent, length(emails)))
  invisible(sent)
}
