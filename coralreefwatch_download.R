#!/usr/bin/env Rscript
library(argparse)
library(tidyverse)    # Core data manipulation: dplyr, purrr, readr, tibble, etc.
library(lubridate)    # Date-time extraction (year, month, day, hour, etc.)
library(furrr)        # Parallel processing using future_map()
library(future)       # Setup for parallel strategy (plan())
library(arrow)        # For reading parquet files

# Function to download and save a single file
download_file <- function(url, file) {
  cat("Processing file:", file, "
")
  
  result <- tryCatch({
    dt <- read_parquet(url)
    write_parquet(dt, file)
    
    if (!file.exists(file)) {
      message("⚠️ File was not saved properly: ", file)
      return(NULL)
    }
    
    return(file)
  },
  error = function(e) {
    message("❌ Error downloading file: ", file, " — ", conditionMessage(e))
    return(NULL)
  },
  warning = function(w) {
    message("⚠️ Warning for file: ", file, " — ", conditionMessage(w))
    return(NULL)
  })
  
  return(result)
}

# Main function to download data
main <- function(args) {
  
  # Create a data folder
  if (!dir.exists(args$output)) {
    dir.create(args$output)
  }
  
  # Create a data frame with year, month, start and end dates
  years <- args$start_year:args$end_year
  
  df <- expand_grid(
    year = years,
    month = 1:12) %>%
    mutate(
      yearmonth = sprintf("%04d-%02d", year, month),
      start_date = ym(yearmonth),
      end_date = ceiling_date(start_date, "month") - days(1)) %>%
    mutate(start_time = paste0(as.character(start_date), "T12:00:00Z"),
           end_time = paste0(as.character(end_date), "T12:00:00Z"),
           url = paste0("https://pae-paha.pacioos.hawaii.edu/erddap/griddap/dhw_5km.parquet?CRW_SST[(", start_time, "):1:(", end_time, ")][(", args$lat_min, "):1:(", args$lat_max, ")][(", args$lon_min, "):1:(", args$lon_max, ")]"),
           file = paste0(args$output, "/CRW_SST_", yearmonth, ".parquet"))
  
  # Get the url and file columns for parallel processing
  cases <- df %>%
    select(url, file)
  
  # Parallel plan
  num_cores <- ceiling(future::availableCores() * 0.7)
  plan(multisession, workers = num_cores)
  
  # Run in parallel
  results <- future_pmap(cases, download_file, .progress = TRUE)
  
  # Stop the parallel
  plan(sequential)
  
  # Read the parquet files and concat together
  parquet_files <- list.files(args$output, pattern = "*.parquet", full.names = TRUE)
  
  if (length(parquet_files) > 0) {
    # Lazy loading
    dataset <- open_dataset(parquet_files)
    
    # Collect into a data frame
    alldata <- dataset %>% collect()
    
    # Save the combined data
    output_file <- paste0(args$output, "/CRW_SST_alldata.parquet")
    write_parquet(alldata, output_file)
    cat("All data combined and saved to:", output_file, "
")
  } else {
    cat("No files were downloaded.
")
  }
}

# Argument parser
parser <- ArgumentParser(description = "Download Coral Reef Watch data")
parser$add_argument("--start_year", type = "integer", required = TRUE, help = "Start year for data download")
parser$add_argument("--end_year", type = "integer", required = TRUE, help = "End year for data download")
parser$add_argument("--lat_min", type = "double", required = TRUE, help = "Minimum latitude")
parser$add_argument("--lat_max", type = "double", required = TRUE, help = "Maximum latitude")
parser$add_argument("--lon_min", type = "double", required = TRUE, help = "Minimum longitude")
parser$add_argument("--lon_max", type = "double", required = TRUE, help = "Maximum longitude")
parser$add_argument("--output", type = "character", default = "data", help = "Output directory for parquet files")

# Parse arguments
args <- parser$parse_args()

# Run the main function
main(args)