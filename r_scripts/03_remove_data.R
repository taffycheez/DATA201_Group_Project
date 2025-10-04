source(here('r_scripts', '02_anonymise_data.R'))


# Remove observations that are missing almost every value (MCAR)
missing_rm_data <- clean_data_anonymise %>%
  filter(!is.na(gender))
