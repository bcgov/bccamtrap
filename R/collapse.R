#' Collapse motion detection events into episodes
#'
#' @param df a data frame of migration image data, read in with `read_image_data()`.
#' @param migration_map A small data.frame defining the upstream
#'   direction(s) of travel for each sample station. Valid upstream values
#'   are: `"L to R"`, `"R to L"`, `"T to B"`, `"B to T"`. Columns must
#'   include:
#'   - `sample_station_label`
#'   - `upstream`
#'
#'   A station can have more than one upstream direction: give it one row per
#'   direction (e.g., `"R to L"` and `"T to B"`). An episode is `"upstream"`
#'   if it enters from the start of any of these directions, `"downstream"` if
#'   it enters from the opposite side, and `NA` otherwise. Station labels and
#'   directions are matched case-insensitively.
#'
#' @returns a data frame with motion detection events collapsed into 1 row per
#' episode, and summary information about each episode (e.g. duration, number
#' of triggers, total count, direction of travel, ...). Deployment dates are
#' included: if `df` was created with [merge_deployments_images()], they are
#' carried through from there; otherwise they are calculated from the time
#' lapse photos in `df` with [make_deployment_dates()].
#'
#' @export
collapse_migration_episodes <- function(df, migration_map) {
  check_unique_deployment_labels(df)
  df <- add_image_deployment_dates(df)
  df <- prep_for_collapse(df)
  df_collapsed <- collapse_episodes(df, "migration")
  make_travel_direction(df_collapsed, migration_map)
}

#' Collapse Wallow Episodes
#'
#' @param df a data frame of wallow image data, read in with `read_image_data()`.
#'
#' @returns a data frame with wallow image data collapsed into 1 row per
#' episode, and summary information about each episode (e.g. duration, number
#' of triggers, total count, social and wallow behaviour, ...). Deployment
#' dates are included: if `df` was created with [merge_deployments_images()],
#' they are carried through from there; otherwise they are calculated from the
#' time lapse photos in `df` with [make_deployment_dates()].
#'
#' @export
collapse_wallow_episodes <- function(df) {
  check_unique_deployment_labels(df)
  df <- add_image_deployment_dates(df)
  df <- prep_for_collapse(df)
  df_collapsed <- collapse_episodes(df, "wallow")
  make_wallow_behaviour_columns(df_collapsed)
}

add_image_deployment_dates <- function(df) {
  if ("deployment_start" %in% names(df)) {
    return(df)
  }
  image_dates <- dplyr::select(
    make_deployment_dates(df),
    -dplyr::any_of(c("study_area_name", "sample_station_label"))
  )
  dplyr::left_join(df, image_dates, by = "deployment_label")
}

prep_for_collapse <- function(df) {
  if (length(grep("antler_?class", names(df))) > 1) {
    cli::cli_abort("More than one column with antler class data")
  }

  df |>
    dplyr::filter(
      .data$trigger_mode == "Motion Detection",
      .data$species != "",
      !is.na(.data$species)
    ) |>
    dplyr::rename(
      "antler_class" = matches("antler_?class")
    ) |>
    dplyr::mutate(
      episode_num = gsub("^([0-9]+).*", "\\1", .data$episode)
    )
}

