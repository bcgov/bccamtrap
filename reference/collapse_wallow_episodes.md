# Collapse Wallow Episodes

Collapse Wallow Episodes

## Usage

``` r
collapse_wallow_episodes(df)
```

## Arguments

- df:

  a data frame of wallow image data, read in with
  [`read_image_data()`](https://bcgov.github.io/bccamtrap/reference/read_image_data.md).

## Value

a data frame with wallow image data collapsed into 1 row per episode,
and summary information about each episode (e.g. duration, number of
triggers, total count, social and wallow behaviour, ...). Deployment
dates are included: if `df` was created with
[`merge_deployments_images()`](https://bcgov.github.io/bccamtrap/reference/merge_deployments_images.md),
they are carried through from there; otherwise they are calculated from
the time lapse photos in `df` with
[`make_deployment_dates()`](https://bcgov.github.io/bccamtrap/reference/make_deployment_dates.md).
