library(digest)
source("01_cleaning_parkruns.R")

# Generates a unique integer for each name
hash_name <- function(full_name) {
  hash <- digest(full_name, algo = "sha1")
  return(hash)
}

# Create a new column that contains a unique hash for each person
# If both names are NA, id will be NA
# Remove the names columns after
parkrun_df <- clean_data %>%
  rowwise() %>%
  mutate(id = ifelse
    (is.na(fname) & is.na(lname),
     NA,
     hash_name(paste(fname, lname, age_group, age_bracket))
     )
  ) %>%
  ungroup() %>%
  select(-c(fname, lname))



