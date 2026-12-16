# read_deployments_csv() errors when as_sf = TRUE without cam_station

    Code
      read_deployments_csv(deployment_table_path, as_sf = TRUE)
    Condition
      Error in `read_deployments_csv()`:
      ! Spatial coordinates are required when `as_sf = TRUE`.
      i Provide `cam_station` (from `read_sample_station_csv()`) to attach station location data.

# read_sample_station_csv is like read_sample_station

    Code
      common_names
    Output
       [1] "wlrs_project_name"           "study_area_name"            
       [3] "sample_station_label"        "station_status"             
       [5] "set_date"                    "elevation_m"                
       [7] "slope_percent"               "aspect_degrees"             
       [9] "crown_closure_percent"       "camera_bearing_degrees"     
      [11] "camera_height_cm"            "distance_to_feature_m"      
      [13] "visible_range_m"             "habitat_feature"            
      [15] "lock"                        "code"                       
      [17] "access_notes"                "site_description_comments"  
      [19] "longitude_sample_station_dd" "latitude_sample_station_dd" 
      [21] "geometry"                   

# read_deployments_csv is like read_deployments

    Code
      common_names
    Output
       [1] "wlrs_project_name"           "sample_station_label"       
       [3] "deployment_label"            "longitude_sample_station_dd"
       [5] "latitude_sample_station_dd"  "deployment_start"           
       [7] "camera_label"                "camera_make"                
       [9] "camera_model"                "time_zone"                  
      [11] "timelapse_time"              "video_length_per_trigger_s" 
      [13] "photos_per_trigger"          "trigger_timing_s"           
      [15] "trigger_sensitivity"         "quiet_period_s"             
      [17] "camera_visit_comments"       "deployment_end"             
      [19] "deployment_duration_days"    "deployment_duration_valid"  
      [21] "camera_status_on_arrival"    "geometry"                   

