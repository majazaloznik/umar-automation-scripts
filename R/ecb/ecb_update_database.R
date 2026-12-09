################################################################################
# ECB -> PLATFORM
# Daily at 10:00. Imports new data for every live series in the ECB tables
# marked for update (source_id 8, update = TRUE), cleans up vintages and
# refreshes the latest data view for the tables that changed. Idempotent: a
# series whose last-modified date at the ECB is not newer than its last
# vintage counts as no new data.
#
# A series that fails (including the ECB API being down) is an ISSUE for the
# maintainer; the other series still run.
#
# To track a new series: ecb_add_series(series_key) in R/ecb/ecb-admin.R.
# To stop tracking one: set its live flag to FALSE.
################################################################################
# pak::pkg_install("majazaloznik/ECBfetchR")
# pak::pkg_install("majazaloznik/UmarDataBotR")
setwd("\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\")
source("R/common/admin-common.R")   # platform_con()

run <- UmarDataBotR::run_start(
  "ecb_update_database",
  maintainer = "maja.zaloznik@gmail.com",
  heartbeat  = TRUE)

UmarDataBotR::with_run(run, {
  con <- UmarDataBotR::run_step(run, "connect platform", platform_con())
  ECBfetchR::fix_ecb_url()

  series <- UmarDataBotR::run_step(run, "get ECB series", {
    tables <- UMARaccessR::sql_get_tables_from_source(con, "platform", 8, TRUE)
    s <- purrr::map(tables$id, \(id) UMARaccessR::sql_get_series_from_table_id(id, con)) |>
      purrr::list_rbind()
    s <- s[s$live, c("table_id", "code")]
    s$key <- ECBfetchR::series_key_from_code(s$code)
    s
  })

  results <- purrr::map(series$key, \(key) UmarDataBotR::run_step(
    run, paste("import", key),
    ECBfetchR::ECB_import_data_points(key, con, schema = "platform"),
    critical = FALSE)) |>
    stats::setNames(series$key)

  new_vintages <- purrr::map_dbl(results, \(r) r$new_vintages %||% 0)
  new_points   <- purrr::map_dbl(results, \(r) r$new_datapoints %||% 0)
  updated <- series[new_vintages > 0, ]

  UmarDataBotR::new_data(run, nrow(updated) > 0)
  UmarDataBotR::run_summary(run, "%d serij, %d z novimi podatki%s",
    nrow(series), nrow(updated),
    if (nrow(updated)) paste0(": ", paste(updated$key, new_points[updated$key],
                                          sep = " = ", collapse = ", ")) else "")

  purrr::walk(unique(updated$table_id), \(id) UmarDataBotR::run_step(
    run, paste("vintage_cleanup table", id),
    UMARimportR::vintage_cleanup(con, id, schema = "platform"),
    critical = FALSE))

  if (nrow(updated) > 0)
    UmarDataBotR::run_step(run, "refresh mat_latest_data_points",
      DBI::dbExecute(con, "REFRESH MATERIALIZED VIEW views.mat_latest_data_points"))

  DBI::dbDisconnect(con)
})
