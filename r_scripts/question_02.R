# Load libraries
library(dplyr)
library(tidyr)
library(ggplot2)
library(here)

# get anonymisation script
source(here('r_scripts', '02_anonymise_data.R'))
clean_data <- clean_data_anonymise

# Get unique locations
locations <- unique(clean_data$location)

# Create empty dataframe to store results
results_df <- data.frame()

# Process each location
for(loc in locations) {
  location_data <- clean_data %>% filter(location == loc)
  
  # Get unique weeks for this location
  location_weeks <- sort(unique(location_data$week_mapped))
  
  for(w in 1:11) {
    if(w <= length(location_weeks)) {
      current_week <- location_weeks[w]
      
      # Get participants for current week
      current_week_participants <- location_data %>%
        filter(week_mapped == current_week) %>%
        distinct(id) %>%
        pull(id)
      
      total_participants <- length(current_week_participants)
      
      # Get participants from previous weeks
      previous_weeks_participants <- location_data %>%
        filter(week_mapped %in% location_weeks[1:(w-1)]) %>%
        distinct(id) %>%
        pull(id)
      
      # new and returning participants
      new_participants <- sum(!current_week_participants %in% previous_weeks_participants)
      returning_participants <- total_participants - new_participants
      
      # ratios
      ratio <- ifelse(returning_participants > 0, 
                      round(new_participants/returning_participants, 2), 
                      NA)
      
      results_df <- rbind(results_df, data.frame(
        location = loc,
        week = w,
        total_participants = total_participants,
        new_participants = new_participants,
        returning_participants = returning_participants,
        ratio_new_returning = ratio
      ))
    }
  }
}


print(results_df)

comparison_data <- results_df %>%
  select(location, week, new_participants, returning_participants) %>%
  pivot_longer(
    cols = c(new_participants, returning_participants),
    names_to = "participant_type",
    values_to = "count"
  ) %>%
  mutate(
    participant_type = case_when(
      participant_type == "new_participants" ~ "New Participants",
      participant_type == "returning_participants" ~ "Returning Participants"
    )
  )

#peak bar chart (new vs returing)
peak_ratios_nr <- results_df %>%
  group_by(location) %>%
  summarise(peak_ratio = max(ratio_new_returning, na.rm = TRUE)) %>%
  arrange(desc(peak_ratio))

#peak bar chart (returning vs total participants)
peak_ratios_rt <- results_df %>%
  filter(week > 1) %>%  # Exclude week 1
  group_by(location) %>%
  summarise(
    peak_ratio = max(returning_participants / total_participants, na.rm = TRUE),
    avg_ratio = mean(returning_participants / total_participants, na.rm = TRUE)
  ) %>%
  arrange(desc(peak_ratio))