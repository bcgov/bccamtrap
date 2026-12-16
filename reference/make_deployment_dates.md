# Calculate deployment dates from timelapse images

Determine the start and end of each deployment from the "Time Lapse"
photos in image data, ignoring motion-detection photos. Time lapse
photos where the lens was obscured (`lens_obscured` is `TRUE`) are not
counted as active sampling, so a deployment starts at its first
unobscured time lapse photo and ends at its last one. Obscured photos in
the middle of a deployment do not shorten it, but they are counted in
`n_tl_photos_lens_obscured`, and days with no unobscured time lapse
photos are not counted in `n_days_active`.

## Usage

``` r
make_deployment_dates(image_data)
```

## Arguments

- image_data:

  data.frame of class `image_data`, as read in by
  [`read_image_data()`](https://bcgov.github.io/bccamtrap/reference/read_image_data.md).

## Value

a data.frame with one row per deployment and columns `deployment_start`,
`deployment_end`, `deployment_duration_days`, `n_days_active` (the
number of days with at least one unobscured time lapse photo),
`n_tl_photos` and `n_tl_photos_lens_obscured`. Deployments with no
unobscured time lapse photos have missing dates.
