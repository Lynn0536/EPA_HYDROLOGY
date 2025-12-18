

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
glimpse(DLSP_WaterChemistry_RAW)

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


# andrew plotting ---------------------------------------------------------

Data2 %>% glimpse() %>% 
  filter(Position != "Creek") %>% 
  select(Month, Name, Event, Type, Position, Site, Treatment2, TotalCarbon, TotalNitrogen) %>% 
  # mutate(mo_from_start = )
  pivot_longer(TotalCarbon:TotalNitrogen, names_to = "chem", values_to = "conc") %>% 
  ggplot(aes(x = Month, y = conc, group = Name)) + 
  geom_point() + 
  geom_line() + 
  facet_grid(Position~chem, scales = "free")
  
# 
Data2 %>% 
  count(Month, Site, Position, Name)



Data2 %>%
  filter(Position != "Creek") %>% 
  select(Month, Name, Event, Type, Position, Site, Treatment2, TotalCarbon) %>% 
  mutate(Position = ordered(Position, levels = c("Bottom", "Middle", "Upper"))) %>% 
  # filter(Site == "01-01") %>% 
  mutate(transect_id = stringr::str_sub(Name, -1),
         site_transect = paste0(Site, "-", transect_id)) %>% 
  group_by(site_transect) %>%
  mutate(mo_since_start = as.numeric(interval(min(Month), Month)/weeks(1))) %>%
  ungroup() %>%
  # filter(Site == "05-02") %>% glimpse() %>% 
  # pivot_longer(TotalCarbon:TotalNitrogen, names_to = "chem", values_to = "conc") %>% 
  ggplot(aes(x = mo_since_start, y = TotalCarbon, group = site_transect, colour = Position)) + 
  # geom_point() + 
  geom_line(alpha = 0.7) + 
  scale_colour_brewer(type = "qual", palette = "Dark2") + 
  facet_grid(Treatment2~Position) + 
  coord_trans(y = "log")

## consider robust regression -- use the student t distribution as a likelihood

################################################################################

# Step 1: Model Formula 

Form1 <- bf( ~ Treatment2 + (1|Site), family = "gaussian")

# Step 2: Get Priors 

get_prior(Form1, data = Data2)

# Step 3: Set Priors 

peng_mass_prior <- c(
  prior(normal(5, 2), class = "Intercept"),
  prior(normal(0, 1), class = "b"),
  prior(exponential(.5), class = "sigma", lb = 0)
)

# Step 4: Run model with priors only 

peng_mass_prior_brm <- brm(
  formula = mass_sp_bf, 
  data = penguin_mass_island_rename,
  prior = peng_mass_prior,
  sample_prior = "only")

# Step 5: Look at results 



# Step 6: Run Model with data 





