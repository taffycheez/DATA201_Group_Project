source("r_scripts/03_remove_data.R")
library(ggplot2)


# Get number of times each "unique" person participated in a parkrun location over 11 weeks
# Then calculate the number of participants that ran `n` amount of times between locations
# Then calculate the proportion of recurrence
consistency_rec_df <- missing_rm_data %>% 
  select(location, week, id) %>%
  count(location,id) %>%
  count(location,n, name = 'recurrence') %>%
  group_by(location) %>%
  mutate(proportion = round(recurrence / sum(recurrence), digits = 5)) %>%
  ungroup()


# Create bar graph for each location to show proportions of participant recurrences
plot_prop <- ggplot(consistency_rec_df, aes(x=n, y=proportion)) + 
  geom_bar(stat = 'identity', width = 0.7) + 
  facet_wrap(~location, nrow = 1) + 
  theme_bw() + 
  scale_x_continuous(breaks = seq(1,11,by=1)) + 
  scale_y_continuous(breaks = seq(0,1,by=0.1)) + 
  labs(x='Number of times participated',
       y='Proportion of participants',
       title='Proportion of recurring participants across Parkrun locations') +
  theme(plot.title = element_text(hjust = 0.5, face = 'bold', size = 20),
        panel.grid.major.x = element_blank(),
        panel.grid.minor.x = element_blank())
plot_prop


# For each location over 11 weeks, get the total number of runners 
# and the number of runners that attended more than once.
consistency_count_df <- missing_rm_data %>%
  select(location, week, id) %>%
  count(location,id) %>%
  group_by(location) %>%
  summarise(
    n_total = n(),
    n_consistent = sum(n > 5),
    n_not_consistent = n_total - n_consistent,
    consistent_percent = round((n_consistent/n_total), digits = 5)
  )


# Graph to display proportions of consistency across locations
ggplot(data = consistency_count_df, aes(x=location, y=consistent_percent)) + 
  geom_col(width = 0.5) + 
  scale_y_continuous(limits = c(0,0.25)) + 
  labs(x='Location',
       y='Proportion of consistent participants',
       subtitle='Where consistency is running more than 5 times') + 
  ggtitle('Proportion of consistent runners across locations') + 
  theme_minimal() + 
  theme(plot.title = element_text(hjust = 0.5, face = 'bold', size = 20))

