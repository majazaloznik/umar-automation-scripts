#' Classify alert rows as breaking or not
#'
#' A change is breaking if it can break an existing query: a removed dataset,
#' any dimension change, or a removed level. Added levels and added datasets
#' are not breaking.
#'
#' @param alerts A data frame of change rows as returned by
#'   `UMARaccessR::sql_get_eurostat_metabase_changes_from_snapshot`.
#'
#' @return A logical vector, one element per input row, TRUE where breaking.
is_breaking <- function(alerts) {
  alerts$event == "dataset_removed" |
    (!is.na(alerts$dim_changes)) |                             # any dim added/removed
    (!is.na(alerts$level_removed) & alerts$level_removed > 0)
}


#' Match per-dataset rows to subscribers
#'
#' Shared matching for both alert streams. For each subscription row: '*'
#' matches every row, a folder matches rows whose dataset lies beneath it in the
#' current TOC tree (each distinct folder is resolved once per call), and a
#' dataset code matches exactly. An optional `keep` function then filters each
#' subscription's hits (e.g. by scope).
#'
#' @param con Database connection object
#' @param rows A data frame with a `dataset` column (change rows or new-period rows).
#' @param subs A data frame of subscriptions with `email`, `dataset`, `kind`, and
#'   any columns `keep` needs.
#' @param keep Optional function `(sub_row, hits) -> hits` applied per subscription.
#'
#' @return A data frame of matched rows with a leading `email` column; empty if
#'   nothing matched.
match_subscribers <- function(con, rows, subs, keep = NULL) {
  if (nrow(subs) == 0 || nrow(rows) == 0) return(data.frame())

  folder_codes <- unique(subs$dataset[subs$kind == "folder"])
  folder_map <- stats::setNames(lapply(folder_codes, function(fc) {
    UMARaccessR::sql_resolve_eurostat_folder_datasets(con, fc, "eurostat")$code
  }), folder_codes)

  matched <- do.call(rbind, lapply(seq_len(nrow(subs)), function(i) {
    s <- subs[i, ]
    hits <-
      if (s$dataset == "*") {
        rows
      } else if (s$kind == "folder") {
        rows[rows$dataset %in% folder_map[[s$dataset]], ]
      } else {
        rows[rows$dataset == s$dataset, ]
      }
    if (!is.null(keep)) hits <- keep(s, hits)
    if (nrow(hits) == 0) return(NULL)
    cbind(email = s$email, hits)
  }))

  if (is.null(matched)) return(data.frame())
  unique(matched)
}


#' Filter structural-change rows to each subscriber
#'
#' Subscribers with scope 'none' are excluded. A 'breaking' scope keeps only
#' breaking rows; 'all' keeps everything for the matched datasets.
#'
#' @param con Database connection object
#' @param alerts A data frame of change rows for the current snapshot.
#'
#' @return A data frame of matched rows with a leading `email` column, one row
#'   per (subscriber, affected dataset); empty if nothing matched.
filter_alerts <- function(con, alerts) {
  subs <- DBI::dbGetQuery(con,
                          "SELECT email, dataset, scope, kind FROM eurostat.subscription WHERE scope <> 'none'")
  if (nrow(alerts) == 0) return(data.frame())
  alerts$breaking <- is_breaking(alerts)
  match_subscribers(con, alerts, subs, keep = function(s, hits) {
    if (s$scope == "breaking") hits[hits$breaking, ] else hits
  })
}


#' Filter new-period rows to each subscriber
#'
#' Only subscriptions with `periods = TRUE` are considered; scope is irrelevant
#' here (a subscriber can have scope 'none' and still receive period alerts).
#'
#' @param con Database connection object
#' @param new_periods A data frame of new-period rows (`dataset`, `new_periods`)
#'   for the current snapshot.
#'
#' @return A data frame of matched rows with a leading `email` column; empty if
#'   nothing matched.
filter_period_alerts <- function(con, new_periods) {
  subs <- DBI::dbGetQuery(con,
                          "SELECT email, dataset, kind FROM eurostat.subscription WHERE periods")
  match_subscribers(con, new_periods, subs)
}
