library(ggplot2)
source("03_remove_data")

# Graph the proportion of data that is "missing" across locations
missing_values <- clean_data %>%
  filter(is.na(name))

missing_prop <- clean_data %>%
  count(location, name = "total_count") %>%
  left_join(missing_values %>% count(location, name = "count"),
            by="location"
  ) %>%
  mutate(proportion = count/total_count)

ggplot(missing_prop, aes(x=location, y=proportion)) +
  geom_col() + 
  ylim(0,0.25)


# Perform a chi-sqared test to determine if the proportion of data that is missing
# across locations is significantly different between locations
missing_df = clean_data %>%
  mutate(is_missing = is.na(id)) %>%
  select(location, is_missing)

chi_table <- table(missing_df$location, missing_df$is_missing)

chisq.test(chi_table)


# Give count and difference of observations before and after removal of missing values 
# for each park run event
df_count_comp <- clean_data %>%
  group_by(location, week) %>%
  summarise(
    total_count = n(),
    non_missing_count = sum(!is.na(gender)),
    diff = total_count - non_missing_count,
    .groups = "drop"
  ) %>%
  mutate(prop = diff/total_count)
