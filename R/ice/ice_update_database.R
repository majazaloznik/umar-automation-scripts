################################################################################
# ICE GASOIL FUTURES -> PLATFORM
# Daily at 07:00. Imports new ICE gasoil futures settlement prices into
# GASOIL_RAW (one series per contract), then recalculates the positional
# series in GASOIL_POS (front month, second month, ...) when the raw data
# changed. Idempotent: days already in the database are not inserted again.
#
# New contracts get their series automatically (ICE_import_structure). If the
# latest price in the database is older than `max_stale_days`, ICE has
# probably stopped publishing or the API changed: that is an ISSUE.
################################################################################
# pak::pkg_install("majazaloznik/ICEfetchR")
# pak::pkg_install("majazaloznik/UmarDataBotR")
setwd("\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\")
source("R/common/admin-common.R")   # platform_con()

max_stale_days <- 6   # weekend + holidays; longer gaps mean ICE has stopped updating

run <- UmarDataBotR::run_start(
  "ice_update_database",
  maintainer = "maja.zaloznik@gmail.com",
  heartbeat  = TRUE)

UmarDataBotR::with_run(run, {
  con <- UmarDataBotR::run_step(run, "connect platform", platform_con())
  table_id <- function(code) {
    id <- UMARaccessR::sql_get_table_id_from_table_code(con, code)
    if (is.na(id)) stop("Table ", code, " not found", call. = FALSE)
    id
  }

  contracts <- UmarDataBotR::run_step(run, "get ICE contracts", ICEfetchR::ice_get_contracts())

  UmarDataBotR::run_step(run, "structure GASOIL_RAW (new contracts)",
    ICEfetchR::ICE_import_structure("GASOIL_RAW", con = con, contracts = contracts))

  raw_res <- UmarDataBotR::run_step(run, "import GASOIL_RAW",
    ICEfetchR::ICE_import_data_points("GASOIL_RAW", con = con, contracts = contracts))

  pos_res <- NULL
  if (!is.null(raw_res)) {
    UmarDataBotR::run_step(run, "vintage_cleanup GASOIL_RAW",
      UMARimportR::vintage_cleanup(con, table_id = table_id("GASOIL_RAW"), schema = "platform"),
      critical = FALSE)

    # positions are derived from the raw contracts, so they only change with them
    UmarDataBotR::run_step(run, "structure GASOIL_POS",
      ICEfetchR::ICE_import_pos_structure("GASOIL_RAW", con = con))
    pos_res <- UmarDataBotR::run_step(run, "import GASOIL_POS",
      ICEfetchR::ICE_import_positions("GASOIL_RAW", con = con))
    if (!is.null(pos_res))
      UmarDataBotR::run_step(run, "vintage_cleanup GASOIL_POS",
        UMARimportR::vintage_cleanup(con, table_id = table_id("GASOIL_POS"), schema = "platform"),
        critical = FALSE)
  }

  # always runs: it exists for the days without new data
  # always runs: it exists for the days without new data
  raw_id <- table_id("GASOIL_RAW")
  last_date <- as.Date(DBI::dbGetQuery(con,
      "SELECT max(dp.period_id) AS last
       FROM platform.data_points dp
       JOIN platform.vintage v ON dp.vintage_id = v.id
       JOIN platform.series s  ON v.series_id = s.id
      WHERE s.table_id = $1", params = list(raw_id))$last)
  if (as.numeric(Sys.Date() - last_date) > max_stale_days)
    warning("No new ICE data since ", last_date, call. = FALSE)

  n_raw <- if (is.null(raw_res)) 0 else raw_res$data$datapoints_inserted
  n_pos <- if (is.null(pos_res)) 0 else pos_res$data$datapoints_inserted
  UmarDataBotR::new_data(run, n_raw + n_pos > 0)
  UmarDataBotR::run_summary(run, "ICE gasoil do %s: %d novih to\u010dk (pogodbe), %d (pozicije)",
                            format(last_date), n_raw, n_pos)

  if (n_raw + n_pos > 0)
    UmarDataBotR::run_step(run, "refresh mat_latest_data_points_daily",
                           UMARimportR::refresh_latest_views(con, main = FALSE, daily = TRUE))

  DBI::dbDisconnect(con)
})
