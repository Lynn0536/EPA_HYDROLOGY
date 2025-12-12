

### Ashlynn N. Smith ###########################################################
### Data Analysis Related to Hydrology Data for EPA Project No. GC-00D80521 ####

############## Install and Load Packages #######################################
install.packages('vegan')
install.packages('tidyverse')
install.packages('brms')
install.packages('tidybayes')
install.packages('rstan')
install.packages('posterior')
install.packages('bayesplot')
install.packages('ggplot2')
install.packages('modelr')

library(vegan)
library(tidyverse)
library(brms)
library(tidybayes)
library(rstan)
library(posterior)
library(bayesplot)
library(ggplot2)
library(modelr)

############# Load Data ########################################################

library(readxl)
DLSP_WaterChemistry_RAW <- read_excel("01. RawData/DLSP_WaterChemistry_RAW.xlsx")
View(DLSP_WaterChemistry_RAW)

Data <- DLSP_WaterChemistry_RAW

######### Clean Data ###########################################################

#There were several water chemistry parameters that we did not have a lot of 
#confidence in as far as the analysis equipment in the field or in the lab 
#I am going to remove those columns from the dataset so I can work with just that data 
#I also know that brms does not like hyphens in column names, so I will fix that now also

Data2 <- Data |>
  select(-c("Bromide", "Fluoride", "Phosphate", "Lithium","Ammonium")) |>
  rename(TotalCarbon = "Total_Carbon") |> #rename(NewName = "Old_Name")
  rename(TotalNitrogen = "Total_Nitrogen") |>
  rename(SpecCond = "Specific_Conductivity")

######### Explore Data #########################################################

#This is not a complete dataset and has quite a few missing cells. There is also a 
#strong imbalance in the 'well' vs 'creek' samples 
#I need to see exactly how many data points are missing from each Site / Treatment / Etc. 

# Samples per Site 
TC <- Data2 |>
  drop_na(TotalCarbon) |>
  group_by(Position, Treatment2) |>
  summarise(n = n())

TN <- Data2 |>
  drop_na(TotalNitrogen) |>
  group_by(Position, Treatment2) |>
  summarise(n = n())
  
pH <- Data2 |>
  drop_na(pH) |>
  group_by(Position, Treatment2) |>
  summarise(n = n())







