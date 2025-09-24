source("03_remove_data.R")

# Get number of times each "unique" person participated in a parkrun location over 11 weeks
consistency_df <- missing_rm_data %>% 
  select(location, week, id) %>%
  count(location,id)


# For each location over 11 weeks, get the total number of runners 
# and the number of runners that attended more than once.
consistency_df <- consistency_df %>%
  group_by(location) %>%
  summarise(
    n_total = n(),
    n_consistent = sum(n > 1),
    n_not_consistent = n_total - n_consistent,
    consistent_percent = round(100*(n_consistent/n_total), digits = 2)
  ) %>%
  select(location, n_consistent, n_not_consistent)

consistency_table = table(consistency_df$location, consistency_df$n_consistent, consistency_df$n_not_consistent)
