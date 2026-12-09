#' ECB admin tasks. source() this file, then call what you need; nothing runs
#' on source. Every call is logged to logs/ECB-admin.log.
#' options are:
#' 1. ecb_add_series(series_key)   structure + data for a new series
#' 2. ecb_update_series(series_key)
#' 3. delete_latest_vintages(table_id) / delete_table(table_id)
#' To stop tracking a series without deleting it, set series.live = FALSE.

source("R/common/admin-common.R")

#' Run an ECB admin action
#'
#' Thin wrapper around [admin_do()] with `source = "ECB"`.
#'
#' @param ... passed to [admin_do()] after `source`.
#' @keywords internal
ecb_do <- function(...) admin_do("ECB", ...)

#' Add a new ECB series
#'
#' Imports the structure for one series (creating its dataflow table if
#' needed), then its data. From then on the daily run picks it up.
#'
#' @param series_key ECB series key, e.g. "FM.M.U2.EUR.RT.MM.EURIBOR3MD_.HSTA".
#'
#' @return the result of `ECB_import_data_points()`, invisibly.
#' @keywords internal
ecb_add_series <- function(series_key) {
  con <- platform_con(); on.exit(DBI::dbDisconnect(con))
  ECBfetchR::fix_ecb_url()
  ecb_do(paste("add series", series_key), {
    ECBfetchR::ECB_import_structure(series_key, con)
    UmarDataBotR::log_msg("structure imported")
    res <- ECBfetchR::ECB_import_data_points(series_key, con)
    UmarDataBotR::log_msg("%d new vintage(s), %d new data point(s)",
                          res$new_vintages, res$new_datapoints)
    res
  })
}

#' Update one ECB series
#'
#' @param series_key ECB series key.
#'
#' @return the result of `ECB_import_data_points()`, invisibly.
#' @keywords internal
ecb_update_series <- function(series_key) {
  con <- platform_con(); on.exit(DBI::dbDisconnect(con))
  ECBfetchR::fix_ecb_url()
  ecb_do(paste("update series", series_key), {
    res <- ECBfetchR::ECB_import_data_points(series_key, con)
    UmarDataBotR::log_msg("%d new vintage(s), %d new data point(s)",
                          res$new_vintages, res$new_datapoints)
    if (res$new_vintages > 0) {
      # ECB tables are dataflows: the table code is the key's first part
      table_id <- UMARaccessR::sql_get_table_id_from_table_code(con, sub("\\..*", "", series_key))
      UMARimportR::vintage_cleanup(con, table_id, schema = "platform")
    }
    res
  })
}
