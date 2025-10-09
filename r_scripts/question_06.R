library(leaflet)
library(leaflet.extras)
library(osrm)
#install.packages('osrm')
source(here('r_scripts', '02_anonymise_data.R'))

# Function to convert estimate travel time
convert_time <- function(mins){
  if (mins >= 60) {
    hours <- floor(mins / 60)
    paste(hours, "h", floor(mins%%60), "mins")
  }
  else {
    paste(floor(mins), "mins")
  }
}

distance_df = data.frame()
# Define the lng and lat for each parkrun on the map
parkrun_loc <- data.frame(
  parkrun = c("Broadpark", "Hagley", "Foster", "Pegasus", "Riverlution", "Scarborough", "HalswellQuarry"),
  lng = c(172.72, 172.62, 172.38, 172.69, 172.66, 172.77, 172.58),
  lat = c(-43.48, -43.53, -43.6, -43.31, -43.52, -43.57, -43.59)
)

# Show the marker and popup parkrun's name 
parkrun_map <- leaflet(parkrun_loc) %>%
  addTiles(group = "Default") %>%
  addProviderTiles(providers$Esri.WorldImagery, group = "World Imagery") %>%
  setView(lng = 172.6, lat = -43.5, zoom = 10) %>%
  addMarkers(~lng, ~lat, popup = ~paste(parkrun)) %>%
  addLayersControl(baseGroups = c("Default", "World Imagery"),
                   options = layersControlOptions(collapsed = TRUE))


# Draw connecting lines for each parkrun
for (i in 1:(nrow(parkrun_loc))) {
  group_name <- parkrun_loc$parkrun[i] # starting a parkrun to other destinations
  
  for (j in 1:nrow(parkrun_loc)) {
    src <- c(lon = parkrun_loc$lng[i], lat = parkrun_loc$lat[i]) # From staring parkrun
    
    dst <- c(lon = parkrun_loc$lng[j], lat = parkrun_loc$lat[j]) # To destination parkrun
    
    # Get the route from OSRM using car as moving vehicle
    route <- osrmRoute(src = src, dst = dst,
                       osrm.profile = "car")
    
    # Distance between each pair of parkrun travel by car
    dist_km <- route$distance
    if (parkrun_loc$parkrun[i] != parkrun_loc$parkrun[j]) {
      new_row <- data.frame(
        Start = tolower(parkrun_loc$parkrun[i]),
        Destination = tolower(parkrun_loc$parkrun[j]),
        Distance = dist_km
      )
      distance_df <- rbind(distance_df, new_row)
    time_taken <- route$duration
    # Add route lines
    parkrun_map <- parkrun_map %>%
      addPolylines(
        data = route,
        color = "Blue",
        weight = 4,
        opacity = 0.7,
        group = group_name,
        popup = paste0(parkrun_loc$parkrun[i], " → ", parkrun_loc$parkrun[j], "<br>",
                       "Distance: ", round(dist_km, 2), " km", "<br>", "Time taken: ", convert_time(time_taken))
      )
    }
  }
}


# For two given parkruns, compute and return the number of mixing (cross-visits)
pairwise_count <- function(loc_a, loc_b, parkrun_df=clean_data_anonymise) {
  # Get the number of recurrences for each unique person for both locations
  loc_a_count <- parkrun_df %>% filter(parkrun_df$location == loc_a) %>% count(id)
  loc_b_count <- parkrun_df %>% filter(parkrun_df$location == loc_b) %>% count(id)
  # Inner join the table so it only get participants that appeared in both locations
  # By getting the minimum counts of appearances in both parkrun locations
  # It effectively counts the number of times a participant appeared in both locations
  id_intersect <- inner_join(loc_a_count, loc_b_count, by = 'id', suffix = c('_loc_a', '_loc_b')) %>%
    mutate(min_count = pmin(n_loc_a, n_loc_b))
  total_intersect = sum(id_intersect$min_count)
  return(total_intersect)
}


# Compute the number of mixing for each pairwise parkruns.
location_pair_counts = combn(tolower(levels(clean_data_anonymise$location)), 2) %>%
  # Get every pairwise parkrun and convert to data frame.
  t() %>%
  as.data.frame() %>%
  rename(
    location_a = V1,
    location_b = V2
  ) %>%
  mutate(num_both_appear = mapply(pairwise_count,location_a, location_b))


# Join distance_df and location_pair_counts.
mixing_df <- left_join(location_pair_counts, distance_df, by = c('location_a' = 'Start', 'location_b' = 'Destination'))


# Plot mixing of people against distance using a scatterplot with a line of best fit.
plot_mixing <- ggplot(mixing_df, aes(x=Distance, y=num_both_appear)) + 
  geom_point() +
  theme_classic() +
  geom_smooth(method = "lm", formula = y ~ log(x), se = FALSE, color="pink") +
  labs(x="Distance between locations", 
       y="Number of cross-visits",
       title = "Relationship between Parkrun distance and number of runners overlap")


# Regression summary
regression_summary <- summary(lm(data = mixing_df, num_both_appear ~ log(Distance)))
# p < 0.01

# Add layer control to group the routes of a parkrun
parkrun_map <- parkrun_map %>%
  addLayersControl(
    overlayGroups = parkrun_loc$parkrun,
    options = layersControlOptions(collapsed = FALSE)
  )
# Hide all routes at first then user can choose to show the routes after
parkrun_map <- parkrun_map %>%
  hideGroup(parkrun_loc$parkrun)

parkrun_map
