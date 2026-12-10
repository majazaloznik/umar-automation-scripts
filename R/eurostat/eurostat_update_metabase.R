################################################################################
# EUROSTAT METABASE MONITOR
# Daily at 11:03 and 23:03. Loads the subscription sheet, ingests the Eurostat
# table of contents and metabase, and emails subscribers about structural
# changes and new periods. The functions are in R/eurostat/metabase/; main()
# emails the maintainer about stage failures itself. This wrapper makes any
# failure that escapes main() a FAILED run (email + non-zero exit code).
################################################################################
# pak::pak("majazaloznik/UMARaccessR")
# pak::pak("majazaloznik/EUROSTATfetchR")
# pak::pkg_install("majazaloznik/UmarDataBotR")
setwd("\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\")

run <- UmarDataBotR::run_start(
  "eurostat_update_metabase",
  maintainer = "maja.zaloznik@gmail.com",
  heartbeat  = FALSE)

UmarDataBotR::with_run(run, {
  for (f in list.files("R/eurostat/metabase", pattern = "\\.R$", full.names = TRUE)) source(f)
  UmarDataBotR::run_step(run, "metabase monitor", main())
})
