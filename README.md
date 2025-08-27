# Coral Reef Watch Data Downloader

This R script downloads sea surface temperature data from the Coral Reef Watch program, available through the [ERDDAP server](https://pae-paha.pacioos.hawaii.edu/erddap/griddap/dhw_5km.html).

## Usage

1. Install the required R packages: `tidyverse`, `lubridate`, `furrr`, `future`, and `arrow`.
2. Use the `download_crw` function from the `coralreefwatch_download.R` script in your own R script. See `example.R` for a full example.

### Example

```R
# Source the downloader script
source("coralreefwatch_download.R")

# Set the parameters for the data download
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
}
```

## Data

The script downloads data in monthly chunks to ensure efficient and reliable downloads. The data is stored in the [Apache Parquet](https://parquet.apache.org/) format, which is a columnar storage file format that is optimized for use with big data processing frameworks. 

## Data Description

The data is the daily global 5km sea surface temperature (SST) from the Coral Reef Watch program. The data is available from 1985 to the present.
