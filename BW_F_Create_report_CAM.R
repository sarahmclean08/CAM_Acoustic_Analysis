
# Helper script to run Baleen_whale_analysis_report.Rmd

# load packages
library(pacman)
pacman::p_load(here, knitr)

################################################################################ 

# SET PARAMETERS

# required:

deployment = "ChedB_2020_12" # name of deployment to summarize
DriveLetter = "D:" 
Site = "Chedabucto_Bay"
metadata = "Deployment and Analysis Summary.xlsx" # name of metadata xlsx file - do not change unless necessary for special case
Bm_audible = TRUE # set as true if blue whale audible detector was used, false if annotations were opportunistic
missing_data = FALSE # set as true if there is missing data within deployment period

# if missing_data = TRUE, specify start and end date(s) of missing data period(s) (if false, this will be ignored)

# NOTES:
# 1) use format c("YYYY-MM-DD", "YYYY-MM-DD")
# 2) if missing data spans two years, list as two separate periods (ending Dec 31 and starting Jan 1)

missing_data_starts = c("2020-05-06")
missing_data_ends = c("2020-05-11")

################################################################################

# don't need to modify anything below

# define function
render_report <- function(
    deployment, DriveLetter, Site, metadata, Bm_audible, missing_data, missing_data_starts, missing_data_ends) {
  
  rmarkdown::render(
    here("RMarkdown_Report", "BW_Baleen_whale_analysis_report_CAM.Rmd"), 
    params = list(
      deployment = deployment,
      DriveLetter = DriveLetter,    # CHANGED: required for dynamic file paths in Rmd
      Site = Site,                  # CHANGED: required for dynamic file paths in Rmd
      metadata = metadata,
      Bm_audible = Bm_audible,
      missing_data = missing_data,
      missing_data_starts = missing_data_starts,
      missing_data_ends = missing_data_ends
    ),
    output_file = file.path(
      DriveLetter, Site, "Results", deployment,                              # CHANGED: generalized folder path
      paste0(deployment, "_analysis_report_", Sys.Date(), ".docx")           # CHANGED: dynamic filename
    )
  )
}

# render report based on parameters set above
render_report(
  deployment, DriveLetter, Site, metadata, Bm_audible, missing_data, missing_data_starts, missing_data_ends
)
