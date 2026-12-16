test_that("read_sample_station_csv() reads cam-station-table format", {
  ret <- read_sample_station_csv(cam_station_path)
  expect_s3_class(ret, c("sample_station_info", "sf"))
  expect_contains(
    names(ret),
    c(
      "sample_station_label",
      "latitude_sample_station_dd",
      "longitude_sample_station_dd",
      "habitat_feature",
      "general_location"
    )
  )

  ret_no_sf <- read_sample_station_csv(cam_station_path, as_sf = FALSE)
  expect_false(inherits(ret_no_sf, "sf"))
  expect_s3_class(ret_no_sf, "sample_station_info")
})

test_that("read_deployments_csv() reads deployment-table format", {
  ret <- read_deployments_csv(deployment_table_path, as_sf = FALSE)
  expect_s3_class(ret, "deployments")
  expect_contains(
    names(ret),
    c(
      "deployment_label",
      "sample_station_label",
      "deployment_start",
      "deployment_end",
      "deployment_duration_days",
      "deployment_duration_valid"
    )
  )
})

test_that("read_deployments_csv() errors when as_sf = TRUE without cam_station", {
  expect_snapshot(
    read_deployments_csv(deployment_table_path, as_sf = TRUE),
    error = TRUE
  )
})

test_that("read_deployments_csv() with cam_station produces sf deployments", {
  stations <- read_sample_station_csv(cam_station_path)
  ret <- read_deployments_csv(deployment_table_path, cam_station = stations)
  expect_s3_class(ret, c("deployments", "sf"))
  expect_contains(
    names(ret),
    c(
      "latitude_sample_station_dd",
      "longitude_sample_station_dd",
      "habitat_feature",
      "general_location",
      "camera_make",
      "camera_model"
    )
  )
})

test_that("read_deployments_csv() matches stations within the same project", {
  stations <- read_sample_station_csv(cam_station_path)
  other_project <- stations
  other_project$project_name <- "Other Project"
  other_project$latitude_sample_station_dd <- 0
  stations_both <- rbind(stations, other_project)

  ret <- read_deployments_csv(
    deployment_table_path,
    cam_station = stations_both,
    as_sf = FALSE
  )
  expect_equal(nrow(ret), 1)
  expect_equal(
    ret$latitude_sample_station_dd,
    stations$latitude_sample_station_dd
  )
})

test_that("read_sample_station_csv() reads field-form format", {
  f <- test_path("sample-station-field-form.csv")

  ret <- read_sample_station_csv(f)
  expect_s3_class(ret, c("sample_station_info", "sf"))

  ret2 <- read_sample_station_csv(f, as_sf = FALSE)
  expect_false(inherits(ret2, "sf"))
  expect_s3_class(ret2, "sample_station_info")
})

test_that("read_sample_station_csv is like read_sample_station", {
  f <- test_path("sample-station-field-form.csv")

  ret <- read_sample_station_csv(f)
  ssi1 <- read_sample_station_info(test_meta_file1)

  common_names <- intersect(names(ret), names(ssi1))
  expect_snapshot(common_names)

  expect_equal(
    lapply(ret[common_names], class),
    lapply(ssi1[common_names], class)
  )

  # Columns present in field-form output but not SPI output
  expect_equal(
    setdiff(names(ret), names(ssi1)),
    "linked_project"
  )

  # Columns present in SPI output but not field-form output
  expect_equal(
    setdiff(names(ssi1), names(ret)),
    c(
      "study_area_photos",
      "utm_zone_sample_station",
      "easting_sample_station",
      "northing_sample_station",
      "number_of_cameras",
      "general_location",
      "sample_station_comments",
      "sample_station_photos",
      "site_description_date"
    )
  )
})

test_that("read_deployments_csv() reads field-form format", {
  f <- test_path("deployments-field-form.csv")

  ret <- read_deployments_csv(f)
  expect_s3_class(ret, c("deployments", "sf"))

  ret2 <- read_deployments_csv(f, as_sf = FALSE)
  expect_false(inherits(ret2, "sf"))
  expect_s3_class(ret2, "deployments")
})

test_that("read_deployments_csv is like read_deployments", {
  f <- test_path("deployments-field-form.csv")

  ret <- read_deployments_csv(f)
  ssi1 <- make_deployments(test_meta_file1)

  common_names <- intersect(names(ret), names(ssi1))
  expect_snapshot(common_names)

  expect_equal(
    lapply(ret[common_names], class),
    lapply(ssi1[common_names], class)
  )

  # Columns present in field-form output but not SPI output
  expect_equal(
    setdiff(names(ret), names(ssi1)),
    c(
      "surveyor_set",
      "visit_type_set",
      "battery_level_set",
      "battery_changed_set",
      "snow_stake_set",
      "time_lapse_end",
      "time_lapse_interval",
      "form_status",
      "visit_type_check",
      "battery_level_check",
      "camera_status_description_check",
      "surveyor_check",
      "sd_removed_check"
    )
  )

  # Columns present in SPI output but not field-form output
  expect_equal(
    setdiff(names(ssi1), names(ret)),
    c(
      "study_area_name",
      "surveyors",
      "date_time_checked",
      "sampling_end",
      "total_visit_or_deployment_time",
      "unit_of_total_time_code",
      "visit_type",
      "battery_level",
      "batteries_changed",
      "number_of_photos",
      "timelapse_photos",
      "bait_lure_type",
      "camera_visit_photos",
      "sd_downloaded_y_n",
      "images_classified_y_n",
      "timelapse_template_used",
      "data_qc_complete",
      "general_sampling_comments",
      "study_area_photos",
      "utm_zone_sample_station",
      "easting_sample_station",
      "northing_sample_station",
      "station_status",
      "number_of_cameras",
      "set_date",
      "general_location",
      "elevation_m",
      "slope_percent",
      "aspect_degrees",
      "crown_closure_percent",
      "camera_bearing_degrees",
      "camera_height_cm",
      "distance_to_feature_m",
      "visible_range_m",
      "habitat_feature",
      "lock",
      "code",
      "sample_station_comments",
      "sample_station_photos",
      "site_description_comments",
      "site_description_date",
      "access_notes"
    )
  )
})
