# library(digest)
source("01_cleaning_parkruns.R")

# Generates a unique integer for each name
# hash_name <- function(full_name) {
#   hash <- digest(full_name, algo = "sha1")
#   return(hash)
# }

# Create a new column that contains a unique hash for each person
# If both names are NA, id will be NA
# Remove the names columns after
# parkrun_df <- clean_data %>%
#   rowwise() %>%
#   mutate(id = ifelse
#     (is.na(name),
#      NA,
#      hash_name(paste(name, age_group, age_bracket))
#      )
#   ) %>%
#   ungroup() %>%
#   select(-c(name))

# Anonymise data by grouping by id and name (all NA values assigned the same id)
clean_data_nu <- clean_data |> 
  group_by(name, num_parkruns) |>
  mutate(id = cur_group_id()) |>
  ungroup() |>
  select(id, !name)

# Anonymise data by grouping by id and name, and making about 32% of NA values unique (same proportion as unique values in the overall data). 
# The other 68% of NA values are assigned an id of 0. 
clean_data_pq <- clean_data |> 
   group_by(name, num_parkruns) |>
   mutate(nm_id = ifelse(is.na(name), NA, cur_group_id())) |>
   ungroup() |>
   mutate(random = runif(n()), na_id = ifelse(is.na(name) & random <= 0.32, row_number(), NA)) |>
   mutate(id = coalesce(nm_id, na_id + 5046, 0)) |>
   select(id, !name)

