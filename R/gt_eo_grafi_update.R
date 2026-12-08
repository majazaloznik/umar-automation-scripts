cat("GT EO grafi run started:", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n")
# source all gt_ files in grafi
path <- "\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\R\\grafi"
files <- sort(list.files(path, pattern = ".+\\.R$", full.names = TRUE))

failed <- purrr::keep(files, \(f) {
  r <- try(source(f, encoding = "UTF-8"), silent = TRUE)
  if (inherits(r, "try-error")) {
    UmarDataBotR::log_msg("chart script failed: %s -- %s", basename(f),
                          conditionMessage(attr(r, "condition")))
    TRUE
  } else FALSE
})
if (length(failed)) stop("chart scripts failed: ", toString(basename(failed)), call. = FALSE)