collapse_episodes <- function(df, which = c("migration", "wallow")) {
  which <- match.arg(which)

  deploy_cols <- deployment_retain_cols()

  collapsed_df <- df |>
    dplyr::group_by(
      .data$deployment_label,
      .data$episode_num,
      .data$species,
      dplyr::across(dplyr::any_of(c("sample_station_label", "study_area_name")))
    ) |>
    dplyr::summarise(
      first_date_time = min(.data$date_time, na.rm = TRUE),
      last_date_time = max(.data$date_time, na.rm = TRUE),
      duration_s = as.numeric(difftime(
        .data$last_date_time,
        .data$first_date_time,
        units = "secs"
      )),
      n_triggers = dplyr::n(),
      wallow_behaviour_list = if (which == "wallow") {
        list(unique(stats::na.omit(unlist(strsplit(
          .data$elk_behaviour_wallow,
          ",(\\s*)?"
        )))))
      },
      social_behaviour_list = if (which == "wallow") {
        list(unique(stats::na.omit(unlist(strsplit(
          .data$elk_behaviour_social,
          ",(\\s*)?"
        )))))
      },
      direction_of_travel = if (which == "migration") {
        dplyr::first(.data$direction_of_travel)
      },
      # Retain deployment-level attributes using first(), since these are
      # constant within a deployment and should not be aggregated.
      dplyr::across(dplyr::any_of(deploy_cols), dplyr::first),
      dplyr::across(
        c(dplyr::where(is.numeric), -dplyr::any_of(deploy_cols)),
        \(x) sum(x, na.rm = TRUE)
      ),
      dplyr::across(
        c(
          dplyr::where(is.character),
          -dplyr::any_of(c(
            "sample_station_label",
            "direction_of_travel",
            "episode",
            deploy_cols
          ))
        ),
        combine_strings
      ),
      dplyr::across(
        c(dplyr::where(is.logical), -dplyr::any_of(deploy_cols)),
        \(x) any(x, na.rm = TRUE)
      ),
      total_count = sum(.data$total_count_episode, na.rm = TRUE),
      antler_class_1 = any(grepl("Class 1", .data$antler_class)),
      antler_class_2 = any(grepl("Class 2", .data$antler_class)),
      antler_class_3 = any(grepl("Class 3", .data$antler_class)),
      antler_class_4 = any(grepl("Class 4", .data$antler_class)),
      .groups = "drop"
    ) |>
    dplyr::arrange(.data$first_date_time, .data$episode_num, .data$species)

  collapsed_df
}

# Deployment-level columns that should be retained with dplyr::first() in
# collapsed episode summaries rather than summed or concatenated.
deployment_retain_cols <- function() {
  c(
    # Deployment period
    "deployment_start",
    "deployment_end",
    "deployment_duration_days",
    "deployment_duration_valid",
    "deployment_status",
    "field_deployment_start",
    "field_deployment_end",
    "n_days_active",
    "n_tl_photos",
    "n_tl_photos_lens_obscured",
    # Camera metadata
    "camera_make",
    "camera_model",
    "camera_label",
    "camera_status",
    "camera_status_comments",
    # Camera settings
    "time_zone",
    "timelapse_time",
    "time_lapse_end",
    "time_lapse_interval",
    "trigger_sensitivity",
    "trigger_timing_s",
    "photos_per_trigger",
    "video_length_per_trigger_s",
    "quiet_period_s",
    "trigger_count",
    # Station location and habitat
    "general_location",
    "habitat_feature",
    "latitude_sample_station_dd",
    "longitude_sample_station_dd",
    "camera_bearing",
    "camera_height",
    "distance_to_feature",
    "visible_range",
    "station_status",
    "date_set",
    # Project and visit info
    "project_name",
    "visit_type_set",
    "surveyor_set",
    "battery_level_set",
    "snow_stake",
    "set_visit_comments",
    "visit_type_check",
    "surveyor_check",
    "battery_level_check",
    "sd_removed",
    "check_visit_comments",
    "access_notes",
    "general_comments"
  )
}

combine_strings <- function(x) {
  x <- paste(unique(stats::na.omit(x)), collapse = "; ")
  if (x == "") {
    return(NA_character_)
  }
  x
}

