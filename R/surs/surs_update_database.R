################################################################################
# SURS -> PLATFORM
# Daily at 10:32. Imports new data for every SURS table marked for update
# (source_id 1, update = TRUE), cleans up vintages and refreshes the latest
# data view for the tables that changed, then renders the indicator report.
# Idempotent: a table whose px publication date is already in the database
# counts as no new data.
#
# A table that fails is an ISSUE for the maintainer; the other tables still
# run. Admin tasks (add, update, delete a table) are in R/surs/surs-admin.R.
################################################################################
# pak::pkg_install("majazaloznik/SURSfetchR")
# pak::pkg_install("majazaloznik/UMARimportR")
# pak::pkg_install("majazaloznik/UMARaccessR")
# pak::pkg_install("majazaloznik/UmarDataBotR")
setwd("\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\")
source("R/common/admin-common.R")   # platform_con()

run <- UmarDataBotR::run_start(
  "surs_update_database",
  maintainer = "maja.zaloznik@gmail.com",
  heartbeat  = TRUE)

UmarDataBotR::with_run(run, {
  con <- UmarDataBotR::run_step(run, "connect platform", platform_con())

  tables <- UmarDataBotR::run_step(run, "get SURS tables",
    UMARaccessR::sql_get_tables_from_source(con, "platform", 1, TRUE))

  results <- purrr::map(tables$code, \(code) UmarDataBotR::run_step(
    run, paste("import", code),
    SURSfetchR::SURS_import_data_points(code, con, schema = "platform"),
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

  # reads all sources, not only SURS, so it runs every day
  UmarDataBotR::run_step(run, "indicator report",
    source("R/update_indicator_report.R", local = new.env(), encoding = "UTF-8"),
    critical = FALSE)
})
