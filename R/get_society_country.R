#' Look up a society's country from its coordinates
#'
#' Reverse-geocodes each society's recorded coordinates to a country name,
#' using the 'maps' package's bundled low-resolution world map
#' (`maps::map.where()`). D-PLACE itself doesn't record country -- only
#' world region ([dp_societies()]'s `region` column, which spans multiple
#' countries), coordinates, and language codes -- so this fills that gap.
#'
#' @details
#' Because the underlying map is low-resolution, a society very close to a
#' border, coastline, or a small/disputed territory can resolve to the
#' wrong country, to a compound name like `"UK:Great Britain"` (the part
#' before the colon is used as `country`; a few small overseas territories
#' or exclaves are named this way in the 'maps' world database), or to
#' nothing at all (`NA`, with a warning) if the point falls just outside
#' every mapped polygon (common just offshore). Treat the result as a
#' convenient approximation, not authoritative for borderline cases.
#'
#' @param soc_id Character vector of one or more D-PLACE society IDs (see
#'   [dp_societies()]). Also accepts a data frame/tibble with a `soc_id`
#'   column, from which the column is used automatically. Unknown IDs, and
#'   societies with missing coordinates, are dropped with a warning.
#'
#' @return A tibble with one row per society: `soc_id` and `country`
#'   (character; `NA` where the coordinates didn't resolve to any mapped
#'   country).
#'
#' @examples
#' \dontrun{
#' get_society_country(c("B72", "CCMCamha1245"))
#' }
#'
#' @export
get_society_country <- function(soc_id) {
  soc_id <- .gs_coerce_ids(soc_id, "soc_id", "soc_id")
  if (length(soc_id) < 1) {
    stop("`soc_id` must contain at least one society ID.", call. = FALSE)
  }

  if (!requireNamespace("maps", quietly = TRUE)) {
    stop(
      "get_society_country() requires the 'maps' package. Install it with ",
      "install.packages(\"maps\").", call. = FALSE
    )
  }

  soc <- .dp_quiet(dp_societies(soc_id = soc_id, type = NULL))
  missing_ids <- setdiff(soc_id, soc$soc_id)
  if (length(missing_ids) > 0) {
    warning(
      "Society ID(s) not found, dropped: ", paste(missing_ids, collapse = ", "),
      call. = FALSE
    )
  }
  no_coords <- is.na(soc$latitude) | is.na(soc$longitude)
  if (any(no_coords)) {
    warning(
      "Dropping society(ies) with missing coordinates: ",
      paste(soc$soc_id[no_coords], collapse = ", "), call. = FALSE
    )
    soc <- soc[!no_coords, , drop = FALSE]
  }
  if (nrow(soc) < 1) {
    stop("No societies with valid coordinates were found.", call. = FALSE)
  }

  country <- .gsc_country(soc$longitude, soc$latitude)

  unresolved <- is.na(country)
  if (any(unresolved)) {
    warning(
      sum(unresolved), " society(ies) did not resolve to a country (may be ",
      "at sea, or too close to a coastline for this map's resolution): ",
      paste(soc$soc_id[unresolved], collapse = ", "), call. = FALSE
    )
  }

  tibble::tibble(soc_id = soc$soc_id, country = country)
}

# --- internal helpers (not exported) -----------------------------------------

# Country containing each point, or NA where the point falls in no country
# polygon of the 'maps' world database (at sea, or too close to a coastline
# for the map's resolution). Silent; assumes 'maps' is installed.
.gsc_country <- function(longitude, latitude) {
  raw <- maps::map.where(database = "world", x = longitude, y = latitude)
  sub(":.*$", "", raw)
}

# Every country name in the 'maps' world database (the vocabulary
# .gsc_country() can return). Assumes 'maps' is installed.
.gsc_world_countries <- function() {
  sort(unique(sub(":.*$", "", maps::map("world", plot = FALSE, namesonly = TRUE))))
}

# For each point 1, is it within `max_km` (great-circle) of ANY point 2?
.gsc_near_any <- function(lon1, lat1, lon2, lat2, max_km) {
  if (length(lon1) == 0 || length(lon2) == 0) {
    return(rep(FALSE, length(lon1)))
  }
  rad <- pi / 180
  vapply(seq_along(lon1), function(i) {
    dlat <- (lat2 - lat1[i]) * rad
    dlon <- (lon2 - lon1[i]) * rad
    a <- sin(dlat / 2)^2 + cos(lat1[i] * rad) * cos(lat2 * rad) * sin(dlon / 2)^2
    a <- pmin(pmax(a, 0), 1)
    any(6371 * 2 * atan2(sqrt(a), sqrt(1 - a)) <= max_km)
  }, logical(1))
}
