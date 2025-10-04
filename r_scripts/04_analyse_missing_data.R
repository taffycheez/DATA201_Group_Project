library(ggplot2)
source(here('r_scripts','03_remove_data.R'))


unique_ppl <- missing_rm_data %>%
  count(id)

hist(unique_ppl$n,
     main = "Distribution of ID occurences in non-missing data",
     xlab = "Number of ID occurences")

# Get rows in which all but position, location, and week are missing
missing_data <- clean_data |>
  filter(is.na(gender))

# Get count of missing observations in full data set
missing_values_count <- missing_data %>%
  count(location, name = "count")

# Calculate proportion of missing observations form each location
missing_prop <- clean_data %>%
  count(location, name = "total_count") %>%
  left_join(missing_values_count, by="location"
  ) %>%
  mutate(proportion = count/total_count)
missing_prop


# Plot proportion of missing values
ggplot(data=missing_prop, aes(x=location, y=proportion)) +
  geom_bar(stat="identity")


# Create teable to perform chi-squared test to see if missingness is independent 
# of location
missing_df = clean_data_anonymise %>%
  mutate(is_missing = is.na(gender)) %>%
  select(location, is_missing)


chi_table <- table(missing_df$location, missing_df$is_missing)
chi_table
chi_result <- chisq.test(chi_table)
chi_result
chi_result$p.value
# p < 0.05, what to do??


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

# Plot NA values by week
missing_values_count_week <- missing_data |>
  count(week_mapped, name="count")
missing_prop_week <- clean_data %>%
  count(week_mapped, name = "total_count") %>%
  left_join(missing_values_count_week, by="week_mapped"
  ) %>%
  mutate(proportion = count/total_count)
ggplot(data=missing_prop_week, aes(x=week_mapped, y=proportion)) +
  geom_bar(stat="identity")

# Get proportion of unique values amongst non-missing data for each location
unique_prop_by_location <- missing_rm_data |>
  group_by(location) |>
  summarise(total_rows = n(),
            unique_ids = n_distinct(id),
            proportion = unique_ids/total_rows)

# Plot proportion of unique values for each location
ggplot(data=unique_prop_by_location, aes(x=location, y=proportion)) +
  geom_bar(stat="identity")
