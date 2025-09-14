library(digest)
source("01_cleaning_parkruns.R")

# Generates a unique integer for each name
hash_name <- function(full_name) {
  hash <- digest(full_name, algo = "sha1")
  return(hash)
}

parkrun_df <- final_data %>%
  rowwise() %>%
  mutate(id = hash_name(paste(fname, lname))) %>%
  ungroup() %>%
  select(-c(fname, lname))



