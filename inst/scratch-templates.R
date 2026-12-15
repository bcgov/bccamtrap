# Workflows for the elk migration and wallow camera projects, from importing
# image data and field forms through to one row per episode.
#
# Both workflows follow the same steps:
#   1. Read the Timelapse image data and QA it
#   2. Check lens obscured values and calculate deployment dates from the
#      unobscured "Time Lapse" photos
#   3. Read the camera station and deployment tables from the field app
#   4. Merge deployments with image data
#   5. Collapse motion-detection photos into episodes

# devtools::install_github("bcgov/bccamtrap")
library(bccamtrap)
library(dplyr)

# Example data is not distributed with the package. Download
# elk-example-data.zip from the project Google Drive and unzip it here.
example_data_dir <- "inst/extdata/example-data"

example_file <- function(file) {
  file.path(example_data_dir, file)
}
template_file <- function(file) {
  system.file("extdata", "timelapse-templates", file, package = "bccamtrap")
}

# Migration ---------------------------------------------------------------

## 1. Image data ----------------------------------------------------------

# The template name isn't in the file name, so supply it. Without `template`,
# read_image_data() asks you to choose one from a menu (#3 - Migration).
migration_data <- read_image_data(
  example_file("Example-input-CSV_migration-cams_Migration_v1.csv"),
  template = template_file("TimelapseTemplate_Elk_Migration_v1.tdb")
)

head(migration_data)
summary(migration_data)

migration_data_qa <- qa_image_data(
  migration_data,
  check_snow = FALSE,
  exclude_human_use = FALSE
)

## 2. Lens check and deployment dates -------------------------------------

# Errors if `lens_obscured` is missing or not TRUE/FALSE, and warns about time
# lapse photos with no value and deployments with no usable time lapse photos.
# merge_deployments_images() and collapse_migration_episodes() call this
# themselves; run it here to review the dates before going further.
migration_dates <- make_deployment_dates(migration_data)
migration_dates

## 3. Field form tables ---------------------------------------------------

migration_cam_stations <- read_sample_station_csv(
  example_file("cam-station-table.csv")
)

# `cam_station` adds the station coordinates, which the deployment table lacks
migration_deployments <- read_deployments_csv(
  example_file("deployment-table.csv"),
  cam_station = migration_cam_stations
)

## 4. Merge ---------------------------------------------------------------

# Warns about deployment labels found in only one of the two inputs, and about
# images taken outside the field form's set and check dates. Then replaces
# `deployment_start` and `deployment_end` with the image-based dates; the field
# form dates are kept in `field_deployment_start` and `field_deployment_end`.
# Use `deployment_dates = "field"` to keep the field form dates instead.
migration_images_merged <- merge_deployments_images(
  migration_deployments,
  migration_data
)

migration_images_merged |>
  sf::st_drop_geometry() |>
  distinct(
    deployment_label,
    deployment_start,
    deployment_end,
    field_deployment_start,
    field_deployment_end
  )

## 5. Collapse episodes ---------------------------------------------------

# The upstream direction of travel as seen by each station's camera:
# "L to R", "R to L", "T to B" or "B to T". Give a station one row per
# direction if more than one counts as upstream (e.g., SwampLake-B). Labels and
# directions are matched case-insensitively.
migration_map <- tribble(
  ~sample_station_label , ~upstream ,
  "Kay-A"               , "R to L"  ,
  "Kay-B"               , "R to L"  ,
  "UpperAdam-A"         , "L to R"  ,
  "UpperAdam-B"         , "R to L"  ,
  "SwampLake-A"         , "L to R"  ,
  "SwampLake-B"         , "R to L"  ,
  "SwampLake-B"         , "T to B"  ,
  "MerrillLk-A"         , "L to R"  ,
  "Salmon4-A"           , "R to L"  ,
  "Salmon-A"            , "R to L"  ,
  "Salmon-B"            , "L to R"  ,
  "Memekay-A"           , "L to R"
)

# One row per deployment, episode and species, with `migration_direction`
# (upstream/downstream) and the deployment attributes and dates from the merge.
# Unmerged image data also works: deployment dates are then calculated from
# the images, but there is no station or camera information.
migration_collapsed <- collapse_migration_episodes(
  migration_images_merged,
  migration_map = migration_map
)

migration_collapsed

# Wallow ------------------------------------------------------------------

## 1. Image data ----------------------------------------------------------

# Original wallow template: the template name is in the file name, so it is
# detected automatically.
wallow_elk_data <- read_image_data(
  example_file("Example-input-CSV_wallow-cams_Elk_Template_Wallows_v1.csv")
)

# Updated approach: the template name isn't in the file name, so supply it
# (or choose #4 - Wallows from the menu).
new_wallow_elk_data <- read_image_data(
  example_file("Example-input-CSV_wallow-cams_updated_approach.csv"),
  template = template_file("TimelapseTemplate_Elk_Wallows_v1.tdb")
)

summary(wallow_elk_data)
summary(new_wallow_elk_data)

wallow_elk_data_qa <- qa_image_data(
  wallow_elk_data,
  check_snow = FALSE,
  exclude_human_use = FALSE
)

new_wallow_elk_data_qa <- qa_image_data(
  new_wallow_elk_data,
  check_snow = FALSE,
  exclude_human_use = FALSE
)

## 2. Lens check and deployment dates -------------------------------------

make_deployment_dates(wallow_elk_data)
make_deployment_dates(new_wallow_elk_data)

## 3 and 4. Field form tables and merge -----------------------------------

# Wallow projects use the same camera station and deployment table formats as
# migration. The example tables only contain the migration station Kay-A, so
# these steps are shown but not run here. With the wallow project's tables:
#
# wallow_cam_stations <- read_sample_station_csv("path/to/cam-station-table.csv")
#
# wallow_deployments <- read_deployments_csv(
#   "path/to/deployment-table.csv",
#   cam_station = wallow_cam_stations
# )
#
# new_wallow_images_merged <- merge_deployments_images(
#   wallow_deployments,
#   new_wallow_elk_data
# )

## 5. Collapse episodes ---------------------------------------------------

# One row per deployment, episode and species, with a TRUE/FALSE column for
# each wallow (`wallow_*`) and social (`social_*`) behaviour seen. Pass the
# merged data when available to carry through deployment attributes; with
# unmerged image data, as here, deployment dates are calculated from the
# images.
wallow_collapsed <- collapse_wallow_episodes(wallow_elk_data)
wallow_collapsed

new_wallow_collapsed <- collapse_wallow_episodes(new_wallow_elk_data)
new_wallow_collapsed
