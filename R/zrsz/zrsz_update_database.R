################################################################################
# ZRSZ -> PLATFORM
# Downloads the ZRSZ "Trg dela v številkah" tables from ess.gov.si and imports
# new months into the platform database. Monthly, 4th and 5th at 09:00; the
# second day is a retry. Idempotent: a table whose latest month is already in
# the database counts as no new data.
#
# Tables are in ZRSZfetchR::zrsz_meta(). A table that fails to download or
# parse is an ISSUE for the maintainer; the other tables still run.
################################################################################
# pak::pkg_install("majazaloznik/ZRSZfetchR")
# pak::pkg_install("majazaloznik/UmarDataBotR")
setwd("\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\")
source("R/common/admin-common.R")   # platform_con()

run <- UmarDataBotR::run_start(
  "zrsz_update_database",
  maintainer = "maja.zaloznik@gmail.com",
  heartbeat  = TRUE)

UmarDataBotR::with_run(run, {
  con <- UmarDataBotR::run_step(run, "connect platform", platform_con())

  meta <- ZRSZfetchR::zrsz_meta()
  results <- purrr::map(seq_len(nrow(meta)), \(i) UmarDataBotR::run_step(
    run, paste("import", meta$code[i]),
    ZRSZfetchR::ZRSZ_import_data_points(meta[i, ], con, schema = "platform"),
    critical = FALSE)) |>
    stats::setNames(meta$code)

  new_vintages <- purrr::map_dbl(results, \(r) r$new_vintages %||% 0)
  new_points   <- purrr::map_dbl(results, \(r) r$new_datapoints %||% 0)
  updated <- names(new_vintages)[new_vintages > 0]

  UmarDataBotR::new_data(run, length(updated) > 0)
  UmarDataBotR::run_summary(run, "Novi podatki: %s",
                            if (length(updated)) paste(updated, new_points[updated], sep = " = ", collapse = ", ")
                            else "nobenih")

  purrr::walk(updated, \(code) UmarDataBotR::run_step(
    run, paste("vintage_cleanup", code), {
      id <- UMARaccessR::sql_get_table_id_from_table_code(con, code, "platform")
      UMARimportR::vintage_cleanup(con, table_id = as.numeric(id), schema = "platform")
    }, critical = FALSE))

  if (length(updated) > 0)
    UmarDataBotR::run_step(run, "refresh mat_latest_data_points",
                           DBI::dbExecute(con, "REFRESH MATERIALIZED VIEW views.mat_latest_data_points"))

  DBI::dbDisconnect(con)
})
