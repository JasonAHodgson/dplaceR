#' Browse or filter D-PLACE cultural variables
#'
#' @param var_id Optional character vector of variable IDs to filter to.
#'   Also accepts a data frame/tibble with a `var_id` column (e.g. an
#'   earlier `dp_variables()` result passed straight through), from which
#'   the column is used automatically.
#' @param category Optional character vector of categories to filter to
#'   (matched exactly; see `unique(dplace_variables$category)` for valid
#'   values), or [`contains()`][partial_matching] for a partial match. Many `category`
#'   values are several topics joined with `", "` (e.g.
#'   `"Economy, Property, Subsistence"`), so an exact match like
#'   `category = "Subsistence"` misses those -- use
#'   `category = contains("Subsistence")` instead to match any category
#'   string that mentions the term.
#' @param type Optional character vector restricting to variable type(s):
#'   `"Categorical"`, `"Ordinal"`, and/or `"Continuous"`. Does not support
#'   [`contains()`][partial_matching].
#' @param search Optional keyword. If given, only variables whose `name` or
#'   `description` contains this string (case-insensitive) are returned.
#'
#' @param dataset Optional; restrict to variables contributed by these
#'   source dataset(s) -- a short dataset name such as `"ea"` or `"sccs"`
#'   (case-insensitive), a full contribution ID such as
#'   `"dplace-dataset-ea"`, or a selection helper such as
#'   [`contains()`][partial_matching] (matched against the short names).
#'   See [dp_datasets()] for the datasets available and what each one is.
#'   Because a society is only ever coded for its own dataset's variables
#'   (plus the environmental datasets'), this is usually the first filter
#'   to reach for. An unrecognised name is an error listing the valid ones.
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
#' @return A tibble of variables (see [dplace_variables] for column
#'   definitions).
#'
#' @examples
#' dp_variables(category = "Subsistence")
#' dp_variables(category = contains("Subsistence"))
#' dp_variables(search = "descent")
#' dp_variables(dataset = "ea")
#' dp_variables(dataset = c("ea", "ecoclimate"), type = "Continuous")
#'
#' @export
dp_variables <- function(var_id = NULL, category = NULL, type = NULL,
                          search = NULL, dataset = NULL) {
  n_no_match <- .dp_no_match_count()
  dataset <- .gs_resolve_dataset(dataset)
  .gs_reject_helper(type, "type", "it only accepts a fixed vocabulary of variable types")
  category <- .gs_resolve(category, dplace_variables$category, "category")
  var_id <- .gs_coerce_ids(var_id, "var_id", "var_id")
  if (!is.null(var_id) && !is.character(var_id)) {
    stop(
      "`var_id` must be a character vector of variable IDs, or a data ",
      "frame/tibble with a `var_id` column, not a ", class(var_id)[1], ".",
      call. = FALSE
    )
  }
  .dp_warn_unmatched(var_id, dplace_variables$var_id, "var_id", helpers = FALSE)
  .dp_warn_vocab(type, c("Categorical", "Ordinal", "Continuous"), "type")

  out <- dplace_variables

  if (!is.null(var_id)) {
    out <- out[out$var_id %in% var_id, , drop = FALSE]
  }
  if (!is.null(category)) {
    out <- out[.gs_match_column(out$category, category, "category"), , drop = FALSE]
  }
  if (!is.null(type)) {
    out <- out[!is.na(out$type) & out$type %in% type, , drop = FALSE]
  }
  if (!is.null(dataset)) {
    out <- out[out$contribution_id %in% dataset, , drop = FALSE]
  }
  if (!is.null(search)) {
    hit <- grepl(search, out$name, ignore.case = TRUE) |
      (!is.na(out$description) & grepl(search, out$description, ignore.case = TRUE))
    out <- out[hit, , drop = FALSE]
  }

  .dp_warn_if_empty(out, n_no_match, "variables", c(
    var_id = !is.null(var_id), category = !is.null(category), type = !is.null(type),
    search = !is.null(search), dataset = !is.null(dataset)
  ))
  tibble::as_tibble(out)
}
