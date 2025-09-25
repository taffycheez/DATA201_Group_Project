library(leaflet)
library(leaflet.extras)
#install.packages("geosphere")
library (geosphere)

# Pin the parkrun locations
parkrun_loc <- data.frame(
  parkrun = c("Broadpark", "Hagley", "Foster", "Pegasus", "Riverlution", "Scarborough", "Halswell Quarry"),
  lng = c(172.72, 172.62, 172.38, 172.69, 172.66, 172.77, 172.58),
  lat=c(-43.48, -43.53, -43.6, -43.31, -43.52, -43.57, -43.59)
)
parkrun_map <- leaflet(parkrun_loc) %>%
  addTiles(group="Default") %>%
  addProviderTiles(providers$Esri.WorldImagery, group="World Imagery") %>%
  setView(lng = 172.6, lat = -43.5, zoom = 10) %>%
  addMarkers(~lng, ~lat, popup = ~paste(parkrun))%>%
  addLayersControl(baseGroups=c("Default", "World Imagery"), 
                   options=layersControlOptions(collapsed=TRUE))

parkrun_map
for (i in 1:length(parkrun_loc$parkrun))
{
  for (j in i+1:length(parkrun_loc$parkrun)){
    print(c(parkrun_loc[i]$lng, parkrun_loc[i]$lat))
    print(c(parkrun_loc[j]$lng, parkrun_loc[j]$lat))
    #inter <- gcIntermediate(c(parkrun_loc[i]$lng, parkrun_loc[i]$lat),  c(parkrun_loc[j]$lng, parkrun_loc[j]$lat), n=50, addStartEnd=TRUE)
  }
}
# Calculate the distance between each pair of parkrun 
points_matrix <- cbind(parkrun_loc$lng, parkrun_loc$lat) %>% as.data.frame()
geospatial_dist <- distm(points_matrix, fun = distGeo)  
geospatial_dist <- data.frame(geospatial_dist)

inter <- gcIntermediate(points_matrix, points_matrix, n=10, addStartEnd=TRUE, breakAtDateLine=F)
lines(inter, col="slateblue")

