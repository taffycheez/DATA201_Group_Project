#' Clean a set of files containing data about parkruns
#' 
#' This script uses tidyverse to combine many files containing parkrun data into
#' one gzipped csv file. 

library(tidyverse)

# Define input and output directories
unclean_path <- "data/unclean_data/"
clean_path <- "data/clean_data/"

# List all files to be processed
files <- list.files(unclean_path)

# Process each file and combine into a single data frame
clean_data <- map_dfr(files, function(file) {
  # Read each file
  parkrun_data <- read_csv(file.path(unclean_path,file), show_col_types = FALSE)
  
  # Extract and transform columns
  parkrun_data <- parkrun_data |>
    mutate(
      location = str_extract(file, "^[^_]+"),
      week = str_extract(file, "\\d+") |> as.integer(),
      name = str_extract(parkrunner, "[A-Z][a-z]* [A-Z]+"),
      name = ifelse(name == "Unknown", NA, name),
      num_parkruns = str_extract(parkrunner, "\\d+(?= parkrun(s)?)") |> as.integer(),
      milestone_club = str_match(parkrunner, "Member of the (\\d+) Club")[, 2],
      volunteer_club = str_match(parkrunner, "Member of the Volunteer (\\d+) Club")[,2],
      gender = str_extract(Gender, "\\w+"),
      gender_pos = str_extract(Gender, "\\d+") |> as.integer(),
      age_group = str_extract(`Age Group`, "[A-Z]{2}"),
      age_bracket = str_extract(`Age Group`, "\\d{2}-\\d{2}|\\d{2}"),
      age_grade = str_extract(`Age Group`, "\\d{2}\\.\\d{2}"),
      position = Position |> as.integer(),
      club = Club,
      time = str_extract(Time, "^(\\d{1}:)*\\d{2}:\\d{2}")
    )
  
  parkrun_data <- parkrun_data |> select(!c(Position, parkrunner, Gender, `Age Group`, Club, Time))
})

# Anonymise data
clean_data <- clean_data |> 
  group_by(name, num_parkruns) |>
  mutate(id = cur_group_id()) |>
  ungroup() |>
  select(id, !name)

# Create output directory if doesn't exist
if (!dir.exists(clean_path)) {
  dir.create(clean_path, recursive = TRUE)
}
  
# Write full dataset to gzipped CSV
write_csv(clean_data, gzfile(file.path(clean_path, "parkrun_clean.csv.gz")))

