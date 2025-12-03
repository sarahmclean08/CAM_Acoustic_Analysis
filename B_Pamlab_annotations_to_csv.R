# Compile Pamlab annotations into a csv, for multi-species csvs

# G. Macklin 2022 (based on script by P. Emery)


# Download and install packages if not already installed: data.table, tidyverse, here
if (!require("pacman")) install.packages("pacman")

# Then open the packages
library(pacman)
p_load(data.table, tidyverse)

### EDIT THESE:
file_path <- r"(F:\Ingonish\DS_Files\8_2021Nov18-2022Apr22_UTC_SPLIT_DS3\annotations)" #copy file path to annotations folder within recording folder, paste inside r"( )"

deployment_code <- "INGO_2021_11" #input deployment code here STN_YYYY_MM

DriveLetter <- "F:"

Site <- "Ingonish"


### RUN THESE:

AnalysisCode <- "DPA" #input analysis code here
SpeciesCode <- "MB" # input species code here

file_list <- list.files(file_path, pattern = ".log", full.names = TRUE)


# Then merge them together into a single dataframe

annomerge <- rbindlist(sapply(file_list, fread, simplify = FALSE, USE.NAMES = TRUE, fill=TRUE), fill= TRUE)%>%
  mutate(filename = str_extract(Soundfile, "[^\\\\]*$"), .after=Soundfile) %>% 
  mutate(Deployment= deployment_code,
         Station= str_extract(Deployment, "^[^_]+")) 
  


# Export csv file
output_file = paste0(deployment_code,"_",AnalysisCode,"_",SpeciesCode, "_Annotations_",Sys.Date(),".csv")
write_csv(annomerge, paste0(DriveLetter, Site,"\\Results\\",deployment_code,"\\",output_file))
write_csv(annomerge, paste0(r"(R:\Oceans & Habitat\OCMD\XCut\MEQ\MEQ 2017 onwards\Coastal acoustic monitoring\Data Analysis\LFDCS Analysis Results\)", Site,"\\Results\\",deployment_code,"\\",output_file))
