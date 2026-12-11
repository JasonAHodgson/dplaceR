#' Browse D-PLACE variables by atomic topic
#'
#' A D-PLACE variable's `category` (see [dplace_variables]) is often several
#' topics joined together, e.g. `"Economy, Property, Subsistence"` -- which
#' is why an exact match like `category = "Subsistence"` in [dp_variables()]
#' misses most variables that mention it (see [`contains()`][partial_matching]). `dp_topics()`
#' splits every variable's `category` into its individual topics and returns
#' one row per variable/topic pair, so you can browse, count, or filter on a
#' single clean topic instead of the raw compound string.
#'
#' @details
#' # Untouched, not normalized
#' Topics are split and trimmed but not otherwise cleaned up -- if
#' D-PLACE's own `category` text has near-duplicate topics, both spellings
#' appear here as distinct topics rather than being merged. As of the
#' bundled snapshot this includes `"Labor"`/`"Labour"`,
#' `"Settlement"`/`"Settlements"`, `"Dwelling"`/`"Dwellings"`,
#' `"Wealth Transactions"`/`"Wealth transactions"`, and `"War"`/`"Warfare"`.
#' Run `sort(table(dp_topics()$topic), decreasing = TRUE)` to see the full
#' list of topics and how many variables carry each. [`contains()`][partial_matching] is often
#' the easiest way to combine near-duplicates yourself, since it's
#' case-insensitive by default -- `topic = contains("Wealth")` matches both
#' `"Wealth Transactions"` and `"Wealth transactions"` in one call.
#'
#' @param var_id Optional character vector of variable ID(s) to filter to.
#'   Also accepts a data frame/tibble with a `var_id` column, from which the
#'   column is used automatically.
#' @param topic Optional character vector of one or more topics to filter to
#'   (exact match against the split, trimmed topic), or [`contains()`][partial_matching] for a
#'   partial match -- see Details.
#' @param type Optional character vector restricting to variable type(s):
#'   `"Categorical"`, `"Ordinal"`, and/or `"Continuous"`. Does not support
#'   [`contains()`][partial_matching]. Applied before splitting `category` into topics, so it
#'   restricts which *variables* (and hence which variable/topic pairs)
#'   contribute to the result -- a topic itself has no single type, since
#'   several variables of different types can share it.
#'
#' @param dataset Optional; restrict to variables contributed by these
#'   source dataset(s), e.g. `"ea"` (see [dp_variables()] for the accepted
#'   forms, and [dp_datasets()] for the datasets available). Like `type`,
#'   applied before splitting `category` into topics.
#' @section Filters that match nothing:
#' As in [dp_variables()], a filter value that matches nothing raises a
#' warning (class `"dplaceR_no_match"`) and the result has zero rows.
#'
#' @return A tibble with one row per variable/topic pair: `var_id`,
#'   `var_name`, `topic`. A variable with no recorded `category` (currently
#'   one, in the bundled snapshot) doesn't appear.
#'
#' @examples
#' dp_topics(topic = "Subsistence")
#' dp_topics(topic = contains("Wealth")) # merges "Wealth Transactions"/"Wealth transactions"
#' dp_topics(dataset = "ea") # topics covered by the Ethnographic Atlas
#' dp_topics(type = "Continuous") # topics carried by continuous variables only
#' sort(table(dp_topics()$topic), decreasing = TRUE) # topic counts, most first
#'
#' @export
dp_topics <- function(var_id = NULL, topic = NULL, type = NULL, dataset = NULL) {
  n_no_match <- .dp_no_match_count()
  dataset <- .gs_resolve_dataset(dataset)
  .gs_reject_helper(type, "type", "it only accepts a fixed vocabulary of variable types")
  var_id <- .gs_coerce_ids(var_id, "var_id", "var_id")
  .dp_warn_unmatched(var_id, dplace_variables$var_id, "var_id", helpers = FALSE)
  .dp_warn_vocab(type, c("Categorical", "Ordinal", "Continuous"), "type")

  vars <- dplace_variables[!is.na(dplace_variables$category), c("var_id", "name", "category", "type", "contribution_id")]
  if (!is.null(dataset)) {
    vars <- vars[vars$contribution_id %in% dataset, , drop = FALSE]
  }
  if (!is.null(type)) {
    vars <- vars[!is.na(vars$type) & vars$type %in% type, , drop = FALSE]
  }

  split_topics <- strsplit(vars$category, ",")
  n_topics <- lengths(split_topics)

  out <- data.frame(
    var_id = rep(vars$var_id, n_topics),
    var_name = rep(vars$name, n_topics),
    topic = trimws(unlist(split_topics)),
    stringsAsFactors = FALSE
  )

  if (!is.null(var_id)) {
    out <- out[out$var_id %in% var_id, , drop = FALSE]
  }
  topic <- .gs_resolve(topic, out$topic, "topic")
  if (!is.null(topic)) {
    out <- out[.gs_match_column(out$topic, topic, "topic"), , drop = FALSE]
  }

  .dp_warn_if_empty(out, n_no_match, "variable topics", c(
    var_id = !is.null(var_id), topic = !is.null(topic), type = !is.null(type),
    dataset = !is.null(dataset)
  ))
  tibble::as_tibble(out)
}
