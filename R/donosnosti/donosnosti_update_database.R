################################################################################
# BLOOMBERG 10Y YIELDS (DONOSNOSTI) -> PLATFORM
# Daily at 12:00. Marjan refreshes data/donosnosti/Donosnosti_10Ya.xlsx with
# daily Bloomberg yields about once a week. The runner reads the file
# (read_bbg_10y.R: stops on any structural change), imports the daily series,
# derives monthly averages of complete months and imports those. Idempotent:
# days already in the database are not inserted again.
#
# Series codes come from umar-data/UDB/umar_serije_metadata_UDB.xlsx
# (sheet "timeseries", BLOOMBERG* codes, intervals D and M).
# A file older than `stale_days` is an ISSUE: Marjan has probably not
# refreshed it.
################################################################################
# pak::pkg_install("majazaloznik/UMARfetchR")
# pak::pkg_install("majazaloznik/UmarDataBotR")
setwd("\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\")
source("R/common/admin-common.R")   # platform_con()
source("R/donosnosti/read_bbg_10y.R", encoding = "UTF-8")

bbg_file   <- "data/donosnosti/Donosnosti_10Ya.xlsx"
meta_file  <- "\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-data\\UDB\\umar_serije_metadata_UDB.xlsx"
stale_days <- 10

run <- UmarDataBotR::run_start(
  "donosnosti_update_database",
  maintainer = "maja.zaloznik@gmail.com",
  heartbeat  = TRUE)

UmarDataBotR::with_run(run, {
  con <- UmarDataBotR::run_step(run, "connect platform", platform_con())

  codes <- UmarDataBotR::run_step(run, "series codes from UDB metadata", {
    struct <- openxlsx::read.xlsx(meta_file, sheet = "timeseries")
    struct <- struct[grepl("^BLOOMBERG", struct$series_code), ]
    d <- struct[struct$interval == "D", ]
    m <- struct[struct$interval == "M", ]
    list(d = d,
         d_by_country = stats::setNames(d$series_code, d$dimension_levels_text),  # Avstrija -> D code
         d_to_dim     = stats::setNames(d$dimension_levels_code, d$series_code),  # D code -> AT
         dim_to_m     = stats::setNames(m$series_code, m$dimension_levels_code))  # AT -> M code
  })

  bbg <- UmarDataBotR::run_step(run, "read Bloomberg file",
    read_bbg_10y(bbg_file, expected_countries = codes$d$dimension_levels_text))

  last_day <- max(bbg$meta$last)
  if (Sys.Date() - last_day > stale_days)
    warning(sprintf("Bloomberg file ends on %s, more than %d days ago: has Marjan refreshed it?",
                    last_day, stale_days), call. = FALSE)

  daily <- bbg$series |>
    purrr::imap(\(x, country) stats::setNames(x, c("period", codes$d_by_country[[country]]))) |>
    purrr::reduce(dplyr::full_join, by = "period") |>
    dplyr::arrange(period) |>
    as.data.frame()

  monthly <- daily |>
    tidyr::pivot_longer(-period, names_to = "code", values_to = "value", values_drop_na = TRUE) |>
    dplyr::mutate(month = lubridate::floor_date(period, "month")) |>
    dplyr::filter(month < lubridate::floor_date(max(period), "month"),      # complete months only
                  month > lubridate::floor_date(min(period), "month")) |>   # drop partial first month
    dplyr::summarise(value = mean(value), .by = c(code, month)) |>
    dplyr::mutate(code = unname(codes$dim_to_m[codes$d_to_dim[code]])) |>
    tidyr::pivot_wider(names_from = code, values_from = value) |>
    dplyr::rename(period = month) |>
    dplyr::arrange(period) |>
    as.data.frame()
  if (anyNA(names(monthly))) stop("Daily series without a monthly code in UDB metadata", call. = FALSE)

  n_d <- UmarDataBotR::run_step(run, "import daily",
    UMARfetchR::import_data_df(daily, "D", unname(codes$d_by_country), con, "platform"))
  n_m <- UmarDataBotR::run_step(run, "import monthly",
    UMARfetchR::import_data_df(monthly, "M", unname(codes$dim_to_m), con, "platform"))

  UmarDataBotR::new_data(run, n_d + n_m > 0)
  UmarDataBotR::run_summary(run, "Bloomberg do %s: %d novih dnevnih, %d novih mesečnih točk",
                            format(last_day), n_d, n_m)

  if (n_d + n_m > 0)
    UmarDataBotR::run_step(run, "refresh mat_latest_data_points",
                           UMARimportR::refresh_latest_views(con, main = TRUE, daily = TRUE))

  DBI::dbDisconnect(con)
})
