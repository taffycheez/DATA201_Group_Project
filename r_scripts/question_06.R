library(leaflet)
library(leaflet.extras)
library(osrm)
#install.packages('osrm')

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
      
    }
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

runners_intersection <- function(set_runners_parkrun1, set_runners_parkrun2){
  intersection <- merge(set_runners_parkrun1, set_runners_parkrun2, by = "id")
  num_row <- nrow(unique(intersection))
  return (num_row)
}

intersection_parkrun = data.frame()

for (i in 1:(nrow(parkrun_loc))) {
  set_parkrun_1 <- clean_data_anonymise_missing%>% filter(location==tolower(parkrun_loc$parkrun[i]))
  for (j in 1:nrow(parkrun_loc)) {
    if (parkrun_loc$parkrun[i] != parkrun_loc$parkrun[j]){
      set_parkrun_2 <- clean_data_anonymise_missing%>% filter(location==tolower(parkrun_loc$parkrun[j]))
      overlap <- runners_intersection(set_parkrun_1, set_parkrun_2)
      intersection_parkrun <- rbind(intersection_parkrun, c(parkrun_loc$parkrun[i], parkrun_loc$parkrun[j],overlap))
    }
  }
}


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
