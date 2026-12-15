################################################################################
# Reader for the Bloomberg 10Y yields in the weekly MF Excel dump
# (data/donosnosti/Donosnosti_10Ya.xlsx, sheet "RAW DATA"). Used by
# R/donosnosti/donosnosti_update_database.R.
################################################################################

#' Read Bloomberg 10Y yields from the weekly MF Excel dump
#'
#' Finds series blocks by their "Date" header label (no hardcoded cell
#' positions) and returns each series as its own table. Stops with an error
#' on any structural change.
#'
#' @return list(meta = data.frame, series = named list of tibbles(date, value))
read_bbg_10y <- function(path,
                         sheet = "RAW DATA",
                         value_header = "YLD_YTM_MID",
                         expected_countries = c("Avstrija", "Belgija", "Francija", "Irska",
                                                "Italija", "Nemčija", "Portugalska",
                                                "Slovaška", "Slovenija", "Španija"),
                         valid_range = c(-5, 50)) {
  if (!file.exists(path)) stop("File not found: ", path)
  if (!sheet %in% readxl::excel_sheets(path)) stop("Sheet '", sheet, "' not found in ", path)

  # read a local copy so a save in progress on the share can't give a half-written file
  tmp <- tempfile(fileext = paste0(".", tools::file_ext(path)))
  if (!file.copy(path, tmp)) stop("Could not copy ", path)
  on.exit(unlink(tmp), add = TRUE)

  # every cell keeps its own type: date-formatted -> POSIXct, number -> dbl, text -> chr
  raw <- readxl::read_excel(tmp, sheet = sheet, col_names = FALSE,
                            col_types = "list", .name_repair = "minimal")

  is_blank <- function(v) is.null(v) || length(v) == 0 || (length(v) == 1 && is.na(v))
  chr <- vapply(raw, \(col) vapply(col, \(v) if (is_blank(v)) NA_character_ else trimws(format(v)),
                                   character(1)),
                character(nrow(raw)))

  # ---- locate blocks --------------------------------------------------------
  n_date <- rowSums(chr == "Date", na.rm = TRUE)
  if (max(n_date) == 0) stop("No 'Date' header labels found")
  hdr <- which.max(n_date)
  if (hdr < 3) stop("Header row ", hdr, " leaves no room for country/ticker rows above it")

  date_cols <- which(chr[hdr, ] == "Date")
  val_cols  <- date_cols + 1L
  if (any(val_cols > ncol(chr))) stop("Last 'Date' column has no value column next to it")
  bad_hdr <- !(chr[hdr, val_cols] %in% value_header)
  if (any(bad_hdr)) stop("Expected '", value_header, "' next to 'Date' in column(s) ",
                         paste(val_cols[bad_hdr], collapse = ", "))

  meta <- data.frame(country  = chr[hdr - 2L, date_cols],
                     ticker   = chr[hdr - 1L, date_cols],
                     date_col = date_cols)
  if (anyNA(meta$country) || anyNA(meta$ticker))
    stop("Missing country/ticker label above column(s) ",
         paste(date_cols[is.na(meta$country) | is.na(meta$ticker)], collapse = ", "))
  if (anyDuplicated(meta$country)) stop("Duplicate country labels: ",
                                        paste(meta$country[duplicated(meta$country)], collapse = ", "))
  missing <- setdiff(expected_countries, meta$country)
  extra   <- setdiff(meta$country, expected_countries)
  if (length(c(missing, extra)))
    stop("Country set changed. Missing: ", toString(missing), "; unexpected: ", toString(extra))

  # ---- cell parsers ---------------------------------------------------------
  parse_date <- function(v) {
    if (is_blank(v)) return(NA_real_)
    if (inherits(v, c("POSIXt", "Date"))) return(as.numeric(as.Date(v)))
    if (is.numeric(v)) return(as.numeric(as.Date(v, origin = "1899-12-30")))  # unformatted Excel serial
    if (is.character(v)) return(as.numeric(as.Date(v, tryFormats = c("%d/%m/%Y", "%d.%m.%Y", "%Y-%m-%d"),
                                                   optional = TRUE)))
    NA_real_
  }
  parse_value <- function(v) {
    if (is_blank(v)) return(NA_real_)
    if (is.numeric(v)) return(as.numeric(v))
    if (is.character(v) && grepl("^#N/A", v)) return(NA_real_)  # Bloomberg missing marker
    NaN                                                          # sentinel: unparseable
  }

  rows <- seq.int(hdr + 1L, nrow(raw))

  read_block <- function(country, ticker, date_col) {
    d_raw <- raw[[date_col]][rows]
    v_raw <- raw[[date_col + 1L]][rows]
    d <- as.Date(vapply(d_raw, parse_date, numeric(1)), origin = "1970-01-01")
    v <- vapply(v_raw, parse_value, numeric(1))
    d_blank <- vapply(d_raw, is_blank, logical(1))
    v_blank <- vapply(v_raw, is_blank, logical(1))
    fail <- \(msg, i) stop(country, " (", ticker, "): ", msg, " at sheet row(s) ",
                           toString(utils::head(rows[i], 5)), call. = FALSE)

    if (any(i <- !d_blank & is.na(d))) fail("unparseable date", i)
    if (any(i <- is.nan(v)))           fail("unparseable value", i)
    if (any(i <- d_blank & !v_blank))  fail("value without date", i)
    if (all(d_blank)) fail("no observations", TRUE)
    last <- max(which(!d_blank))
    if (any(i <- d_blank[seq_len(last)])) fail("blank row inside series", i)

    d <- d[seq_len(last)]; v <- v[seq_len(last)]
    if (any(i <- duplicated(d)))            fail("duplicate date", i)
    if (is.unsorted(d, strictly = TRUE))    fail("dates not strictly increasing", which(diff(d) <= 0) + 1L)
    if (any(i <- d > Sys.Date()))           fail("future date", i)
    if (any(i <- !is.na(v) & (v < valid_range[1] | v > valid_range[2])))
      fail("value outside plausible range", i)

    out <- tibble::tibble(date = d, value = v)[!is.na(v), ]
    attr(out, "n_missing") <- sum(is.na(v))
    out
  }

  series <- purrr::pmap(meta, read_block) |> purrr::set_names(meta$country)

  meta$n_obs     <- purrr::map_int(series, nrow)
  meta$n_missing <- purrr::map_int(series, \(x) attr(x, "n_missing"))
  meta$first     <- purrr::map_vec(series, \(x) min(x$date))
  meta$last      <- purrr::map_vec(series, \(x) max(x$date))

  list(meta = meta, series = series)
}
