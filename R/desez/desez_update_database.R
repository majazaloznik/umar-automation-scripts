################################################################################
# DESEZONIRANJE -> PLATFORM
# Imports Denis' seasonally adjusted series from O:/DESEZONIRANJE into the
# platform database. Daily, 14:00. Idempotent: on most days nothing is new.
#
# A source whose file can't be found (missing, or a folder named off-pattern
# such as "03 2026" instead of "Q3 2026") is an ISSUE for the maintainer, not
# a silent "no new data".
################################################################################
# pak::pkg_install("majazaloznik/DESEZONIRANJEfetchR")
# pak::pkg_install("majazaloznik/UmarDataBotR")
setwd("\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\")
source("R/common/admin-common.R")   # platform_con()

run <- UmarDataBotR::run_start(
  "desez_update_database",
  maintainer = "maja.zaloznik@gmail.com",
  recipients = c("maja.zaloznik@gmail.com", "denis.rogan@gov.si", "andrej.kustrin@gov.si",
                 "mojca.koprivnikar@gov.si"),
  heartbeat  = TRUE,
  user_intro = paste("To je avtomatsko generirano sporo\u010dilo o posodobitvi",
                     "podatkov iz mape DESEZONIRANJE."))

UmarDataBotR::with_run(run, {
  con <- UmarDataBotR::run_step(run, "connect platform", platform_con())

  result <- UmarDataBotR::run_step(run, "import DESEZONIRANJE",
                                   DESEZONIRANJEfetchR::DESEZ_import_data_points(con))

  # sources whose file wasn't found: one issue each, with the reason
  purrr::iwalk(result$file_errors, \(msg, src) UmarDataBotR::run_step(
    run, paste("find file", src), stop(msg, call. = FALSE), critical = FALSE))

  inserted <- purrr::map_dbl(result$datapoints, "datapoints_inserted")
  inserted <- inserted[inserted > 0]
  UmarDataBotR::new_data(run, length(inserted) > 0)
  UmarDataBotR::run_summary(run, "Uvo\u017eeni podatki: %s",
                            if (length(inserted)) paste(names(inserted), inserted, sep = " = ", collapse = ", ")
                            else "nobenih")

  if (length(inserted) > 0) {
    # result names are <table code>_<SA|Orig>
    table_codes <- unique(sub("_.*$", "", names(inserted)))
    purrr::walk(table_codes, \(code) UmarDataBotR::run_step(
      run, paste("vintage_cleanup", code), {
        id <- UMARaccessR::sql_get_table_id_from_table_code(con, code, "platform")
        UMARimportR::vintage_cleanup(con, table_id = as.numeric(id), schema = "platform")
      }, critical = FALSE))

    UmarDataBotR::run_step(run, "refresh mat_latest_data_points",
                           DBI::dbExecute(con, "REFRESH MATERIALIZED VIEW views.mat_latest_data_points"))

    UmarDataBotR::run_step(run, "GT and EO charts",
                           source("R/gt_eo_grafi_update.R", local = new.env(), encoding = "UTF-8"),
                           critical = FALSE)

    if (any(c("BP_Orig", "DA_Orig", "ILO_Orig", "RB_Orig") %in% names(inserted)))
      UmarDataBotR::run_step(run, "trg dela tabela za \u0161pegu",
                             source("R/spegu_trg_dela_tabela.R", local = new.env(), encoding = "UTF-8"),
                             critical = FALSE)
  }

  DBI::dbDisconnect(con)
})
