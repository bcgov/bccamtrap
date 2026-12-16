# Changelog

## bccamtrap (development version)

- [`collapse_migration_episodes()`](https://bcgov.github.io/bccamtrap/reference/collapse_migration_episodes.md)
  and
  [`collapse_wallow_episodes()`](https://bcgov.github.io/bccamtrap/reference/collapse_wallow_episodes.md)
  now work correctly when image data covers more than one deployment.
  Episodes are kept separate for each deployment, so an episode number
  that appears in two deployments is no longer counted as one episode.
  When image data is first combined with deployment information using
  [`merge_deployments_images()`](https://bcgov.github.io/bccamtrap/reference/merge_deployments_images.md),
  details such as station location, deployment dates, camera make and
  model, and habitat now appear in the episode summary exactly as they
  were recorded, instead of being added together or joined into a list.
  ([\#41](https://github.com/bcgov/bccamtrap/issues/41),
  [\#42](https://github.com/bcgov/bccamtrap/issues/42))

- [`collapse_migration_episodes()`](https://bcgov.github.io/bccamtrap/reference/collapse_migration_episodes.md)
  and
  [`collapse_wallow_episodes()`](https://bcgov.github.io/bccamtrap/reference/collapse_wallow_episodes.md)
  now include the start and end date of each deployment in the episode
  summary. These dates come from the deployment’s time lapse photos (see
  [`make_deployment_dates()`](https://bcgov.github.io/bccamtrap/reference/make_deployment_dates.md)).
  When the data was first combined with
  [`merge_deployments_images()`](https://bcgov.github.io/bccamtrap/reference/merge_deployments_images.md),
  the dates from that step are used, and the dates recorded on the field
  form and the number of time lapse photos are also included.
  ([\#42](https://github.com/bcgov/bccamtrap/issues/42))

- [`collapse_migration_episodes()`](https://bcgov.github.io/bccamtrap/reference/collapse_migration_episodes.md)
  now allows a station to have more than one upstream direction of
  travel, for example when animals moving right to left and top to
  bottom are both heading upstream. Each upstream direction is entered
  as its own row in `migration_map`. Previously this gave two rows for
  every episode at that station, each with a different direction. There
  is now an error if a direction is not one of “L to R”, “R to L”, “T to
  B” or “B to T”, or if a station has opposite directions both listed as
  upstream, and a warning if a station in the image data is missing from
  `migration_map`.
  ([\#41](https://github.com/bcgov/bccamtrap/issues/41))

- [`fill_spi_template_ff()`](https://bcgov.github.io/bccamtrap/reference/fill_spi_template_ff.md)
  and the Shiny app can now fill in the SPI template using the camera
  station and deployment tables from the new field data app, as well as
  the older field forms. The new tables have no study area name, so the
  project name is used instead. In the Shiny app, load the camera
  station table before the deployment table.
  ([\#42](https://github.com/bcgov/bccamtrap/issues/42))

- New
  [`make_deployment_dates()`](https://bcgov.github.io/bccamtrap/reference/make_deployment_dates.md)
  works out when each camera was actually recording, using only its time
  lapse photos and ignoring any where the lens was covered. Each
  deployment starts on its first time lapse photo with a clear lens and
  ends on its last one. Covered-lens photos in the middle of a
  deployment do not shorten it, but the number of them is reported. It
  also counts the number of days with at least one clear-lens time lapse
  photo, so days when the lens was covered are left out. There is an
  error if the “Lens Obscured” column is missing or doesn’t contain
  true/false values, and a warning if any time lapse photos have no
  “Lens Obscured” value (these are treated as not covered) or if a
  deployment has no time lapse photos with a clear lens (its dates are
  left blank). ([\#42](https://github.com/bcgov/bccamtrap/issues/42))

- [`make_deployments()`](https://bcgov.github.io/bccamtrap/reference/make_deployments.md)
  now marks deployments that start and end on the same day as not valid.
  Previously, deployments read from the SPI data sheet were marked as
  valid even when they lasted 0 days.

- [`merge_deployments_images()`](https://bcgov.github.io/bccamtrap/reference/merge_deployments_images.md)
  now uses deployment start and end dates worked out from the time lapse
  photos (see
  [`make_deployment_dates()`](https://bcgov.github.io/bccamtrap/reference/make_deployment_dates.md))
  instead of the dates on the field form, and recalculates each
  deployment’s length and whether it is valid from these dates. The
  dates from the field form are kept in separate columns,
  `field_deployment_start` and `field_deployment_end`. Setting
  `deployment_dates = "field"` uses the field form dates, as before.
  There is now an error if the same deployment label is used for more
  than one station, study area or project, instead of their data being
  mixed up. ([\#42](https://github.com/bcgov/bccamtrap/issues/42))

- [`read_deployments_csv()`](https://bcgov.github.io/bccamtrap/reference/read_deployments_csv.md)
  can now read the deployment table exported from the new field data
  app, as well as the older field form, and works out which one it has
  been given. The new table doesn’t include station coordinates; to add
  them (which is needed to map the deployments), supply the station
  table read with
  [`read_sample_station_csv()`](https://bcgov.github.io/bccamtrap/reference/read_sample_station_csv.md)
  using `cam_station`.
  ([\#42](https://github.com/bcgov/bccamtrap/issues/42))

- [`read_sample_station_csv()`](https://bcgov.github.io/bccamtrap/reference/read_sample_station_csv.md)
  can now read the camera station table exported from the new field data
  app, as well as the older field form, and works out which one it has
  been given. ([\#42](https://github.com/bcgov/bccamtrap/issues/42))
