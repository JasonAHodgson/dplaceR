#' Search and assemble a table of societies' cultural measurements
#'
#' The variable-selection counterpart to [get_society_meta()] (which adds
#' society metadata to a table you already have): this builds a table of
#' D-PLACE's coded cultural data for a chosen set of societies and a chosen
#' set of variables -- named explicitly with `var_id`, or found by
#' searching with `category`, `type`, and/or `search` (all passed straight
#' to [dp_variables()] and combined with AND, like there). At least one of
#' `var_id`, `category`, `type`, `search`, or `dataset` must be supplied, so you don't
#' accidentally build a table across all several thousand bundled
#' variables -- use [dp_variables()] or [dp_search_variables()] to see
#' what's available first.
#'
#' @details
#' # Output shape (`format`)
#' \describe{
#'   \item{`"long"` (default)}{One row per society/variable *observation*
#'     -- the same shape as [dp_variable_data()], with variable metadata
#'     (`var_name`, `var_category`, `var_type`) added so search results are
#'     self-describing. Every recorded observation is kept, including more
#'     than one per society/variable where D-PLACE has them (see
#'     [dp_values()]). `code_label` is the human-readable label of a
#'     categorical/ordinal state and `code_ord` its position among the
#'     variable's codes -- for an ordinal variable, the rank of the state
#'     on its scale, so sort or compare by `code_ord`, not `code_label`.}
#'   \item{`"wide"`}{One row per society, one column per variable (named by
#'     `var_id`) -- ready to use directly as a data frame for analysis.
#'     Where a society has more than one recorded observation for a
#'     variable, the most recent one (by `year`, or the first recorded if
#'     tied/unknown) is kept, with a warning -- see [dp_values()] yourself
#'     for full control over this. A genuine observation always takes
#'     precedence over one recorded with the missing-data code, whatever
#'     their years. Column types follow the variable's type:
#'     \itemize{
#'       \item `"Continuous"`: numeric.
#'       \item `"Ordinal"`: an ordered factor of the human-readable code
#'         labels, whose levels are all of the states in D-PLACE's
#'         codebook for the variable, from lowest to highest (see
#'         [dp_codes()]) -- including states no selected society happens to
#'         have, so the scale is the same whichever societies you select. See "Working with ordinal
#'         columns" below. (A handful of variables D-PLACE types as
#'         ordinal have no coded states, only numbers -- e.g. `SCCS1756` --
#'         and are returned as numeric.)
#'       \item `"Categorical"`: character, holding the human-readable code
#'         label.
#'     }}
#' }
#'
#' # Missing data
#' An observation recorded with D-PLACE's dedicated missing-data code is
#' `NA` by default, in both formats, exactly like a society with no
#' observation at all -- see [missing_data]. So in the wide format `NA`
#' always means "no usable data", and a complete-case analysis is just
#' `stats::na.omit()`.
#'
#' # Working with ordinal columns
#' An ordered factor sorts, compares (`<`, `max()`), tabulates and plots in
#' scale order, where plain text would sort alphabetically (`"16-25%"`
#' before `"6-15%"`). Three things to know when modelling with one:
#' * `as.integer(x)` gives the rank of each state, `1` for the lowest. Use
#'   this for a rank correlation or to treat the scale as roughly numeric.
#'   It is the rank, not D-PLACE's own `ord` value (which starts at `0` for
#'   some variables) -- for that, use the long format's `code_ord`.
#' * As a predictor in `lm()`/`glm()`, R fits an ordered factor with
#'   polynomial contrasts (coefficients named `.L`, `.Q`, `.C`, ...), which
#'   surprises people expecting one coefficient per level. Use
#'   `factor(x, ordered = FALSE)` for ordinary dummy coding, or
#'   `as.integer(x)` for a single linear trend.
#' * As a response, an ordered factor is what ordinal regression expects
#'   (e.g. `MASS::polr()`).
#' Pass `ordinal = "character"` to get plain text labels instead.
#'
#' @param soc_id Optional character vector of society ID(s) to include (see
#'   [dp_societies()]). Also accepts a data frame/tibble with a `soc_id`
#'   column, from which the column is used automatically. Defaults to every
#'   society with coded cultural data (`type = "society"`).
#' @param var_id,category,type,search,dataset Optional variable-selection criteria,
#'   passed straight to [dp_variables()] and combined with AND -- see its
#'   documentation for what each means (including [`contains()`][partial_matching] support for
#'   `category`, and a data frame/tibble with a `var_id` column for
#'   `var_id`). `dataset` restricts to
#'   variables from the given source dataset(s), e.g. `"ea"` -- see
#'   [dp_datasets()]; since a society is only coded for its own dataset's
#'   variables, combining it with `category` avoids selecting hundreds of
#'   variables that are empty for your societies. At least one must be supplied.
#' @param format One of `"long"` (default) or `"wide"` -- see Details.
#' @param society_info Logical; if `TRUE` (the default), join in society
#'   `name` (as `society_name`), `latitude`, `longitude`, `glottocode`, and
#'   `region`.
#'
#' @param missing_as_na Logical; if `TRUE` (the default), an observation
#'   recorded with D-PLACE's dedicated missing-data code is returned as
#'   `NA` -- see Details and [missing_data]. If `FALSE`, its label (usually
#'   `"Missing data"`) is returned as if it were a state, as D-PLACE
#'   recorded it; for an ordinal column it then becomes the highest level.
#' @param ordinal For `format = "wide"`: how to return ordinal variables'
#'   columns -- `"ordered"` (the default), an ordered factor, or
#'   `"character"`, plain text labels. See Details.
#'
#' @return A tibble -- see Details for the two possible shapes.
#'
#' @examples
#' \dontrun{
#' get_society_data(soc_id = c("B72", "B73"), var_id = c("B001", "B004"))
#' get_society_data(category = contains("Subsistence"), format = "wide")
#' get_society_data(search = "descent", type = "Categorical")
#' get_society_data(dp_societies(dataset = "ea"), dataset = "ea", category = contains("Marriage"))
#' }
#'
#' @export
get_society_data <- function(soc_id = NULL, var_id = NULL, category = NULL,
                              type = NULL, search = NULL, dataset = NULL,
                              format = c("long", "wide"),
                              society_info = TRUE, missing_as_na = TRUE,
                              ordinal = c("ordered", "character")) {
  # Must come first: resolves a selection helper (e.g. contains()) before
  # anything else touches `category` -- see .gs_resolve().
  category <- .gs_resolve(category, dplace_variables$category, "category")
  dataset <- .gs_resolve_dataset(dataset)
  .gs_reject_helper(type, "type", "it only accepts a fixed vocabulary of variable types")
  format <- match.arg(format)
  ordinal <- match.arg(ordinal)
  .dp_check_missing_as_na(missing_as_na)
  soc_id <- .gs_coerce_ids(soc_id, "soc_id", "soc_id")
  var_id <- .gs_coerce_ids(var_id, "var_id", "var_id")

  if (is.null(var_id) && is.null(category) && is.null(type) && is.null(search) &&
        is.null(dataset)) {
    stop(
      "Supply at least one of `var_id`, `category`, `type`, `search`, or `dataset` to ",
      "select which variables to include -- see dp_variables() or ",
      "dp_search_variables() to browse what's available first.", call. = FALSE
    )
  }

  vars <- .dp_quiet(dp_variables(
    var_id = var_id, category = category, type = type, search = search,
    dataset = dataset
  ))
  if (is.character(var_id)) {
    missing_var <- setdiff(var_id, vars$var_id)
    if (length(missing_var) > 0) {
      warning(
        "var_id value(s) not present in the matched variable set: ",
        paste(missing_var, collapse = ", "), call. = FALSE
      )
    }
  }
  if (nrow(vars) < 1) {
    stop("No variables matched the given criteria.", call. = FALSE)
  }

  soc <- .dp_quiet(dp_societies(soc_id = soc_id))
  if (is.character(soc_id)) {
    missing_soc <- setdiff(soc_id, soc$soc_id)
    if (length(missing_soc) > 0) {
      warning(
        "soc_id value(s) not found: ", paste(missing_soc, collapse = ", "),
        call. = FALSE
      )
    }
  }
  if (nrow(soc) < 1) {
    stop("No societies matched `soc_id`.", call. = FALSE)
  }

  vals <- dp_values(var_id = vars$var_id, soc_id = soc$soc_id, missing_as_na = FALSE)
  vals <- .dp_join_code_info(vals)

  var_meta <- vars[, c("var_id", "name", "category", "type")]
  names(var_meta) <- c("var_id", "var_name", "var_category", "var_type")
  vals <- merge(vals, var_meta, by = "var_id", all.x = TRUE, sort = FALSE)

  if (format == "long") {
    if (missing_as_na) {
      vals <- .dp_missing_as_na(vals)
    }
    out <- vals[, c(
      "soc_id", "var_id", "var_name", "var_category", "var_type",
      "value", "code_id", "code_label", "code_ord", "year", "source"
    )]
    if (isTRUE(society_info)) {
      soc_info <- soc[, c("soc_id", "name", "latitude", "longitude", "glottocode", "region")]
      names(soc_info)[names(soc_info) == "name"] <- "society_name"
      out <- merge(out, soc_info, by = "soc_id", all.x = TRUE, sort = FALSE)
    }
    return(tibble::as_tibble(out))
  }

  # format == "wide" -- a society may have more than one recorded
  # observation for a variable; collapse to one before pivoting. Missing-data
  # observations are dropped first (leaving the cell NA), so that one with a
  # more recent year can never displace a genuine observation.
  if (missing_as_na) {
    vals <- .dp_drop_missing(vals)
  }
  vals <- .cult_dist_collapse_duplicates(vals)

  var_ids <- vars$var_id
  soc_ids <- soc$soc_id
  is_continuous <- stats::setNames(!is.na(vars$type) & vars$type == "Continuous", vars$var_id)
  is_ordinal <- stats::setNames(!is.na(vars$type) & vars$type == "Ordinal", vars$var_id)
  # A few variables D-PLACE types as ordinal have no genuine codes at all,
  # only uncoded numeric values (e.g. SCCS1756); their data is in `value`,
  # like a continuous variable's, so that is what their column holds.
  has_codes <- stats::setNames(
    vapply(vars$var_id, function(v) length(.dp_code_levels(v)) > 0, logical(1)),
    vars$var_id
  )
  is_numeric <- is_continuous | (is_ordinal & !has_codes)

  wide <- matrix(
    NA_character_, nrow = length(soc_ids), ncol = length(var_ids),
    dimnames = list(soc_ids, var_ids)
  )
  if (nrow(vals) > 0) {
    idx <- cbind(match(vals$soc_id, soc_ids), match(vals$var_id, var_ids))
    wide[idx] <- ifelse(is_numeric[vals$var_id], vals$value, vals$code_label)
  }

  out <- tibble::tibble(soc_id = soc_ids)
  if (isTRUE(society_info)) {
    idx <- match(soc_ids, soc$soc_id)
    out$society_name <- soc$name[idx]
    out$latitude <- soc$latitude[idx]
    out$longitude <- soc$longitude[idx]
    out$glottocode <- soc$glottocode[idx]
    out$region <- soc$region[idx]
  }
  for (v in var_ids) {
    col <- unname(wide[, v])
    if (isTRUE(is_numeric[[v]])) {
      col <- suppressWarnings(as.numeric(col))
    } else if (isTRUE(is_ordinal[[v]]) && ordinal == "ordered") {
      col <- factor(
        col, levels = .dp_code_levels(v, include_missing = !missing_as_na),
        ordered = TRUE
      )
    }
    out[[v]] <- col
  }

  out
}
