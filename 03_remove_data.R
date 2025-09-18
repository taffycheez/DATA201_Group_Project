source("02_anonymise_data.R")


# Remove observations that are missing almost every value (MCAR)
parkrun_df_removed <- parkrun_df %>%
  filter(!is.na(id))


# Give count and difference of observations before and after removal of missing values 
# for each park run event
df_count_comp <- parkrun_df %>%
  group_by(location, week) %>%
  summarise(
    total_count = n(),
    non_missing_count = sum(!is.na(id)),
    diff = total_count - non_missing_count,
    .groups = "drop"
  )


# Still don't know what to do with partial missing data