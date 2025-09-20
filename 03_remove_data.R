source("02_anonymise_data.R")

# Remove observations that are missing almost every value (MCAR)
parkrun_df <- clean_data_nu %>%
  filter(!is.na(gender))

