# Read csv output from deployments field form

Reads a deployments CSV from either the legacy SPI field form or the
newer field data management app table format. The format is detected
automatically from the file header.

## Usage

``` r
read_deployments_csv(
  path,
  wlrs_project_name = NULL,
  cam_station = NULL,
  as_sf = TRUE
)
```

## Arguments

- path:

  path to the csv file

- wlrs_project_name:

  If you want to subset to a particular project or projects, supply the
  WLRS Project Name(s) as a character vector. Only applicable to the
  legacy field form format. If `NULL` (the default), reads all rows in
  the csv.

- cam_station:

  optional station data produced by
  [`read_sample_station_csv()`](https://bcgov.github.io/bccamtrap/reference/read_sample_station_csv.md),
  used to attach spatial coordinates. Required when reading the newer
  table format with `as_sf = TRUE`.

- as_sf:

  should the data be returned as an `sf` object of the station
  locations? Default `TRUE`

## Value

a data.frame (sf object if `as_sf = TRUE`) containing deployments csv
contents

## Details

Because the newer table format does not contain spatial coordinates,
supply a `cam_station` object (from
[`read_sample_station_csv()`](https://bcgov.github.io/bccamtrap/reference/read_sample_station_csv.md))
to attach station location data and produce a spatial output. If
`cam_station` is `NULL` and `as_sf = TRUE` when reading the newer
format, the function will error.
