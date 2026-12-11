#' Search for societies matching metadata criteria
#'
#' A more powerful search than [dp_societies()]: filters on every column of
#' [dplace_societies], plus `country`, which D-PLACE itself doesn't record
#' (see [get_society_country()]). All supplied criteria must match (they
#' combine with AND); omit (leave `NULL`) any you don't want to filter on.
#'
#' @details
#' # Matching rules
#' \describe{
#'   \item{`soc_id`, `glottocode`, `iso_code`, `region`, `type`,
#'     `contribution_id`, `language_level_glottocodes`, `xd_id`,
#'     `lang_family`, `lang_family_id`}{Exact match against one or more
#'     values (a society matches if its value is in the vector you supply)
#'     -- or, for every one of these EXCEPT `type`, wrap the value(s) in
#'     [`contains()`][partial_matching] for a partial match instead (see below).}
#'   \item{`name`}{Case-insensitive partial match (e.g. `name = "kung"`
#'     matches "!Kung"). Not vectorized -- a single search string.}
#'   \item{`latitude`, `longitude`, `main_focal_year`}{A single value for
#'     an exact match, or `c(min, max)` for an inclusive range -- exact
#'     matches are rarely useful for `latitude`/`longitude`, so a range is
#'     almost always what you want there.}
#'   \item{`country`}{One or more country names, matched case-insensitively
#'     against [get_society_country()]'s reverse-geocoded result (which
#'     uses the 'maps' package's own country names, e.g. `"UK"` and `"USA"`
#'     rather than the full official names, and can return `NA` for a
#'     society whose coordinates don't resolve to any mapped country --
#'     see that function's documentation). Applied last, to the societies
#'     that already matched every other criterion. A society with no
#'     resolvable country can never match; if any such society lies within
#'     200 km of the matched ones, a warning names it, so you can check
#'     whether it belongs and add it with `soc_id`. (Societies elsewhere
#'     in the world that don't resolve are not mentioned.) A name that
#'     isn't a country in the map database at all raises a warning too.}
#' }
#'
#' # Partial matching (`contains()` and the other selection helpers)
#' D-PLACE's own categorical columns are often more fine-grained than you'd
#' expect -- there's no region literally called `"Africa"`, for instance,
#' only sub-regions like `"Southern Africa"` and `"West Tropical Africa"`
#' (see `unique(dplace_societies$region)`). Wrapping a value in [`contains()`][partial_matching]
#' (or [starts_with()], [ends_with()], or [matches()] for a regular
#' expression -- see [partial_matching])
#' switches that argument from an exact match to a partial match, so
#' `get_society(region = contains("Africa"))` matches every region whose
#' name contains "Africa", rather than matching nothing the way
#' `region = "Africa"` would. This works for `soc_id`, `glottocode`,
#' `iso_code`, `region`, `contribution_id`, `language_level_glottocodes`,
#' `xd_id`, `lang_family`, and `lang_family_id`; it isn't supported for
#' `type` (a fixed two-value vocabulary), `name` (already a partial match by
#' default), `country` (already case-insensitive), or the numeric
#' arguments.
#'
#' @param soc_id,glottocode,iso_code,region,contribution_id,language_level_glottocodes,xd_id
#'   Optional character vector(s) for an exact match, or [`contains()`][partial_matching] for a
#'   partial match -- see Matching rules. `soc_id` also accepts a data
#'   frame/tibble with a `soc_id` column (e.g. an earlier `dp_societies()`/
#'   `get_society()` result passed straight through), from which the column
#'   is used automatically. `xd_id` is D-PLACE's cross-dataset identifier,
#'   shared by societies from different datasets that code the same
#'   real-world group -- see [get_related_societies()] for finding one in
#'   the first place. Most societies have no `xd_id` (`NA`) and so never
#'   match.
#' @param lang_family,lang_family_id Optional character vector(s) for an
#'   exact match, or [`contains()`][partial_matching] for a partial match -- see Matching
#'   rules. `lang_family` is the society's top-level Glottolog language
#'   family name (e.g. `"Indo-European"`); `lang_family_id` its Glottocode
#'   (e.g. `"indo1319"`), more stable across any future family renaming. An
#'   isolate (e.g. `"Zuni"`) is its own top-level family. Named
#'   `lang_family*` (not plain `family`) to avoid clashing with D-PLACE's
#'   own "family" cultural/kinship variables, which mean something
#'   unrelated. See [dp_lang_family_list()] for the full list of available
#'   families.
#' @param type Character; which row type(s) to include. Defaults to
#'   `"society"` (societies with coded cultural data, excluding the
#'   language-only "languoid" rows referenced only by a phylogeny); use
#'   `NULL` to include both. Does not support [`contains()`][partial_matching].
#' @param name Optional case-insensitive partial match on society name --
#'   see Matching rules. Does not support [`contains()`][partial_matching] (it's already a
#'   partial match).
#' @param latitude,longitude,main_focal_year Optional single value (exact)
#'   or `c(min, max)` (inclusive range) -- see Matching rules.
#' @param country Optional character vector of country name(s) -- see
#'   Matching rules. Requires the 'maps' package. Does not support
#'   [`contains()`][partial_matching].
#'
#' @param dataset Optional; restrict to societies belonging to these source
#'   dataset(s) -- a short dataset name such as `"ea"` or `"sccs"`
#'   (case-insensitive), a full contribution ID such as
#'   `"dplace-dataset-ea"`, or a selection helper such as
#'   [`contains()`][partial_matching] (matched against the short names).
#'   See [dp_datasets()] for the datasets available. An unrecognised name
#'   is an error listing the valid ones.
#'   This is the convenient form of `contribution_id` (which takes only
#'   full contribution IDs, and matches nothing silently if misspelt); if
#'   both are given, a society must satisfy both.
#' @section Filters that match nothing:
#' A filter value that matches nothing is almost always a mistake, so it
#' raises a warning saying which argument and value, with a suggestion
#' where there is an obvious one (a different letter case, a partial match
#' with [`contains()`][partial_matching], or a near miss) -- and the result
#' has zero rows. The same happens when each filter matches something but no
#' row satisfies them all. The warnings have class `"dplaceR_no_match"`, so
#' where an empty result is expected they can be silenced on their own:
#' `withCallingHandlers(..., dplaceR_no_match = function(w)
#' invokeRestart("muffleWarning"))`, or with `suppressWarnings()`.
#'
#' @return A tibble of matching societies (see [dplace_societies] for
#'   column definitions), plus a `country` column if `country` was
#'   supplied.
#'
#' @examples
#' \dontrun{
#' get_society(region = "Southern Africa")
#' get_society(region = contains("Africa"))
#' get_society(name = "kung")
#' get_society(latitude = c(3, 15), longitude = c(33, 48)) # rough Ethiopia box
#' get_society(country = "Ethiopia")
#' get_society(xd_id = "xd1") # !Kung, coded independently by 3 datasets
#' get_society(lang_family = "Indo-European")
#' get_society(dataset = "ea", region = contains("Africa"))
#' }
#'
#' @export
get_society <- function(soc_id = NULL, name = NULL, glottocode = NULL,
                         iso_code = NULL, region = NULL, type = "society",
                         country = NULL, latitude = NULL, longitude = NULL,
                         main_focal_year = NULL, language_level_glottocodes = NULL,
                         contribution_id = NULL, xd_id = NULL, lang_family = NULL,
                         lang_family_id = NULL, dataset = NULL) {
  n_no_match <- .dp_no_match_count()
  dataset <- .gs_resolve_dataset(dataset)
  .gs_reject_helper(type, "type", "it only accepts \"society\"/\"languoid\"")
  .gs_reject_helper(name, "name", "it's already a partial, case-insensitive match by default")
  .gs_reject_helper(country, "country", "it's already matched case-insensitively; pass plain country name(s) instead")
  soc_id <- .gs_resolve_ids(soc_id, dplace_societies$soc_id, "soc_id", "soc_id")
  glottocode <- .gs_resolve(glottocode, dplace_societies$glottocode, "glottocode")
  iso_code <- .gs_resolve(iso_code, dplace_societies$iso_code, "iso_code")
  region <- .gs_resolve(region, dplace_societies$region, "region")
  contribution_id <- .gs_resolve(contribution_id, dplace_societies$contribution_id, "contribution_id")
  language_level_glottocodes <- .gs_resolve(
    language_level_glottocodes, dplace_societies$language_level_glottocodes,
    "language_level_glottocodes"
  )
  xd_id <- .gs_resolve(xd_id, dplace_societies$xd_id, "xd_id")
  lang_family <- .gs_resolve(lang_family, dplace_societies$lang_family, "lang_family")
  lang_family_id <- .gs_resolve(lang_family_id, dplace_societies$lang_family_id, "lang_family_id")
  .dp_warn_vocab(type, c("society", "languoid"), "type")

  out <- dplace_societies

  if (!is.null(type)) {
    out <- out[out$type %in% type, , drop = FALSE]
  }
  if (!is.null(soc_id)) {
    out <- out[.gs_match_column(out$soc_id, soc_id, "soc_id"), , drop = FALSE]
  }
  if (!is.null(glottocode)) {
    out <- out[.gs_match_column(out$glottocode, glottocode, "glottocode"), , drop = FALSE]
  }
  if (!is.null(iso_code)) {
    out <- out[.gs_match_column(out$iso_code, iso_code, "iso_code"), , drop = FALSE]
  }
  if (!is.null(region)) {
    out <- out[.gs_match_column(out$region, region, "region"), , drop = FALSE]
  }
  if (!is.null(dataset)) {
    out <- out[!is.na(out$contribution_id) & out$contribution_id %in% dataset, , drop = FALSE]
  }
  if (!is.null(contribution_id)) {
    out <- out[.gs_match_column(out$contribution_id, contribution_id, "contribution_id"), , drop = FALSE]
  }
  if (!is.null(language_level_glottocodes)) {
    out <- out[
      .gs_match_column(out$language_level_glottocodes, language_level_glottocodes, "language_level_glottocodes"),
      , drop = FALSE
    ]
  }
  if (!is.null(xd_id)) {
    out <- out[.gs_match_column(out$xd_id, xd_id, "xd_id"), , drop = FALSE]
  }
  if (!is.null(lang_family)) {
    out <- out[.gs_match_column(out$lang_family, lang_family, "lang_family"), , drop = FALSE]
  }
  if (!is.null(lang_family_id)) {
    out <- out[.gs_match_column(out$lang_family_id, lang_family_id, "lang_family_id"), , drop = FALSE]
  }
  if (!is.null(name)) {
    hit <- !is.na(out$name) & grepl(name, out$name, ignore.case = TRUE)
    if (nrow(out) > 0 && !any(hit) &&
          !any(grepl(name, dplace_societies$name, ignore.case = TRUE), na.rm = TRUE)) {
      .dp_warn_no_match("`name`: no society's name matches \"", name, "\" (a case-insensitive regular expression).")
    }
    out <- out[hit, , drop = FALSE]
  }
  if (!is.null(latitude)) {
    out <- out[.gs_numeric_match(out$latitude, latitude, "latitude"), , drop = FALSE]
  }
  if (!is.null(longitude)) {
    out <- out[.gs_numeric_match(out$longitude, longitude, "longitude"), , drop = FALSE]
  }
  if (!is.null(main_focal_year)) {
    out <- out[.gs_numeric_match(out$main_focal_year, main_focal_year, "main_focal_year"), , drop = FALSE]
  }

  if (!is.null(country)) {
    if (!requireNamespace("maps", quietly = TRUE)) {
      stop(
        "Filtering by `country` requires the 'maps' package. Install it ",
        "with install.packages(\"maps\").", call. = FALSE
      )
    }
    if (nrow(out) == 0) {
      out$country <- character(0)
    } else {
      out$country <- .gsc_country(out$longitude, out$latitude)
      keep <- !is.na(out$country) & tolower(out$country) %in% tolower(country)
      # A name that isn't a country in the map database at all is a
      # mistake whatever else matched; a real country with no societies is
      # left to the "no societies match" warning at the end.
      world <- .gsc_world_countries()
      .dp_warn_unmatched(
        country[!tolower(country) %in% tolower(world)], world, "country",
        helpers = FALSE
      )
      # Some societies' coordinates fall in no country polygon (at sea, or
      # too close to a coastline for the map's resolution), so can never
      # match. Rather than list every such society in the database, as
      # get_society_country() would, report only those close enough to the
      # matched ones that they might belong to the country asked for.
      unresolved <- is.na(out$country) & !is.na(out$latitude) & !is.na(out$longitude)
      nearby <- rep(FALSE, nrow(out))
      nearby[unresolved] <- .gsc_near_any(
        out$longitude[unresolved], out$latitude[unresolved],
        out$longitude[keep], out$latitude[keep], max_km = 200
      )
      if (any(nearby)) {
        warning(
          "`country`: ", sum(nearby), " society(ies) within 200 km of the matched ",
          "ones could not be assigned to any country (coordinates at sea, or too ",
          "close to a coastline for the map's resolution) and are not included: ",
          paste(out$soc_id[nearby], collapse = ", "),
          ". Add any that belong with `soc_id`.",
          call. = FALSE
        )
      }
      out <- out[keep, , drop = FALSE]
    }
  }

  .dp_warn_if_empty(out, n_no_match, "societies", c(
    soc_id = !is.null(soc_id), name = !is.null(name), glottocode = !is.null(glottocode),
    iso_code = !is.null(iso_code), region = !is.null(region), type = !is.null(type) && !identical(type, "society"),
    country = !is.null(country), latitude = !is.null(latitude),
    longitude = !is.null(longitude), main_focal_year = !is.null(main_focal_year),
    language_level_glottocodes = !is.null(language_level_glottocodes),
    contribution_id = !is.null(contribution_id), xd_id = !is.null(xd_id),
    lang_family = !is.null(lang_family), lang_family_id = !is.null(lang_family_id),
    dataset = !is.null(dataset)
  ))
  tibble::as_tibble(out)
}

# --- internal helper (not exported) -----------------------------------------

# `spec` of length 1: exact match. Length 2: inclusive c(min, max) range.
# Always NA-safe (an NA in `x` never matches).
.gs_numeric_match <- function(x, spec, arg_name) {
  if (!is.numeric(spec) || !length(spec) %in% c(1, 2)) {
    stop(
      "`", arg_name, "` must be a single numeric value or a numeric ",
      "c(min, max) range.", call. = FALSE
    )
  }
  if (length(spec) == 1) {
    !is.na(x) & x == spec
  } else {
    !is.na(x) & x >= min(spec) & x <= max(spec)
  }
}
