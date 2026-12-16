# Read csv output from sample station field form

Reads a sample station CSV from either the legacy SPI field form or the
newer field data management app table format. The format is detected
automatically from the file header.

## Usage

``` r
read_sample_station_csv(path, wlrs_project_name = NULL, as_sf = TRUE)
```

## Arguments

- path:

  path to the csv file

- wlrs_project_name:

  If you want to subset to a particular project or projects, supply the
  WLRS Project Name(s) as a character vector. Only applicable to the
  legacy field form format. If `NULL` (the default), reads all rows in
  the csv.

- as_sf:

  should the data be returned as an `sf` object of the station
  locations? Default `TRUE`

## Value

a data.frame (sf object if `as_sf = TRUE`) containing sample station csv
contents
