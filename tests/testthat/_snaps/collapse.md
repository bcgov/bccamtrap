# make_travel_direction() checks migration_map

    Code
      make_travel_direction(travel_episodes, map)
    Condition
      Error:
      ! Invalid `upstream` value in `migration_map`: "up".
      i Valid values are "L to R", "R to L", "T to B", and "B to T".

---

    Code
      make_travel_direction(travel_episodes, map)
    Condition
      Error:
      ! Station "SwampLake-B" in `migration_map` has opposite directions both marked as upstream.

---

    Code
      out <- make_travel_direction(travel_episodes, map)
    Condition
      Warning:
      Sample station "SwampLake-B" is not in `migration_map`.
      i `migration_direction` will be NA for its episodes.

# collapse functions error when a deployment label has two stations

    Code
      collapse_migration_episodes(imgs, migration_map)
    Condition
      Error in `collapse_migration_episodes()`:
      ! Deployment label "Kay-A_20240506" is used for more than one station, study area or project.
      i Each deployment label in `df` must belong to a single station.

