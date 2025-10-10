#' This script tests the extent to which the uniqueness of NA values affect the 
#' results of Question One.

source(here('r_scripts', '03_analyse_missing_data.R'))
#----------------Question One---------------------------------------------------

# Counts of runners by location with observations missing almost every value removed
counts_no_na <- aggregate(id~location, clean_data_anonymise, function(x) length(x))

# Counts of runners by location with every NA values considered as unique
counts_all_na <- aggregate(id~location, clean_data_all_na_id, function(x) length(x))

# In both cases Hagley Park obviously has the most unique visitors. 
