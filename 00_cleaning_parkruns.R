library(tidyverse)

#find file directories
clean_all_parkruns <- function() {
  unclean_path <- "data/unclean_data/"
  clean_path <- "data/clean_data/"
  
  #Will change this so it works without converting all the files into csv beforehand but finds teh unclean csv files
  files <- list.files(unclean_path, pattern = "\\.csv$", full.names = TRUE)
  
  #start of the function so that it can be iterated for every file in the unclean folder directory
  individual_cleaned_files <- map_dfr(files, function(file){
    cat(basename(file), "\n") #prints out what file its on (makes it easier to debug)
    
    lines <- readLines(file) %>%
      str_trim() %>%
      .[. != ""] %>%
      .[!str_detect(., "^Position|^-")]
    week <- str_extract(file, "\\d+") %>% as.integer()
<<<<<<< HEAD
    location <- str_extract(file, "broadpark|hagley|foster|pegasus|riverlution|scarborough|halswellquarry")
=======
    
    location <- str_extract(file, "broadpark|hagley|foster|halswell|pegasus|riverlution|scarborough")
>>>>>>> 874ed140ffc45737eb522c1e247e6b96a019fc60
    
    # 
    tibble(
      name = map_chr(lines, ~str_extract(.x, '(?<=")[^"]+')),
      week = week,
      parkrun = location,
      sex = ifelse(str_detect(lines, "Female"), "Female", "Male"),
      age = str_extract(lines, "[A-Z]{2}\\d{2}-\\d{2}+|[A-Z]{2}\\d{2}"),
      age_grade = str_extract(lines, "\\d{2}\\.\\d{2}"),
      club = ifelse(str_detect(lines, "Club|Athletic"),
                    str_extract(lines, "[^,]*?(Club|Athletic)[^,]*"), "No Club"),
      time = map_dbl(lines, ~{
        time_str <- str_extract(.x, "\\d+:\\d+")
        if(!is.na(time_str)) {
          parts <- str_split(time_str, ":", simplify = TRUE)
          as.numeric(parts[1]) * 60 + as.numeric(parts[2])
        } else NA
      })
    )
  })
  # -=-=-= append all cleaned data into one dataset -=-=-=
  all_data <- bind_rows(individual_cleaned_files)
  
  clean_data <- all_data %>%
    filter(!is.na(time), !is.na(sex)) %>%
    distinct()
  
  if (!dir.exists(clean_path)) {
    dir.create(clean_path, recursive = TRUE)
  }
  
  # normal CSV
  write_csv(clean_data, file.path(clean_path, "parkrun_clean.csv")) 
  
  # gizipped file
  temp_file <- tempfile(fileext = ".csv")
  write_csv(clean_data, temp_file)
  gz_file <- gzfile(file.path(clean_path, "parkrun_clean.csv.gz"), "w")
  writeLines(readLines(temp_file), gz_file)
  close(gz_file)
  file.remove(temp_file)
  
  
  return(clean_data)
  
  
  # -=-=-=-=-=-= {first code} -=-=-=-=-=-=
  
# clean_data <- all_data %>%
#    filter(!is.na(time), !is.na(sex)) %>%
#    distinct()
  
#  if (!dir.exists(clean_path)) {
#    dir.create(clean_path, recursive = TRUE)
#  }
  
#  normal csv file
#  write_csv(clean_data, file.path(clean_path, "parkrun_clean.csv"))
#  return(clean_data)
  
#   gzipped csv file
#  gz_file <- gzfile(file.path(clean_path, "parkrun_clean.csv.gz"), "w")
#  write_csv(clean_data, gz_file)
#  close(gz_file)
#  return(clean_data)
}
final_data <- clean_all_parkruns()
write_csv(final_data, "parkrun_data_clean.csv.gz") 
print("Done")
