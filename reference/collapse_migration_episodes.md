# Collapse motion detection events into episodes

Collapse motion detection events into episodes

## Usage

``` r
collapse_migration_episodes(df, migration_map)
```

## Arguments

- df:

  a data frame of migration image data, read in with
  [`read_image_data()`](https://bcgov.github.io/bccamtrap/reference/read_image_data.md).

- migration_map:

  A small data.frame defining the upstream direction(s) of travel for
  each sample station. Valid upstream values are: `"L to R"`,
  `"R to L"`, `"T to B"`, `"B to T"`. Columns must include:

  - `sample_station_label`

  - `upstream`

  A station can have more than one upstream direction: give it one row
  per direction (e.g., `"R to L"` and `"T to B"`). An episode is
  `"upstream"` if it enters from the start of any of these directions,
  `"downstream"` if it enters from the opposite side, and `NA`
  otherwise. Station labels and directions are matched
  case-insensitively.

## Value

a data frame with motion detection events collapsed into 1 row per
episode, and summary information about each episode (e.g. duration,
number of triggers, total count, direction of travel, ...). Deployment
dates are included: if `df` was created with
[`merge_deployments_images()`](https://bcgov.github.io/bccamtrap/reference/merge_deployments_images.md),
they are carried through from there; otherwise they are calculated from
the time lapse photos in `df` with
[`make_deployment_dates()`](https://bcgov.github.io/bccamtrap/reference/make_deployment_dates.md).
