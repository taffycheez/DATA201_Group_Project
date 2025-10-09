source(here('r_scripts','02_anonymise_data.R'))
library(ggplot2)


# Get number of times each "unique" person participated in a parkrun location over 11 weeks
# Then calculate the number of participants that ran `n` amount of times between locations
# Then calculate the proportion of recurrence
recurrence_df <- clean_data_anonymise %>% 
  select(location, week, id) %>%
  count(location,id) %>%
  count(location,n, name = 'recurrence') %>%
  group_by(location) %>%
  mutate(proportion = round(recurrence / sum(recurrence), digits = 5)) %>%
  ungroup()


# Create bar graph for each location to show proportions of participant recurrences
plot_recurrence_prop <- ggplot(recurrence_df, aes(x=n, y=proportion, fill = location)) + 
  geom_bar(stat = 'identity', width = 0.7) + 
  facet_wrap(~location, nrow = 2) + 
  theme_bw() + 
  scale_x_continuous(breaks = seq(1,11,by=1)) + 
  scale_y_continuous(breaks = seq(0,1,by=0.1)) + 
  labs(x='Number of times participated',
       y='Proportion of participants',
       title='Proportion of recurring participants\n across Parkrun locations') +
  theme(plot.title = element_text(hjust = 0.5, face = 'bold', size = 20),
        panel.grid.major.x = element_blank(),
        panel.grid.minor.x = element_blank(),
        legend.position = "none")
plot_recurrence_prop


# Similar to the above graph but instead seperate the recurrence counts into groups such that
# A is once
# B is 2 to 5 recurrences
# C is 6 or more recurrences
recurrence_group_df <- recurrence_df %>%
  mutate(group = case_when(
    n > 5 ~ "C",
    n > 1 ~ "B",
    n == 1 ~ "A"
  )) %>%
  group_by(location,group) %>%
  summarise(num_group = sum(recurrence)) %>%
  group_by(location) %>%
  mutate(group_prop = round(num_group / sum(num_group), digits = 5)) %>%
  ungroup()


# Plot the groups of recurrences separated by location
plot_reccurence_group <- ggplot(recurrence_group_df, aes(x=group, y=group_prop, fill = group)) +
  geom_bar(stat = 'identity') + 
  facet_wrap(~location, nrow = 2) + 
  theme_bw() + 
  labs(
    title = "Proportion of recurrences grouped",
    y = "Proportion",
    fill = "Recurrence groups"
  ) + 
  theme(axis.title.x = element_blank(),
      axis.ticks.x = element_blank(),
      axis.text.x = element_blank(),
      plot.title = element_text(hjust = 0.5, face = 'bold', size = 20)) + 
  scale_fill_discrete(labels = c("1", "2-5", "6 or more"))
plot_reccurence_group


# Create dataframe that has number of runners for each n recurrence
# For each location over 11 weeks, get the total number of runners 
# and the number of runners that attended more than once.
recurrence_count_df <- clean_data_anonymise %>%
  select(location, week, id) %>%
  count(location,id) %>%
  group_by(location) %>%
  summarise(
    n_total = n(),
    n_consistent = sum(n >= 4),
    n_not_consistent = n_total - n_consistent,
    consistent_percent = round((n_consistent/n_total), digits = 5)
  )


# Graph to display proportions of consistency across locations
plot_location_prop <- ggplot(data = recurrence_count_df, aes(x=reorder(location,-consistent_percent), y=consistent_percent)) + 
  geom_col(width = 0.5, fill = 'steelblue') + 
  scale_y_continuous(limits = c(0,0.30)) + 
  labs(x='Location',
       y='Proportion of consistent participants',
       subtitle='Where consistency is running 4 or more times') + 
  ggtitle('Proportion of consistent runners\n across locations') + 
  theme_minimal() + 
  theme(plot.title = element_text(hjust = 0.5, face = 'bold', size = 20))
plot_location_prop


# Get the total number of participants by their recurrence
recurrence_total_df <- clean_data_anonymise %>%
  count(id, name='recurrence_count') %>%
  count(recurrence_count)


# Plot the total number of participants by their recurrence
plot_recurrence_total <- ggplot(data = recurrence_total_df, aes(x=as.factor(recurrence_count), y=n)) + 
  geom_col(fill = "steelblue") + 
  theme_bw() + 
  labs(
    x = "Number of recurrences",
    y = "Frequency of participants",
    title = "Number of participants by their recurrence\n across all parkruns"
  ) + 
  theme(
    plot.title = element_text(hjust = 0.5, face = 'bold', size = 20)
  )
plot_recurrence_total


# From the recurrence total df, seperate recurrence counts into groups
recurrence_total_grouped_df <- recurrence_total_df %>%
  mutate(group = case_when(
    recurrence_count > 5 ~ "C",
    recurrence_count > 1 ~ "B",
    recurrence_count == 1 ~ "A"
  )) %>%
  group_by(group) %>%
  summarise(num_group = sum(n))


plot_recurrence_total_grouped <- ggplot(data = recurrence_total_grouped_df, aes(x=group, y=num_group, fill = group)) + 
  geom_col() +
  theme_bw() + 
  theme(axis.title.x = element_blank(),
      axis.ticks.x = element_blank(),
      axis.text.x = element_blank(),
      plot.title = element_text(hjust = 0.5, face = 'bold', size = 20)) + 
  scale_fill_discrete(labels = c("1", "2-5", "6 or more")) + 
  labs(
    y = "Frequency",
    fill = "Recurrence groups",
    title = "Total number of recurring participants\n by group"
  )
plot_recurrence_total_grouped

