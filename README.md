# Coral Reef Watch Data Downloader

This R script downloads sea surface temperature data from the Coral Reef Watch program, available through the [ERDDAP server](https://pae-paha.pacioos.hawaii.edu/erddap/griddap/dhw_5km.html).

## Usage

1. Install the required R packages (see `dependencies.R`).
2. Run the script from the command line, providing the desired years and bounding box as arguments.

```bash
Rscript coralreefwatch_download.R --start_year 2022 --end_year 2023 --lat_min 33.5 --lat_max 34.5 --lon_min -120.6 --lon_max -119
```

## Data

The script downloads data in parquet format and saves it in the `data` directory.
