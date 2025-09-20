library(dplyr)
library(tidyr)
library(ggplot2)
source("01_cleaning_parkruns.R")
num_new_runners <- clean_data %>%
  group_by(location, week) %>%
  summarise(
    new_runners = n_distinct(id[!id %in% unique(clean_data$id[clean_data$week < week &
                                                                clean_data$location == location])]),
    returning_runners = n_distinct(id) - new_runners,
    total_runners = new_runners + returning_runners,
    .groups = "drop"
  )

plot_data <- num_new_runners %>%
  pivot_longer(cols = c(new_runners, returning_runners),
               names_to = "type",
               values_to = "count") %>%
  mutate(percent = count / total_runners * 100)

# Plot stacked percentage bars
ggplot(plot_data, aes(x = factor(week), y = percent, fill = type)) +
  geom_bar(stat = "identity") +
  facet_wrap(~ location, scales = "free_x") +
  scale_fill_manual(values = c("new_runners" = "#1f77b4", 
                               "returning_runners" = "#ff7f0e"),
                    labels = c("New Runners", "Returning Runners")) +
  labs(
    title = "New vs Returning Runners per Week",
    x = "Week",
    y = "Percentage of Participants",
    fill = "Runner Type"
  ) +
  theme_minimal()

flows <- clean_data %>%
  arrange(id, week) %>%
  group_by(id) %>%
  mutate(next_location = lead(location)) %>%
  ungroup() %>%
  filter(!is.na(next_location)) %>%
  count(location, next_location, sort = TRUE)

library(tidyr)

overlap <- clean_data %>%
  group_by(location, id) %>%
  summarise(n = n(), .groups = "drop") %>%
  pivot_wider(names_from = location, values_from = n, values_fill = 0)

# Compute pairwise overlaps
locs <- setdiff(names(overlap), "id")

#pivot_flows <- flows %>% pivot_wider(names_from = next_location, values_from = n, values_fill = 0)
#mat <- as.matrix((pivot_flows[,-1]))
#rownames(mat) <- pivot_flows$location
X <- flows$location
Y <- flows$next_location
values <- flows$n
#heatmap(mat)%>%scale_fill_distiller(palette = "RdPu")
ggplot(flows, aes(X, Y, fill= log(values))) + 
  geom_tile()