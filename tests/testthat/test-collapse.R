migration_template <- system.file(
  "extdata/timelapse-templates/TimelapseTemplate_Elk_Migration_v1.tdb",
  package = "bccamtrap"
)

wallow_imgs <- read_image_data(wallow_path)
migration_imgs <- read_image_data(migration_path, template = migration_template)

migration_map <- data.frame(
  sample_station_label = "Kay-A",
  upstream = "R to L"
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

travel_episodes <- data.frame(
  sample_station_label = "SwampLake-B",
  episode_num = as.character(1:5),
  direction_of_travel = c(
    "Enters from right",
    "Enters from top",
    "Enters from left",
    "Enters from bottom",
    "Unk"
  )
)

test_that("make_travel_direction() handles multiple upstream directions", {
  map <- data.frame(
    sample_station_label = c("SwampLake-B", "SwampLake-B"),
    upstream = c("R to L", "T to B")
  )
  out <- make_travel_direction(travel_episodes, map)

  expect_equal(out$episode_num, travel_episodes$episode_num)
  expect_equal(
    out$migration_direction,
    c("upstream", "upstream", "downstream", "downstream", NA)
  )
})

test_that("make_travel_direction() matches case-insensitively", {
  map <- data.frame(
    sample_station_label = c("SwampLaKe-B", "swamplake-b"),
    upstream = c("r to l", "T TO B")
  )
  out <- make_travel_direction(travel_episodes, map)

  expect_equal(
    out$migration_direction,
    c("upstream", "upstream", "downstream", "downstream", NA)
  )
  expect_equal(out$direction_of_travel[1], "enters from right")
})

test_that("make_travel_direction() checks migration_map", {
  map <- data.frame(sample_station_label = "SwampLake-B", upstream = "up")
  expect_snapshot(make_travel_direction(travel_episodes, map), error = TRUE)

  map <- data.frame(
    sample_station_label = "SwampLake-B",
    upstream = c("L to R", "R to L")
  )
  expect_snapshot(make_travel_direction(travel_episodes, map), error = TRUE)

  map <- data.frame(sample_station_label = "Kay-A", upstream = "R to L")
  expect_snapshot(out <- make_travel_direction(travel_episodes, map))
  expect_equal(out$migration_direction, rep(NA_character_, 5))
})

test_that("collapse_migration_episodes() adds image-based deployment dates", {
  cm <- collapse_migration_episodes(migration_imgs, migration_map)
  dates <- make_deployment_dates(migration_imgs)

  expect_all_equal(cm$deployment_start, dates$deployment_start)
  expect_all_equal(cm$deployment_end, dates$deployment_end)
  expect_all_equal(cm$n_tl_photos, dates$n_tl_photos)
  expect_all_equal(cm$n_days_active, dates$n_days_active)
})

test_that("collapse_wallow_episodes() adds image-based deployment dates", {
  cw <- collapse_wallow_episodes(wallow_imgs)
  dates <- make_deployment_dates(wallow_imgs)

  expect_all_equal(cw$deployment_start, dates$deployment_start)
  expect_all_equal(cw$deployment_end, dates$deployment_end)
  expect_all_equal(cw$n_tl_photos, dates$n_tl_photos)
  expect_all_equal(cw$n_days_active, dates$n_days_active)
})

test_that("deployment_label is a grouping key, not a combined string", {
  cw <- collapse_wallow_episodes(wallow_imgs)
  # Each row should have exactly one deployment_label value (no semicolons)
  expect_false(any(grepl(";", cw$deployment_label)))
})

test_that("collapse functions error when a deployment label has two stations", {
  imgs <- migration_imgs
  imgs$sample_station_label[1] <- "Other-A"
  expect_snapshot(
    collapse_migration_episodes(imgs, migration_map),
    error = TRUE
  )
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

  dates <- make_deployment_dates(migration_imgs)
  expect_all_equal(cm$deployment_start, dates$deployment_start)
  expect_all_equal(cm$deployment_end, dates$deployment_end)
  expect_all_equal(cm$field_deployment_start, deps$deployment_start)
  expect_all_equal(cm$field_deployment_end, deps$deployment_end)
  expect_all_equal(cm$n_tl_photos, dates$n_tl_photos)
  expect_all_equal(cm$n_days_active, dates$n_days_active)
})

test_that("merge_deployments_images() uses image-based deployment dates", {
  stations <- read_sample_station_csv(cam_station_path)
  deps <- read_deployments_csv(
    deployment_table_path,
    cam_station = stations,
    as_sf = FALSE
  )
  dates <- make_deployment_dates(migration_imgs)

  merged <- merge_deployments_images(deps, migration_imgs, as_sf = FALSE)
  expect_all_equal(merged$deployment_start, dates$deployment_start)
  expect_all_equal(merged$deployment_end, dates$deployment_end)
  expect_all_equal(
    merged$deployment_duration_days,
    dates$deployment_duration_days
  )
  expect_all_equal(merged$field_deployment_start, deps$deployment_start)
  expect_all_equal(merged$field_deployment_end, deps$deployment_end)
  expect_all_equal(merged$n_days_active, dates$n_days_active)

  merged_field <- merge_deployments_images(
    deps,
    migration_imgs,
    as_sf = FALSE,
    deployment_dates = "field"
  )
  expect_all_equal(merged_field$deployment_start, deps$deployment_start)
  expect_all_equal(merged_field$deployment_end, deps$deployment_end)
  expect_equal(grep("^field_", names(merged_field), value = TRUE), character())
})
