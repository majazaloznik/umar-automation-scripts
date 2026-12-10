#' Eurostat admin tasks. source() this file, then call what you need; nothing
#' runs on source. Every call is logged to logs/EUROSTAT-admin.log.
#' options are:
#' 1. eurostat_add_table(code)
#' 2. eurostat_update_table(code)
#' 3. delete_latest_vintages(table_id)
#' 4. delete_table(table_id)

source("R/common/admin-common.R")

#' Run a Eurostat admin action
#'
#' Thin wrapper around [admin_do()] with `source = "EUROSTAT"`.
#'
#' @param ... passed to [admin_do()] after `source`.
#' @keywords internal
eurostat_do <- function(...) admin_do("EUROSTAT", ...)

#' Add a new Eurostat table (structure only)
#'
#' Follow with [eurostat_update_table()] to load the data.
#'
#' @param code Eurostat dataset code, e.g. "irt_lt_mcby_m".
#' @param all_levels logical. `FALSE` (default) lets you select the dimension levels to import.
#' @param keep_vintage logical, passed to `EUROSTAT_import_structure()`.
#'
#' @return the result of `EUROSTAT_import_structure()`, invisibly.
#' @keywords internal
eurostat_add_table <- function(code, all_levels = FALSE, keep_vintage = FALSE) {
  con <- platform_con(); on.exit(DBI::dbDisconnect(con))
  eurostat_do(paste("add table", code), {
    res <- EUROSTATfetchR::EUROSTAT_import_structure(con, code, source_id = 7, schema = "platform",
                                                     all_levels = all_levels,
                                                     keep_vintage = keep_vintage)
    UmarDataBotR::log_msg("structure imported: %s", toString(names(res)))
    res
  })
}

#' Update one Eurostat table
#'
#' Imports the data points for one table, then removes redundant vintages.
#'
#' @param code Eurostat dataset code.
#' @param refresh_mat_view logical
#'
#' @return the result of `EUROSTAT_import_data_points()`, invisibly.
#' @keywords internal
eurostat_update_table <- function(code, refresh_mat_view = FALSE) {
  con <- platform_con(); on.exit(DBI::dbDisconnect(con))
  eurostat_do(paste("update table", code), {
    table_id <- UMARaccessR::sql_get_table_id_from_table_code(con, code)
    if (is.na(table_id)) stop("Unknown table code: ", code, call. = FALSE)
    res <- EUROSTATfetchR::EUROSTAT_import_data_points(code, con, schema = "platform")
    UmarDataBotR::log_msg("%s: %d new vintage(s), %d new data point(s)",
                          code, res$new_vintages, res$new_datapoints)
    if (res$new_vintages > 0) {
      UMARimportR::vintage_cleanup(con, table_id = table_id, schema = "platform")
      if (refresh_mat_view)
        DBI::dbExecute(con, "REFRESH MATERIALIZED VIEW views.mat_latest_data_points")
    }
    res
  })
}
