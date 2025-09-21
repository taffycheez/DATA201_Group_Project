source("02_anonymise_data.R")

library(ggplot2)

# Remove observations that are missing almost every value (MCAR)
parkrun_df_removed <- parkrun_df %>%
  filter(!is.na(id))

missing_values <- clean_data_anonymise_missing %>%
  filter(is.na(id))

missing_values_count <- missing_values %>%
  count(location, name = "count")

missing_prop <- clean_data_anonymise_missing %>%
  count(location, name = "total_count") %>%
  left_join(missing_values_count, by="location"
  ) %>%
  mutate(proportion = count/total_count)

# an error of missing propor variable here ?
ggplot(missing_prop, aes(x=location, y=propor)) +
  geom_col() + 
  ylim(0,0.25)

missing_df = clean_data_anonymise_missing %>%
  mutate(is_missing = is.na(id)) %>%
  select(location, is_missing)

chi_table <- table(missing_df$location, missing_df$is_missing)

chisq.test(chi_table)
# Give count and difference of observations before and after removal of missing values 
# for each park run event
df_count_comp <- clean_data_anonymise %>%
  group_by(location, week) %>%
  summarise(
    total_count = n(),
    non_missing_count = sum(!is.na(id)),
    diff = total_count - non_missing_count,
    .groups = "drop"
  )



# Still don't know what to do with partial missing data