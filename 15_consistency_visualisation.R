source("03_remove_data.R")

consistency_df <- clean_data_nu %>% 
  select(location, week, id)
  
  