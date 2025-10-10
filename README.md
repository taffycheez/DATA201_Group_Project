<h1 align="center"><b>Puma Marketing Strategy In Otautahi README</b></h1></h1>
<p align="center"> Marketing stratagy for Puma on runners in Otautahi from non-profit running events based off of 8-11 weeks of parkrun data </p>

![R](https://img.shields.io/badge/R-4.0+-blue.svg)
![Status](https://img.shields.io/badge/Status-Completed-success.svg)

> [!NOTE]
> **Project Status**: Completed | **Client**: Puma | **Consultant**: Bad Ass Analytics Ltd (BAA Ltd)
> 
> This project analyzes parkrun participant behavior across Otautahi to identify optimal marketing opportunities for Puma. Deliverables include a cleaned dataset, technical methodology documentation, and stakeholder recommendations.

## 📁 Project Overview
This repository contains the data analysis and cleaning pipeline for Bad Ass Analytics Ltd's (BAA Ltd) project with Puma. The project analyzes 11 weeks of Parkrun data across multiple locations to identify optimal marketing opportunities and participant behavior patterns.

The key objectives are to identify the most promising Parkrun locations for marketing, and to understand the runners behavior and consistency; and determine how runners move between different events. The final output will equip Puma with actionable recommendations and provide their Data Scienctists with a clean, anonymized dataset for future investigations.

## ❓ Key Questions:
- Which Parkrun location offers the best marketing opportunity?
- Are participants mostly new or returning each week?
- Do people move between different Parkrun locations?
- Where should Puma focus efforts to target elite runners?
- How consistent are runners across different locations?
- Does distance between locations predict participant mixing?
  
## 📖 Useage
### Add to Version Control
In RStudio, go to:
`File` → `New Project` → `Version Control` → `Git` → Repository URL: 
```txt
https://github.com/DATA422-DATA201-25S2/lab_03_group_a.git
```

### Install Packages
Navigate to `01_cleaning_parkruns.R` and run lines 6-10 to install and load required tidyverse packages.

### Run Cleaning Pipeline
```r
source("r_scripts/05_sensitivity_analysis.R")
```

- Data Descriptions:
  - id - Anonymized participant identifier
  - week - Week number (1-11)
  - parkrun - Location name
  - sex - Participant gender
  - age - Age group/bracket
  - club - Running club affiliation
  - time - Run completion time
 
## 📜 Scripts
  - 01_cleaning_parkruns.R
      - Extracts, transforms, and loads the data
  - 02_anonymise_data.R
      - Assigns ID's and removes names from data
  - 03_analyse_missing_data.R
      - Conduct analysis on the missingness of data
  - 04_sensitivity_analysis.R

The following scripts transform the data and produce visualisation to answer the given key questions
  - question_02.R
  - question_03.R
  - question_04.R
  - question_05.R
  - question_06.R

## 📝 Requirements
- R programming language
- Required R packages (listed below)
- GitHub for version control

## 📦 Deliverables
- <b> [Cleaned Dataset:](https://github.com/DATA422-DATA201-25S2/lab_03_group_a/tree/main/data/clean_data) </b> Gzipped CSV file following tidy data principles
- <b> [Methodology Report:](https://github.com/DATA422-DATA201-25S2/lab_03_group_a/blob/main/reports/analysis_methods_report.Rmd) </b> Technical documentation of data processing pipeline
- <b> [Stakeholder Report:](https://github.com/DATA422-DATA201-25S2/lab_03_group_a/blob/main/reports/non_technical_stakeholder_report.Rmd) </b> Business-focused insights and recommendations
- <b> [Analysis Code:](https://github.com/DATA422-DATA201-25S2/lab_03_group_a/tree/main/r_scripts) </b> Reproducible R scripts for all analysis

## 📊 Project Management
Trello Board: [Data201-Group project](https://trello.com/invite/b/68c37bab37c7ccfa602313df/ATTIc23dffce9e4290a4313a452bf3854fd896157B41/data201-group-project) <br>
<b>Features: </b>
- Clear assignment of cards to team members
- Regular status updates with comments
- List of errors/ issues that needs to be fixed
- To Do, In Progress, and Done lists

## 🏅 Acknowledgments/Credits
<b>Team:</b> Shane, Scott, Varya, Anh
- Libaries used:  
  - [tidyverse](https://www.tidyverse.org/)
  - [here](https://here.r-lib.org/)
  - [ggplot2](https://ggplot2.tidyverse.org/)
  - [dplyr](https://dplyr.tidyverse.org/)
  - [tidyr](https://tidyr.tidyverse.org/)
  - [leaflet](https://rstudio.github.io/leaflet/)
  - [leaflet.extras](https://www.rdocumentation.org/packages/leaflet.extras/versions/2.0.1)
  - [osrm](https://www.rdocumentation.org/packages/osrm/versions/3.5.1)

