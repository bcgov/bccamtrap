# Merge image data with deployment data

Attach deployment metadata with image data.

## Usage

``` r
merge_deployments_images(
  deployments,
  image_data,
  drop_unjoined = FALSE,
  as_sf = TRUE,
  deployment_dates = c("images", "field")
)
```

## Arguments

- deployments:

  deployments data, as created by
  [`make_deployments()`](https://bcgov.github.io/bccamtrap/reference/make_deployments.md)

- image_data:

  data.frame of class `image_data`, as read in by
  [`read_image_data()`](https://bcgov.github.io/bccamtrap/reference/read_image_data.md).

- drop_unjoined:

  if there are unmatched `deployment_labels` between deployments and
  image data, should they be dropped from the output (this is equivalent
  to a
  [`dplyr::inner_join()`](https://dplyr.tidyverse.org/reference/mutate-joins.html))?
  Default is `FALSE`.

- as_sf:

  should the data be returned as an `sf` object of the station
  locations? Default `TRUE`

- deployment_dates:

  Source of `deployment_start` and `deployment_end`: `"images"` (the
  default) calculates them from unobscured time lapse photos with
  [`make_deployment_dates()`](https://bcgov.github.io/bccamtrap/reference/make_deployment_dates.md);
  `"field"` keeps the dates from `deployments`.

## Value

`data.frame` of class `image_data`, with `deployment` columns attached

## Details

By default, `deployment_start` and `deployment_end` are replaced with
dates calculated from the image data by
[`make_deployment_dates()`](https://bcgov.github.io/bccamtrap/reference/make_deployment_dates.md):
the first and last "Time Lapse" photos where the lens was not obscured.
The dates from the deployments field form are kept in
`field_deployment_start` and `field_deployment_end`, and
`deployment_duration_days` and `deployment_duration_valid` are
recalculated from the image-based dates. The number of days with at
least one unobscured time lapse photo is added in `n_days_active`.
