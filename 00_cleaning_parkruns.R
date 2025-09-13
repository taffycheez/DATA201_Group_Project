library(tidyverse)

clean_all_parkruns <- function() {
  unclean_path <- "data/unclean_data/"
  clean_path <- "data/clean_data/"
  
  files <- list.files(unclean_path, pattern = "\\.csv$", full.names = TRUE)
  
  all_data <- map_dfr(files, function(file){
    
    lines <- readLines(file) %>%
      str_trim() %>%
      .[. != ""] %>%
      .[!str_detect(., "^Position|^-")]
    
    week <- str_extract(file, "\\d+") %>% as.integer()
    
    location <- str_extract(file, "broadpark|hagley|foster")
    
    tibble(
      name = map_chr(lines, ~str_extract(.x, '(?<=")[^"]+')),
      week = week,
      parkrun = location,
      sex = ifelse(str_detect(lines, "Female"), "Female", "Male"),
      age = str_extract(lines, "[A-Z]{2}\\d+-\\d+"),
      club = ifelse(str_detect(lines, "Club|Athletic"),
                    str_extract(lines, "[^,]+$"), "No Club"),
      time = map_dbl(lines, ~{
        time_str <- str_extract(.x, "\\d+:\\d+")
        if(!is.na(time_str)) {
          parts <- str_split(time_str, ":", simplify = TRUE)
          as.numeric(parts[1]) * 60 + as.numeric(parts[2])
        } else NA
      })
    )
  })
  
    clean_data <- all_data %>%
      filter(!is.na(time), !is.na(sex)) %>%
      distinct()
    
    if (!dir.exists(clean_path)) {
      dir.create(clean_path, recursive = TRUE)
    }
    
    #normal csv file
    write_csv(clean_data, file.path(clean_path, "parkrun_clean.csv"))
    return(clean_data)
    
    # gzipped csv file
    #gz_file <- gzfile(file.path(clean_path, "parkrun_clean.csv.gz"), "w")
    #write_csv(clean_data, gz_file)
    #close(gz_file)
    
    #return(clean_data)
}

final_data <- clean_all_parkruns()
print("hopefully cleaned!!")