make_travel_direction <- function(
  df_collapsed,
  migration_map,
  call = rlang::caller_env()
) {
  if (
    !all(
      c("sample_station_label", "upstream") %in% names(migration_map)
    )
  ) {
    cli::cli_abort(
      "{.arg migration_map} must have columns: {.var sample_station_label},
      {.var upstream}",
      call = call
    )
  }

  map <- data.frame(
    sample_station_label = migration_map$sample_station_label,
    station_key = tolower(trimws(migration_map$sample_station_label)),
    upstream = tolower(gsub("\\s+", " ", trimws(migration_map$upstream)))
  )

  entry_sides <- c(
    "l to r" = "left",
    "r to l" = "right",
    "t to b" = "top",
    "b to t" = "bottom"
  )
  opposite <- c(left = "right", right = "left", top = "bottom", bottom = "top")

  bad_upstream <- setdiff(map$upstream, names(entry_sides))
  if (length(bad_upstream) > 0) {
    cli::cli_abort(
      c(
        "Invalid {.var upstream} value{?s} in {.arg migration_map}:
        {.val {bad_upstream}}.",
        "i" = "Valid values are {.val {c('L to R', 'R to L', 'T to B', 'B to T')}}."
      ),
      call = call
    )
  }

  map$up_side <- unname(entry_sides[map$upstream])
  map <- dplyr::distinct(
    map,
    .data$station_key,
    .data$up_side,
    .keep_all = TRUE
  )

  conflicts <- unique(map$sample_station_label[
    paste(map$station_key, opposite[map$up_side]) %in%
      paste(map$station_key, map$up_side)
  ])
  if (length(conflicts) > 0) {
    cli::cli_abort(
      "Station{?s} {.val {conflicts}} in {.arg migration_map} {?has/have}
      opposite directions both marked as upstream.",
      call = call
    )
  }

  lookup <- dplyr::bind_rows(
    data.frame(
      station_key = map$station_key,
      direction_key = paste("enters from", map$up_side),
      migration_direction = "upstream"
    ),
    data.frame(
      station_key = map$station_key,
      direction_key = paste("enters from", opposite[map$up_side]),
      migration_direction = "downstream"
    )
  )

  df_collapsed <- dplyr::mutate(
    df_collapsed,
    direction_of_travel = tolower(trimws(.data$direction_of_travel)),
    station_key = tolower(trimws(.data$sample_station_label)),
    direction_key = .data$direction_of_travel
  )

  unmapped <- unique(
    df_collapsed$sample_station_label[
      !df_collapsed$station_key %in% map$station_key
    ]
  )
  if (length(unmapped) > 0) {
    cli::cli_warn(
      c(
        "Sample station{?s} {.val {unmapped}} {?is/are} not in
        {.arg migration_map}.",
        "i" = "{.var migration_direction} will be {.val {NA}} for
        {cli::qty(unmapped)}{?its/their} episodes."
      ),
      call = call
    )
  }

  df_collapsed |>
    dplyr::left_join(lookup, by = c("station_key", "direction_key")) |>
    dplyr::select(-"station_key", -"direction_key")
}

make_wallow_behaviour_columns <- function(df_collapsed) {
  df_collapsed <- df_collapsed |>
    dplyr::mutate(
      wallow_behaviour_list = list_to_named_logical(
        .data$wallow_behaviour_list,
        prefix = "wallow_"
      ),
      social_behaviour_list = list_to_named_logical(
        .data$social_behaviour_list,
        prefix = "social_"
      )
    )

  df_collapsed |>
    dplyr::relocate(
      "wallow_behaviour_list",
      "social_behaviour_list",
      .after = "total_count"
    ) |>
    tidyr::unnest_wider(
      "wallow_behaviour_list",
      names_repair = janitor::make_clean_names,
      transform = \(x) ifelse(is.na(x), FALSE, x)
    ) |>
    tidyr::unnest_wider(
      "social_behaviour_list",
      names_repair = janitor::make_clean_names,
      transform = \(x) ifelse(is.na(x), FALSE, x)
    )
}

list_to_named_logical <- function(x, prefix) {
  lapply(
    x,
    \(y) {
      nm <- y
      y <- rep(TRUE, length(y))
      names(y) <- if (length(nm) == 0) character(0) else paste0(prefix, nm)
      y
    }
  )
}
