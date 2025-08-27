# Example of how to use the Coral Reef Watch data downloader

# Source the downloader script
source("coralreefwatch_download.R")

# Set the parameters for the data download
# This example uses the Santa Barbara Channel as the area of interest
start_year <- 2022
end_year <- 2023
lat_min <- 33.5
lat_max <- 34.5
lon_min <- -120.6
lon_max <- -119
output_dir <- "data_example"

# Call the download function
crw_data <- download_crw(start_year, end_year, lat_min, lat_max, lon_min, lon_max, output_dir)

# You can now use the downloaded data in the 'crw_data' data frame
if (!is.null(crw_data)) {
  print(head(crw_data))
  
  # Save the data to a CSV file
  output_csv_path <- file.path(output_dir, "crw_data.csv")
  write.csv(crw_data, output_csv_path, row.names = FALSE)
  cat("Data saved to:", output_csv_path, "
")
}
