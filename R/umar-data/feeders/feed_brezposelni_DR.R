################################################################################
# FEEDER: ZRSZ MIN tabele (razlogi prijave, brezposelni)
#   reads:  data/brezposelni/MIN tabele/<leto>/<Mesec leto>/MIN-1*, MIN-6*
#   writes: umar-data/DR/umar_serije_podatki_DR.xlsx, sheet M (DR010, DR0xx)
#   owner:  DR
################################################################################
UmarDataBotR::log_msg("MIN tabele | start")
base   <- "\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\data\\brezposelni\\MIN tabele"
target <- "\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-data\\DR\\umar_serije_podatki_DR.xlsx"

min6 <- ZRSZfetchR::extract_min6_series(base)
names(min6) <- c("period", "UMAR-ZRSZ--DR010--2--S--S--M")

min1 <- ZRSZfetchR::extract_min1_series(base)
min1_codes <- c(
  pr       = "UMAR-ZRSZ--DR011--2--S--S--M",     # B13
  pr_pz    = "UMAR-ZRSZ--DR011--IPZ--S--S--M",   # B14
  od       = "UMAR-ZRSZ--DR011--OD--S--S--M",    # B19
  de       = "UMAR-ZRSZ--DR011--DE--S--S--M",    # B20
  dd       = "UMAR-ZRSZ--DR011--DD--S--S--M",    # B22
  od_sel   = "UMAR-ZRSZ--DR011--OS--S--S--M",    # B27
  bp       = "UMAR-ZRSZ--DR011--8--S--S--M",     # B28
  bp_f     = "UMAR-ZRSZ--DR011--8--F--S--M",     # C28
  bp_stari = "UMAR-ZRSZ--DR011--850P--S--S--M",  # B32
  bd_dt    = "UMAR-ZRSZ--DR011--DBP--S--S--M")   # B35
stopifnot(setequal(names(min1)[-1], names(min1_codes)))
names(min1) <- c("period", unname(min1_codes[names(min1)[-1]]))

upsert_umar_data(min6, target, what = "MIN-6") +
  upsert_umar_data(min1, target, what = "MIN-1")
