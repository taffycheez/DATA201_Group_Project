<p align="center"><b>Puma Marketing Strategy In Otautahi README</b></p>

This is a Markdown document that is rendered on the GitHub repository page describing the code. It will outline
the purpose, and list each script with a brief description on what it is doing and any requirements. All datasets
being used will also be described so that the code base can be maintained by the clients Data Scientists.

# Project Overview
This repository contains the data analysis and cleaning pipeline for Puma's marketing strategy optimization in Ōtautahi Parkrun events. The project analyzes 11 weeks of Parkrun data across multiple locations to identify optimal marketing opportunities and participant behavior patterns.

# FQA
- Which Parkrun location offers the best marketing opportunity?
- Are participants mostly new or returning each week?
- Do people move between different Parkrun locations?
- Where should Puma focus efforts to target elite runners?
- How consistent are runners across different locations?
- Does distance between locations predict participant mixing?
  
# Useage
Run the cleaning pipeline:
source("r_scripts/05_sensitivity_anaylsis.R")
- Data Descriptions:
  - id - Anonymized participant identifier
  - week - Week number (1-11)
  - parkrun - Location name
  - sex - Participant gender
  - age - Age group/bracket
  - club - Running club affiliation
  - time - Run completion time

# Requirements
- R programming language
- Tidyverse package ecosystem
- GitHub for version control

# Deliverables
<b> Cleaned Dataset: </b> Gzipped CSV file following tidy data principles
<b> Methodology Report: </b> Technical documentation of data processing pipeline
<b> Stakeholder Report: </b> Business-focused insights and recommendations
<b> Analysis Code: </b> Reproducible R scripts for all analyses

# Acknowledgments/Credits
Shane, Scott, Varya, Vang
- Libaries used:  
    tidyverse, here, ggplot2, dplyr, tidyr, leaflet, leaflet.extras, osrm

