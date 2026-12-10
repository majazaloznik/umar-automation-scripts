################################################################################
# EUROSTAT -> PLATFORM
# Daily at 11:00 and 23:00. Imports new data for every Eurostat table marked
# for update (source_id 7, update = TRUE), cleans up vintages and refreshes
# the latest data view for the tables that changed. Idempotent: a table whose
# last update date in the Eurostat table of contents is already in the
# database counts as no new data.
#
# A table that fails is an ISSUE for the maintainer; the other tables still
# run. Admin tasks (add, update, delete a table) are in R/eurostat/eurostat-admin.R.
################################################################################
# pak::pkg_install("majazaloznik/EUROSTATfetchR")
# pak::pkg_install("majazaloznik/UmarDataBotR")
setwd("\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\")
source("R/common/admin-common.R")   # platform_con()

run <- UmarDataBotR::run_start(
  "eurostat_update_database",
  maintainer = "maja.zaloznik@gmail.com",
  heartbeat  = TRUE)

UmarDataBotR::with_run(run, {
  con <- UmarDataBotR::run_step(run, "connect platform", platform_con())

  tables <- UmarDataBotR::run_step(run, "get Eurostat tables",
    UMARaccessR::sql_get_tables_from_source(con, "platform", 7, TRUE))

  toc <- UmarDataBotR::run_step(run, "Eurostat table of contents",
    eurostat::get_eurostat_toc())

  results <- purrr::map(tables$code, \(code) UmarDataBotR::run_step(
    run, paste("import", code),
    EUROSTATfetchR::EUROSTAT_import_data_points(code, con, schema = "platform", toc = toc),
    critical = FALSE)) |>
    stats::setNames(tables$code)

  new_vintages <- purrr::map_dbl(results, \(r) r$new_vintages %||% 0)
  new_points   <- purrr::map_dbl(results, \(r) r$new_datapoints %||% 0)
  updated <- tables[tables$code %in% names(new_vintages)[new_vintages > 0], ]

  UmarDataBotR::new_data(run, nrow(updated) > 0)
  UmarDataBotR::run_summary(run, "%d tabel, %d z novimi podatki%s",
    nrow(tables), nrow(updated),
    if (nrow(updated)) paste0(": ", paste(updated$code, new_points[updated$code],
                                          sep = " = ", collapse = ", ")) else "")

  purrr::walk2(updated$id, updated$code, \(id, code) UmarDataBotR::run_step(
    run, paste("vintage_cleanup", code),
    UMARimportR::vintage_cleanup(con, id, schema = "platform"),
    critical = FALSE))

  if (nrow(updated) > 0)
    UmarDataBotR::run_step(run, "refresh mat_latest_data_points",
      DBI::dbExecute(con, "REFRESH MATERIALIZED VIEW views.mat_latest_data_points"))

  DBI::dbDisconnect(con)
})
