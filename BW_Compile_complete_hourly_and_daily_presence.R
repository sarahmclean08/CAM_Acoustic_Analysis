#compile all baleen whale results together
library(pacman)
p_load(tidyverse, lubridate,readxl)

# CHANGE THESE ----

deployment_code <- "ChedB_2020_12" # input deployment code
# RUN THESE ----

folder_path <-  paste0(r"(D:\Chedabucto_Bay\Results\ChedB_2020_12\)")

## Bring in metadata ----
metadata.in<- read_excel(r"(R:\\Oceans & Habitat\OCMD\XCut\MEQ\MEQ 2017 onwards\Coastal acoustic monitoring\Deployment and Analysis Summary.xlsx)",sheet=2)


metadata <- metadata.in %>%
  fill(Site) %>% 
  mutate(across(where(is.character),~na_if(.,"NA"))) %>% 
  filter_at(vars(`In-Water Start Date`,`In-Water End Date`),all_vars(!is.na(.))) %>%
  mutate_all(~(gsub('Sept',"Sep",.)))%>% 
  mutate(`In-Water Start Date` = as.Date(`In-Water Start Date`,"%b %d %Y"),
         `In-Water End Date` = as.Date(`In-Water End Date`,"%b %d %Y")) %>% 
  mutate(Station = case_when(Site=="Chebucto Head"~"ChebH",
                             Site=="Chedabucto Bay"~"ChedB",
                             Site=="Lunenburg"~"Lburg",
                             Site=="Eastern Shore Islands"~"ESI",
                             Site=="Scatarie"~"SCAT",
                             Site=="Ingonish"~"INGO",
                             Site=="Cap Auget"~"CapAug",
                             Site=="Janvrin"~"JAN",
                             Site=="Kelp Rocks"~"KLP")) %>% 
  mutate(Year=format.Date(`In-Water Start Date`, "%Y"),
         Month= format.Date(`In-Water Start Date`, "%m")) %>% 
  mutate(Deployment= str_c(Station, Year, Month, sep="_")) %>% 
  filter(Deployment == deployment_code) %>% 
  transmute(
    Deployment,
    start = as_date(`In-Water Start Date`, format = "%b %d %Y") + days(1),
    end   = as_date(`In-Water End Date`,   format = "%b %d %Y") - days(1)
  )
  

##Import BW results----
BW.in <- list.files(folder_path, pattern = "^BWOnly_", full.names = TRUE) %>% 
  read_csv()

# Remove incorrects, non-animal detections, format ----
BWres <- BW.in %>% 
  select(`Start date and time (UTC)`, Species, `Call type`, V25) %>%
  filter(grepl(paste0("^(UN\\|)?(?:", paste(c('BW'), collapse = "|"), ")$"), Species)) %>% 
  mutate(
    detechour = floor_date(`Start date and time (UTC)`, "hour"),  # CHANGED: hourly
    detecdate = as.Date(`Start date and time (UTC)`),
    calltype = `Call type`,
    callcat = V25
  ) %>% 
  mutate(
    definite = ifelse(!grepl("^(UN\\|)", Species), 1, 0),
    possible = ifelse(grepl("^(UN\\|)", Species), 1, 0)
  ) %>% 
  mutate(
    species = case_when((Species == "BW" | Species == "UN|BW") ~ "Bm")
  ) %>% 
  group_by(detechour, detecdate, species, callcat, calltype) %>%  # CHANGED: group by hour
  summarise(
    definite = ifelse(1 %in% definite, 1, 0),
    possible = ifelse(1 %in% possible, 1, 0),
    .groups = "drop"
  ) %>%
  mutate(
    presence = case_when(
      definite > 0 ~ 'H',
      definite == 0 & possible > 0 ~ 'P',
      TRUE ~ 'N'
    )
  ) %>% 
  select(!c(definite, possible))

## Remove hours not included in effort ---- CAM includes these days
#BWres <- BWres %>% 
  #filter(detechour > metadata$start) %>% 
  #filter(detechour < metadata$end)

## Write to CSV ----
write_csv(BWres, paste0(folder_path, deployment_code, "_bluewhale_hourlypresence.csv"))  # CHANGED name
