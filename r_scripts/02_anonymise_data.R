source(here('r_scripts', '01_cleaning_parkruns.R'))
clean_path <- here('data', 'clean_data')

# This script anonymises the data cleaned 01_cleaning_parkruns.R. People are assigned unique ID based on their name and the value of num_parkruns. If name is NA but other identifying
# information (gender, age, num_parkruns) is present, then a unique ID is assigned based on these values. 
# NA values are assigned an ID based on the proportion of values which are unique in the non-missing data for that location. This is useful for estimating numbers of unique people.

# Anonymise data by grouping by num_parkruns and name (all NA values assumed to be unique)
clean_data_all_na_id <- clean_data |>
  group_by(name, num_parkruns) |>
  mutate(id = ifelse(is.na(name), row_number() + 5046, cur_group_id())) |>
  ungroup() |>
  select(id, !name)

# Anonymise data by grouping by num_parkruns and name, 
# or num_parkruns, gender, and age_bracket if name is NA,
# and making the same proportion of NA values 
# unique as in the non-missing data for that location
# The other NA values are assigned an id of 0. 

# Calculating proportions of unique values by location. 
unique_proportions <- clean_data |>
  filter(!is.na(gender)) |> # Using complete cases
  group_by(location) |>
  summarise(proportion = n_distinct(name, num_parkruns)/n())

# Getting max value of id, which will be used as an offset. 
max_id <- clean_data_all_na_id |>
  summarise(max_id = max(id)) |>
  pull(max_id)

clean_data_some_na_id <- clean_data |>
  group_by(name, num_parkruns) |>
  mutate(nm_id = ifelse(is.na(name), NA, cur_group_id())) |>
  ungroup() |> # ID grouping by name and num_parkruns
  group_by(num_parkruns, gender, age_bracket) |>
  mutate(nm_id = ifelse(is.na(nm_id), (ifelse(is.na(gender), NA, cur_group_id())), nm_id)) |>
  ungroup() |> # If name NA but gender not NA then ID given by grouping by num_parkruns, gender, age_bracket
  left_join(unique_proportions, by = "location") |>
  mutate(random = runif(n()), na_id = ifelse(is.na(name) & random <= proportion, row_number(), NA)) |>
  mutate(id = coalesce(nm_id, na_id + max_id, 0)) |>
  select(id, location, week_mapped, everything(), -name, -proportion, -na_id, -nm_id, -random)

# Remove NA values from previous dataframe. 
clean_data_anonymise <- clean_data_some_na_id |>
  filter(!is.na(gender))


# Write full dataset to gzipped CSV
output_data <- clean_data_all_na_id |>
  select(id, week, location, gender, age_bracket, club, time)
write_csv(output_data, gzfile(file.path(clean_path, "parkrun_clean.csv.gz")))
write_csv(clean_data , gzfile(file.path(clean_path, "parkrun_clean2.csv.gz")))
# Removing non-anonymised dataset. 
#rm(clean_data)
