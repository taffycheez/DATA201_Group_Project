library(tidyverse)

clean_all_parkruns <- function() {
  unclean_path <- "data/unclean_data/"
  clean_path <- "data/clean_data/"
  
  files <- list.files(unclean_path)
  
  individual_cleaned_files <- map_dfr(files, function(file) {
    
    lines <- read_csv(file.path(unclean_path,file))
    
    lines$parkrunner <- gsub(" ", "", lines$parkrunner)
    lines$parkrunner <- gsub("\n", "", lines$parkrunner)
    
    lines <- lines |>
      mutate(
        location = str_extract(file, "^[^_]+"),
        week = str_extract(file, "\\d+") %>% as.integer(),
        fname = str_extract(parkrunner, "[A-Z][^A-Z]+"),
        lname = str_match(parkrunner, "[A-Z][^A-Z]+([A-Z]+)")[,2],
        num_parkruns = str_extract(parkrunner, "\\d+(?=parkruns)"),
        milestone_club = str_match(parkrunner, "Memberofthe(\\d+)Club")[, 2],
        num_volunteered = str_match(parkrunner, "MemberoftheVolunteer(\\d+)Club")[,2],
        gender = str_extract(Gender, "\\w+"),
        gender_pos = str_extract(Gender, "\\d+"),
        age_group = str_extract(`Age Group`, "[A-Z]{2}"),
        age_bracket = str_extract(`Age Group`, "\\d{2}-\\d{2}"),
        age_grade = str_extract(`Age Group`, "\\d{2}\\.\\d{2}"),
        position = Position,
        club = Club,
        time = str_extract(Time, "\\d{2}:\\d{2}")
      ) 
    lines <- lines |> select(!c(Position, parkrunner, Gender, `Age Group`, Club, Time))

  })
  
  clean_data <- bind_rows(individual_cleaned_files)
  
  if (!dir.exists(clean_path)) {
    dir.create(clean_path, recursive = TRUE)
  }
  
  write_csv(clean_data, gzfile(file.path(clean_path, "parkrun_clean.csv.gz")))
  
  return(clean_data)
}
final_data <- clean_all_parkruns()
