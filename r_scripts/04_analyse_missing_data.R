library(ggplot2)
source("r_scripts/03_remove_data.R")


unique_ppl <- missing_rm_data %>%
  count(id)

hist(unique_ppl$n,
     main = "Distribution of ID occurances from missing_rm data set",
     xlab = "Number of ID occurances")

# Get count of missing observations in full data set
missing_values_count <- missing_rm_data %>%
  count(location, name = "count")


# Calculate proportion of missing observations form each location
missing_prop <- clean_data_anonymise_missing %>%
  count(location, name = "total_count") %>%
  left_join(missing_values_count, by="location"
  ) %>%
  mutate(proportion = count/total_count)
missing_prop


# Plot proportion of missing values
ggplot(missing_prop, aes(x=location, y=proportion)) +
  geom_col() + 
  ylim(0,0.25)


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
    non_missing_count = sum(!is.na(id)),
    diff = total_count - non_missing_count,
    .groups = "drop"
  )


# Still don't know what to do with partial missing data
