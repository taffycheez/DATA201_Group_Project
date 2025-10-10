library(ggplot2)
source(here('r_scripts','02_anonymise_data.R'))

# Get count of missing observations in full data set
missing_values_count <- clean_data_all_na_id %>%
  filter(is.na(gender)) |>
  count(location, name = "count")

# Calculate proportion of missing observations form each location
missing_prop <- clean_data_all_na_id %>%
  count(location, name = "total_count") %>%
  left_join(missing_values_count, by="location"
  ) %>%
  mutate(proportion = count/total_count)
missing_prop

# Plot proportion of missing values
ggplot(data=missing_prop, aes(x=location, y=proportion)) +
  geom_bar(stat="identity")


# Create table to perform chi-squared test to see if missingness is independent 
# of location
missing_df <- clean_data_anonymise %>%
  mutate(is_missing = is.na(gender)) %>%
  select(location, is_missing)


chi_table <- table(missing_df$location, missing_df$is_missing)
chi_table
chi_result <- chisq.test(chi_table)
chi_result
chi_result$p.value
# p < 0.05 - different locations have different missingness, which will introduce bias

# Give count and difference of observations before and after removal of missing values 
# for each park run event
df_count_comp <- clean_data_anonymise %>%
  group_by(location, week) %>%
  summarise(
    total_count = n(),
    non_missing_count = sum(!is.na(gender)),
    diff = total_count - non_missing_count,
    .groups = "drop"
  )

# Get proportion of unique values among non-missing data for each location
unique_prop_by_location <- clean_data_anonymise |>
  group_by(location) |>
  summarise(total_rows = n(),
            unique_ids = n_distinct(id),
            proportion = unique_ids/total_rows)

# Plot proportion of unique values for each location
ggplot(data=unique_prop_by_location, aes(x=location, y=proportion)) +
  geom_bar(stat="identity")

# Proportion of unique values is different. 
