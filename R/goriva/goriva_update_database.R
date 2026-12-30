################################################################################
# GORIVA.SI FUEL PRICES -> PLATFORM
# Daily at 04:30. Downloads the yearly goriva.si price-interval CSV (current
# year, plus the previous one in January/early February), registers new
# stations and fuels, and appends the noon price for every complete day after
# the last stored one. Idempotent: days already in the database are skipped.
#
# goriva.si regenerates the CSV nightly (~02:30). If it was not regenerated,
# the last complete day lags behind yesterday: that is an ISSUE. Missed runs
# fill themselves in on the next run (the CSV holds the whole year).
################################################################################
# pak::pkg_install("majazaloznik/GORIVAfetchR")
# pak::pkg_install("majazaloznik/UmarDataBotR")
setwd("\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\")
source("R/common/admin-common.R")   # platform_con()

run <- UmarDataBotR::run_start(
  "goriva_update_database",
  maintainer = "maja.zaloznik@gmail.com",
  heartbeat  = TRUE)

UmarDataBotR::with_run(run, {
  con <- UmarDataBotR::run_step(run, "connect platform", platform_con())

  # previous year's file is needed in January: the new file starts with the first price change
  years <- unique(as.integer(format(Sys.Date() - c(40, 0), "%Y")))
  intervals <- UmarDataBotR::run_step(run, "download goriva.si CSV",
                                      GORIVAfetchR::goriva_get_history(years))

  UmarDataBotR::run_step(run, "structure FUEL_PRICES (new stations, fuels)",
                         GORIVAfetchR::GORIVA_import_structure(con, intervals))

  res <- UmarDataBotR::run_step(run, "import FUEL_PRICES",
                                GORIVAfetchR::GORIVA_import_data_points(con, intervals))

  # always runs: it exists for the nights goriva.si does not regenerate the file
  complete <- GORIVAfetchR::goriva_last_complete_day(intervals)
  if (complete < Sys.Date() - 1)
    warning("goriva.si CSV not regenerated since ", format(attr(intervals, "generated")),
            call. = FALSE)

  n <- if (is.null(res)) 0 else sum(res$count)
  UmarDataBotR::new_data(run, n > 0)
  UmarDataBotR::run_summary(run, "Cene goriv do %s: %d novih to\u010dk", format(complete), n)

  if (n > 0)
    UmarDataBotR::run_step(run, "refresh mat_latest_data_points_daily",
                           UMARimportR::refresh_latest_views(con, main = FALSE, daily = TRUE))

  DBI::dbDisconnect(con)
})
