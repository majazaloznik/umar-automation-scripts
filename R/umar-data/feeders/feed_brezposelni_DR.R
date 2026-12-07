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
min1_codes <- c(pr = "...", pr_pz = "...", od = "...")   # lift from update_min1_series()
names(min1) <- c("period", min1_codes[names(min1)[-1]])

upsert_umar_data(min6, target, what = "MIN-6") +
  upsert_umar_data(min1, target, what = "MIN-1")
