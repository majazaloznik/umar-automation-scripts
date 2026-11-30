# source("\\\\192.168.38.7\\public$\\Avtomatizacija\\umar-automation-scripts\\R\\grafi\\00_setup.R")

filename <- "EO_16_PPI_namenske_auto.xlsx"
################################################################################
base::message("\nPreparing data for the chart in ", filename)

codes <- c("SURS--0457102S--B_TO_E--02--M",
           "SURS--0457102S--MIG_NRG--02--M",
           "SURS--0457102S--MIG_ING--02--M",
           "SURS--0457102S--MIG_CAG--02--M",
           "SURS--0457102S--MIG_COG--02--M")

################################################################################
raw <- process_codes_vectorized(codes, con) |>
  mutate(across(where(is.numeric), \(x) x - 100)) |>
  mutate(crta = 0) |>
  filter(substr(period_id, 1, 4) > 2021) |>
  mutate( period_id = as.Date(paste0(substr(period_id, 1, 4), "-",
                                     substr(period_id, 6, 7), "-01"))) |>
  arrange(period_id)

wb <- load_wb_eo(filename)

wb <- write_wb(wb, raw)

try_save_eo(filename)
