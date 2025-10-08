source(here('r_scripts', '01_cleaning_parkruns.R'))


# Anonymise data by grouping by num_parkruns and name (all NA values assigned the same id)
clean_data_no_na_id <- clean_data |> 
  group_by(name, num_parkruns) |>
  mutate(id = cur_group_id()) |>
  ungroup() |>
  select(id, !name)

# Anonymise data by grouping by num_parkruns and name (all NA values assumed to be unique)
clean_data_all_na_id <- clean_data |>
  group_by(name, num_parkruns) |>
  mutate(id = ifelse(is.na(name), row_number() + 5046, cur_group_id())) |>
  ungroup()

# Anonymise data by grouping by num_parkruns and name, and making the same proportion of NA values 
# unique as in the non-missing data for that location
# The other NA values are assigned an id of 0. 

# Calculating proportions of unique values by location. 
unique_proportions <- clean_data |>
  filter(!is.na(gender)) |> # Using complete cases
  group_by(location) |>
  summarise(proportion = n()/n_distinct(name, num_parkruns))

# Getting max value of id, which will be used as an offset. 
max_id <- clean_data_no_na_id |>
  summarise(max_id = max(id)) |>
  pull(max_id)

clean_data_anonymise <- clean_data |>
  group_by(name, num_parkruns) |>
  mutate(nm_id = ifelse(is.na(name), NA, cur_group_id())) |>
  ungroup() |>
  left_join(unique_proportions, by = "location") |>
  mutate(random = runif(n()), na_id = ifelse(is.na(name) & random <= proportion, row_number(), NA)) |>
  mutate(id = coalesce(nm_id, na_id + max_id, 0)) |>
  select(id, location, week_mapped, everything(), -name, -proportion, -na_id, -nm_id, -random)
