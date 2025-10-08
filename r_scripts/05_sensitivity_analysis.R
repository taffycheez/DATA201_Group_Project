#' This script tests the extent to which the uniqueness of NA values affect the 
#' results of each question. 

source(here('r_scripts', '04_analyse_missing_data.R'))
#----------------Question One---------------------------------------------------

# Counts of runners by location with observations missing almost every value removed
aggregate(id~location, missing_rm_data, function(x) length(x))

# Counts of runners by location with every NA values considered as unique
aggregate(id~location, clean_data_all_na_id, function(x) length(x))

# In both cases Hagley Park obviously has the most unique visitors. 

#----------------Question Two---------------------------------------------------



#----------------Question Three-------------------------------------------------

#----------------Question Four--------------------------------------------------

# NA values make no difference, as only values where age_grade is not NA are used
# for these analysis, and if age_grade is present, all other identifying information
# is present. 

#----------------Question Five--------------------------------------------------

#----------------Question Six---------------------------------------------------