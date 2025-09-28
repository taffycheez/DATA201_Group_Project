source("r_scripts/01_cleaning_parkruns.R")


# Anonymise data by grouping by id and name (all NA values assigned the same id)
clean_data_anonymise <- clean_data |> 
  group_by(name, num_parkruns) |>
  mutate(id = cur_group_id()) |>
  ungroup() |>
  select(id, !name)


# Anonymise data by grouping by id and name, and making about 32% of NA values unique (same proportion as unique values in the overall data). 
# The other 68% of NA values are assigned an id of 0. 
clean_data_anonymise_missing <- clean_data |> 
   group_by(name, num_parkruns) |>
   mutate(nm_id = ifelse(is.na(name), NA, cur_group_id())) |>
   ungroup() |>
   mutate(random = runif(n()), na_id = ifelse(is.na(name) & random <= 0.32, row_number(), NA)) |>
   mutate(id = coalesce(nm_id, na_id + 5046, 0)) |>
   select(id, !name)
