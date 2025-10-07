#' Where should they focus their efforts if the target is elite runners? 

# Number of elite runner visits (age grade > 60) for each location
elite_visits <- clean_data_anonymise |>
  filter(age_grade > 60) |>
  group_by(location) |>
  summarise(n())

# Number of distinct elite runners (AVERAGE age grade > 60) for each location
elite_sizes <- clean_data_anonymise |> 
  group_by(id) |>
  filter(mean(age_grade, na.rm=TRUE)>60) |>
  ungroup() |>
  distinct(id, .keep_all=TRUE) |>
  group_by(location) |>
  summarise(n())


