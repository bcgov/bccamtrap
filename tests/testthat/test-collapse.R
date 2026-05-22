wallow_path <- system.file(
  "extdata/example-data/Example-input-CSV_wallow-cams_Elk_Template_Wallows_v1.csv",
  package = "bccamtrap"
)
migration_path <- system.file(
  "extdata/example-data/Example-input-CSV_migration-cams_Migration_v1.csv",
  package = "bccamtrap"
)
migration_template <- system.file(
  "extdata/timelapse-templates/TimelapseTemplate_Elk_Migration_v1.tdb",
  package = "bccamtrap"
)

wallow_imgs <- read_image_data(wallow_path)
migration_imgs <- read_image_data(migration_path, template = migration_template)

migration_map <- data.frame(
  sample_station_label = "Kay-A",
  upstream = "L to R"
)

test_that("collapse_wallow_episodes() basic output", {
  cw <- collapse_wallow_episodes(wallow_imgs)
  expect_s3_class(cw, "data.frame")
  expect_contains(
    names(cw),
    c(
      "deployment_label",
      "episode_num",
      "species",
      "sample_station_label",
      "first_date_time",
      "last_date_time",
      "duration_s",
      "n_triggers",
      "total_count"
    )
  )
})

test_that("collapse_migration_episodes() basic output", {
  cm <- collapse_migration_episodes(migration_imgs, migration_map)
  expect_s3_class(cm, "data.frame")
  expect_contains(
    names(cm),
    c(
      "deployment_label",
      "episode_num",
      "species",
      "first_date_time",
      "migration_direction"
    )
  )
})

test_that("deployment_label is a grouping key, not a combined string", {
  cw <- collapse_wallow_episodes(wallow_imgs)
  # Each row should have exactly one deployment_label value (no semicolons)
  expect_false(any(grepl(";", cw$deployment_label)))
})

test_that("collapse functions retain deployment info when data is pre-merged", {
  stations <- read_sample_station_csv(cam_station_path)
  deps <- read_deployments_csv(
    deployment_table_path,
    cam_station = stations,
    as_sf = FALSE
  )
  merged <- merge_deployments_images(deps, migration_imgs, as_sf = FALSE)

  cm <- collapse_migration_episodes(merged, migration_map)

  expect_contains(
    names(cm),
    c(
      "deployment_start",
      "deployment_end",
      "latitude_sample_station_dd",
      "longitude_sample_station_dd",
      "habitat_feature",
      "camera_make",
      "camera_model",
      "general_location"
    )
  )

  # Deployment-level attributes should not be summed or concatenated
  expect_equal(cm$latitude_sample_station_dd, rep(50.149054, nrow(cm)))
  expect_equal(cm$camera_bearing, rep(28, nrow(cm)))
  expect_false(any(grepl(";", cm$habitat_feature)))
})
