# Coral Reef Watch Data Downloader

This R script downloads daily global 5 km resolution sea surface temperature data from the Coral Reef Watch program, available through the [ERDDAP server](https://pae-paha.pacioos.hawaii.edu/erddap/griddap/dhw_5km.html). The data is available from 1985 to the present.

The `coralreefwatech_download.R` function can be used to download data in monthly chunks and the data is stored in the [Apache Parquet](https://parquet.apache.org/) format, which is a columnar storage file format that is optimized for use with big data processing frameworks. 

## Usage

1. Install the required R packages: `tidyverse`, `lubridate`, `furrr`, `future`, and `arrow`.
2. Use the `download_crw` function from the `coralreefwatch_download.R` script in your own R script.
3. See `example.R` for a full example.


