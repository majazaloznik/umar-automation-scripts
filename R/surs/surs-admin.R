#' SURS admin tasks. source() this file, then call what you need; nothing runs
#' on source. Every call is logged to logs/SURS-admin.log.
#' options are:
#' 1. surs_add_table(code_no)
#' 2. surs_update_table(code_no)
#' 3. delete_latest_vintages(table_id)
#' 4. delete_table(table_id)
#' 5. archive_table(table_id), then surs_add_table(code_no): SURS changed the structure
#'
#' Archived SURS table with no time dimension defined: run
#' debugonce(SURSfetchR:::get_table_levels_from_px), set
#' mtd$variables[[i]]$time <- TRUE for the time dimension, and continue.

source("R/common/admin-common.R")

#' Run a SURS admin action
#'
#' Thin wrapper around [admin_do()] with `source = "SURS"`.
#'
#' @param ... passed to [admin_do()] after `source`.
#' @keywords internal
surs_do <- function(...) admin_do("SURS", ...)

#' Add a new SURS table (structure only)
#'
#' Imports the structure for one SURS table. Follow with [surs_update_table()]
#' to load the data.
#'
#' @param code_no SURS table code, e.g. "0419001S".
#' @param all_levels logical. `FALSE` (default) lets you select the dimension levels to import.
#'
#' @return the result of `SURS_import_structure()`, invisibly.
#' @keywords internal
surs_add_table <- function(code_no, all_levels = FALSE) {
  con <- platform_con(); on.exit(DBI::dbDisconnect(con))
  surs_do(paste("add table", code_no), {
    res <- SURSfetchR::SURS_import_structure(code_no, con, "platform", all_levels = all_levels)
    UmarDataBotR::log_msg("inserted: %s", paste(names(res), purrr::map_int(res, \(x) sum(x$count)),
                                                sep = "=", collapse = ", "))
    res
  })
}

#' Update one SURS table
#'
#' Imports the data points for one table, then removes redundant vintages.
#' The daily run does this for all tables, so use it for a single table or
#' after [surs_add_table()].
#'
#' @param code_no SURS table code.
#' @param refresh_mat_view logical
#'
#' @return the result of `SURS_import_data_points()`, invisibly.
#' @keywords internal
surs_update_table <- function(code_no, refresh_mat_view = FALSE) {
  con <- platform_con(); on.exit(DBI::dbDisconnect(con))
  surs_do(paste("update table", code_no), {
    table_id <- UMARaccessR::sql_get_table_id_from_table_code(con, code_no)
    if (is.na(table_id)) stop("Unknown table code: ", code_no, call. = FALSE)
    res <- SURSfetchR::SURS_import_data_points(code_no, con, schema = "platform")
    UmarDataBotR::log_msg("%s: %d new vintage(s), %d new data point(s)",
                          code_no, res$new_vintages, res$new_datapoints)
    if (res$new_vintages > 0) {
      UMARimportR::vintage_cleanup(con, table_id = table_id, schema = "platform")
      if (refresh_mat_view)
        DBI::dbExecute(con, "REFRESH MATERIALIZED VIEW views.mat_latest_data_points")
      UmarDataBotR::log_msg("vintage cleanup done%s", if (refresh_mat_view) ", view refreshed" else "")
    }
    res
  })
}
