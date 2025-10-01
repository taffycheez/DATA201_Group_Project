library(ggplot2)
library(dplyr)
library(tidyr)

parkrun_data <- read.csv(file.choose()) # had trouble with directories
parkrun_data <- parkrun_data[!is.na(parkrun_data$id), ]

# For each location, we need to normalize weeks to 1-11 range
locations <- unique(parkrun_data$location)
result_df <- data.frame(
  location = character(),
  week = integer(),
  total_participants = integer(),
  new_participants = integer(),
  returning_participants = integer(),
  stringsAsFactors = FALSE
)


for (loc in locations) {
  loc_data <- parkrun_data[parkrun_data$location == loc, ]
  unique_weeks <- sort(unique(loc_data$week))
  
  # Create mapping from actual week numbers to 1-11 range
  week_mapping <- data.frame(
    actual_week = unique_weeks,
    normalized_week = 1:length(unique_weeks)
  )
  loc_data <- merge(loc_data, week_mapping, by.x = "week", by.y = "actual_week")
  for (norm_week in 1:length(unique_weeks)) {
    week_data <- loc_data[loc_data$normalized_week == norm_week, ]
    
    # get unique participants for this week
    week_participants <- unique(week_data$id)
    total_participants <- length(week_participants)
    
    # look at previous weeks to find returning particpants
    previous_participants <- unique(loc_data$id[loc_data$normalized_week < norm_week])
    
    # categorize participants
    new_participants <- sum(!week_participants %in% previous_participants)
    returning_participants <- total_participants - new_participants
    
    # put to result to dataframe
    result_df <- rbind(result_df, data.frame(
      location = loc,
      week = norm_week,
      total_participants = total_participants,
      new_participants = new_participants,
      returning_participants = returning_participants
    ))
  }
}


comparison_data <- result_df %>%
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

# Create the comparison line chart
ggplot(comparison_data, aes(x = week, y = count, color = location, linetype = participant_type)) +
  geom_line(linewidth = 1, alpha = 0.6) +  # Changed size to linewidth
  geom_point(size = 1.5) +
  labs(
    title = "New or returning participants",
    x = "Week",
    y = "Number of Participants",
    color = "Park Location",
    linetype = "Participant Type"
  ) +
  scale_color_manual(
    values = c("broadpark" = "red", "foster" = "blue", "hagley" = "green", "pegasus" = "yellow", "riverlution" = "pink", "scarborough" = "purple","halswellquarry" = "orange")
  ) +
  scale_linetype_manual(
    values = c("New Participants" = "solid", "Returning Participants" = "dashed")
  ) +
  theme_minimal()