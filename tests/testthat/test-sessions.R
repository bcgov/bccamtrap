test_that("creating a deployments table works", {
  out <- make_deployments(test_meta_file1)
  expect_s3_class(out, c("deployments", "sf"))
  out <- make_deployments(test_meta_file1, as_sf = FALSE)
  expect_s3_class(out, c("deployments", "data.frame"))
  expect_false(inherits(out, "sf"))

  expect_snapshot_value(lapply(out, class), style = "json2")

  out2 <- make_deployments(test_meta_file1)
  expect_s3_class(out2, c("deployments", "sf"))
  out2 <- make_deployments(test_meta_file1, as_sf = FALSE)
  expect_s3_class(out, c("deployments", "data.frame"))
  expect_false(inherits(out2, "sf"))

  expect_snapshot_value(lapply(out2, class), style = "json2")
})

test_that("make_deployment_validity_columns() flags missing and zero-length deployments", {
  x <- data.frame(
    deployment_start = as.Date(c("2025-05-01", "2025-05-01", "2025-05-01")),
    deployment_end = as.Date(c("2025-05-10", "2025-05-01", NA))
  )
  expect_equal(
    make_deployment_validity_columns(x)$deployment_duration_valid,
    c(TRUE, FALSE, FALSE)
  )

  x$sampling_end <- as.Date(c(NA, "2025-05-01", "2025-05-01"))
  expect_equal(
    make_deployment_validity_columns(x)$deployment_duration_valid,
    c(FALSE, FALSE, FALSE)
  )

  x$sampling_end <- as.Date("2025-05-10")
  expect_equal(
    make_deployment_validity_columns(x)$deployment_duration_valid,
    c(TRUE, FALSE, FALSE)
  )
})

test_that("make_sample_sessions()", {
  imgs <- read_image_data(test_dir_1)

  sessions <- make_sample_sessions(imgs)

  expect_s3_class(sessions, "sample_sessions")

  expect_snapshot(sessions)

  sessions_diff_start_end <- make_sample_sessions(
    imgs,
    sample_start_date = "2022-12-16",
    sample_end_date = "2023-02-05"
  )

  expect_true(all(
    sessions_diff_start_end$sample_start_date >=
      lubridate::as_datetime("2022-12-16")
  ))
  expect_true(all(
    sessions_diff_start_end$sample_end_date <=
      lubridate::as_datetime("2023-02-05")
  ))
  expect_snapshot(sessions_diff_start_end)

  imgs2 <- read_image_data(test_dir_2)

  sessions2 <- make_sample_sessions(imgs2)

  expect_s3_class(sessions2, "sample_sessions")

  expect_snapshot(sessions2)
})

local_tl_images <- function(lens_obscured) {
  dt <- lubridate::as_datetime(c(
    "2025-05-01 12:00:00",
    "2025-05-02 12:00:00",
    "2025-05-03 12:00:00",
    "2025-05-04 12:00:00",
    "2025-05-05 12:00:00",
    "2025-05-02 08:15:00",
    "2025-05-06 12:00:00"
  ))
  as.image_data(
    data.frame(
      study_area_name = "A",
      sample_station_label = rep(c("S1", "S2"), c(6, 1)),
      deployment_label = rep(c("S1_1", "S2_1"), c(6, 1)),
      date_time = dt,
      trigger_mode = rep(
        c("Time Lapse", "Motion Detection", "Time Lapse"),
        c(5, 1, 1)
      ),
      lens_obscured = lens_obscured
    ),
    template = "test"
  )
}

test_that("make_deployment_dates() uses unobscured time lapse photos only", {
  imgs <- local_tl_images(c(TRUE, FALSE, TRUE, FALSE, TRUE, FALSE, FALSE))

  out <- make_deployment_dates(imgs)

  expect_equal(out$deployment_label, c("S1_1", "S2_1"))
  expect_equal(
    out$deployment_start,
    lubridate::as_datetime(c("2025-05-02 12:00:00", "2025-05-06 12:00:00"))
  )
  expect_equal(
    out$deployment_end,
    lubridate::as_datetime(c("2025-05-04 12:00:00", "2025-05-06 12:00:00"))
  )
  expect_equal(out$deployment_duration_days, c(2, 0))
  expect_equal(out$n_days_active, c(2L, 1L))
  expect_equal(out$n_tl_photos, c(5L, 1L))
  expect_equal(out$n_tl_photos_lens_obscured, c(3L, 0L))
})

test_that("make_deployment_dates() counts each active day once", {
  imgs <- local_tl_images(rep(FALSE, 7))
  imgs$date_time[2] <- lubridate::as_datetime("2025-05-01 18:00:00")

  out <- make_deployment_dates(imgs)

  expect_equal(out$n_days_active, c(4L, 1L))
  expect_equal(out$n_tl_photos, c(5L, 1L))
})

test_that("make_deployment_dates() warns when a deployment has no usable photos", {
  imgs <- local_tl_images(c(FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, TRUE))
  expect_snapshot(out <- make_deployment_dates(imgs))
  expect_equal(out$deployment_start[2], lubridate::as_datetime(NA))
  expect_equal(out$n_days_active, c(5L, 0L))
  expect_equal(out$n_tl_photos_lens_obscured, c(0L, 1L))
})

test_that("make_deployment_dates() errors when a deployment label has two stations", {
  imgs <- local_tl_images(rep(FALSE, 7))
  imgs$deployment_label <- "S1_1"
  expect_snapshot(make_deployment_dates(imgs), error = TRUE)
})

test_that("make_deployment_dates() checks the lens_obscured column", {
  imgs <- local_tl_images(c(NA, FALSE, FALSE, FALSE, FALSE, NA, FALSE))
  expect_snapshot(out <- make_deployment_dates(imgs))
  expect_equal(
    out$deployment_start[1],
    lubridate::as_datetime("2025-05-01 12:00:00")
  )

  imgs$lens_obscured <- "false"
  expect_snapshot(make_deployment_dates(imgs), error = TRUE)

  imgs$lens_obscured <- NULL
  expect_snapshot(make_deployment_dates(imgs), error = TRUE)
})
