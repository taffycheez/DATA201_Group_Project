source("RScripts/03_remove_data.R")

consistency_df <- clean_data_anonymise %>% 
  select(location, week, id)
