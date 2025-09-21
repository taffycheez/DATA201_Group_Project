library(dplyr)
library(tidyr)
library(ggplot2)

# Construct dataframe showing the number of runners moving across Parkruns
flows <- clean_data_anonymise %>%
  arrange(id, week) %>%
  mutate(next_location = lead(location)) %>%
  ungroup() %>%
  filter(!is.na(next_location)) %>%
  count(location, next_location, sort = TRUE)

# Add a column showing the proportion of runners moving to each next parkrun
flows_normalized <- flows %>%
  group_by(next_location) %>%    # group by next parkrun
  mutate(prop = n / sum(n)) %>%  # Calculate proportion of runners coming from each origin relative to total runners at that destination
  ungroup()

# Heatmap with percentage labels on cells
heat_map <- ggplot(flows_normalized, aes(x = location, y = next_location, fill = prop)) +
  geom_tile() +
  geom_text(aes(label = scales::percent(prop, accuracy = 1)), size = 3) +
  scale_fill_gradient(low = "white", high = "darkred", labels = scales::percent) +   # show the percentage label
  theme_minimal() +
  labs(
    title = "Proportion of Runners Moving Between Parkruns",
    x = "Parkrun",
    y = "Next Parkrun",
    fill = "Proportion"
  ) +
  theme_classic()
heat_map
