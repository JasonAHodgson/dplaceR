#' Look up coded values
#'
#' Filter the long-format D-PLACE data table ([dplace_values]) by variable
#' and/or society. For an analysis-ready table that also joins in society
#' information and (for categorical/ordinal variables) code labels, use
#' [dp_variable_data()] instead.
#'
#' @param var_id Optional character vector of variable ID(s) to filter to.
#'   Also accepts a data frame/tibble with a `var_id` column, from which the
#'   column is used automatically.
#' @param soc_id Optional character vector of society ID(s) to filter to.
#'   Also accepts a data frame/tibble with a `soc_id` column, from which the
#'   column is used automatically.
#'
#' @param missing_as_na Logical; if `TRUE` (the default), an observation
#'   recorded with D-PLACE's dedicated missing-data code is returned as
#'   missing: its `value` and `code_id` become `NA` (the row
#'   itself is kept, with its `year` and `source`). If `FALSE`, the code is
#'   returned exactly as D-PLACE recorded it. See [missing_data] for the
#'   rule dplaceR follows throughout.
#'
#' @section Unknown IDs:
#' A `var_id` or `soc_id` that isn't a known variable or society raises a
#' warning (class `"dplaceR_no_match"`), as in [dp_variables()]. A known
#' society that simply has no value for a known variable is not an error
#' and returns no row, silently -- see [get_variable_coverage()].
#'
#' @return A tibble of values (see [dplace_values] for column definitions).
#'   With `missing_as_na = TRUE`, `code_id` is `NA` both for continuous
#'   variables (which have no codes) and for observations recorded with
#'   the missing-data code.
#'
#' @examples
#' dp_values(var_id = "EA202", soc_id = "Sa1")
#'
#' # D-PLACE's missing-data code comes back as NA by default ...
#' dp_values(var_id = "EA015", soc_id = c("Aa1", "Aa2", "Aa3"))
#' # ... or exactly as recorded
#' dp_values(var_id = "EA015", soc_id = c("Aa1", "Aa2", "Aa3"), missing_as_na = FALSE)
#'
#' @export
dp_values <- function(var_id = NULL, soc_id = NULL, missing_as_na = TRUE) {
  .dp_check_missing_as_na(missing_as_na)
  var_id <- .gs_coerce_ids(var_id, "var_id", "var_id")
  soc_id <- .gs_coerce_ids(soc_id, "soc_id", "soc_id")

  .dp_warn_unmatched(var_id, dplace_variables$var_id, "var_id", helpers = FALSE)
  .dp_warn_unmatched(soc_id, dplace_societies$soc_id, "soc_id", helpers = FALSE)

  out <- dplace_values

  if (!is.null(var_id)) {
    out <- out[out$var_id %in% var_id, , drop = FALSE]
  }
  if (!is.null(soc_id)) {
    out <- out[out$soc_id %in% soc_id, , drop = FALSE]
  }
  if (missing_as_na) {
    out <- .dp_missing_as_na(out)
  }

  tibble::as_tibble(out)
}
