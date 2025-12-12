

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
  rename(TotalCarbon = "Total_Carbon") |>
  rename(TotalNitrogen = "Total_Nitrogen") |>
  rename(SpecCond = "Specific_Conductivity")









