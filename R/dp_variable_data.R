#' Build an analysis-ready table for one or more variables
#'
#' Joins the coded values for the given variable(s) to society information
#' (name, coordinates, glottocode) and, for categorical/ordinal variables,
#' to human-readable code labels.
#'
#' @param var_id Character vector of variable ID(s). Also accepts a data
#'   frame/tibble with a `var_id` column, from which the column is used
#'   automatically.
#' @param society_info Logical; if `TRUE` (the default), join in `name`,
#'   `latitude`, `longitude`, `glottocode`, and `region` from
#'   [dplace_societies].
#'
#' @param missing_as_na Logical; if `TRUE` (the default), an observation
#'   recorded with D-PLACE's dedicated missing-data code is returned as
#'   missing: its `value`, `code_id`, `code_label` and `code_ord` become `NA` (the row
#'   itself is kept, with its `year` and `source`). If `FALSE`, the code is
#'   returned exactly as D-PLACE recorded it. See [missing_data] for the
#'   rule dplaceR follows throughout.
#'
#' @return A tibble with one row per society/variable value, including:
#'   `soc_id`, `var_id`, `value` (raw), `code_id`, `code_label`, `code_ord`,
#'   `year`, `source`, and (if `society_info = TRUE`) `society_name`,
#'   `latitude`, `longitude`, `glottocode`, `region`. `code_label` is the
#'   human-readable label of the code and `code_ord` its position among the
#'   variable's codes (see [dp_codes()]) -- for an ordinal variable, the
#'   rank of the state on its scale, so `code_ord` is what to sort or
#'   compare by. All three `code_*` columns are `NA` for continuous
#'   variables. (For ordinal variables as ordered factors, one column per
#'   variable, see [get_society_data()] with `format = "wide"`.)
#'
#' @examples
#' dp_variable_data("B035")
#'
#' @export
dp_variable_data <- function(var_id, society_info = TRUE, missing_as_na = TRUE) {
  .dp_check_missing_as_na(missing_as_na)
  var_id <- .gs_coerce_ids(var_id, "var_id", "var_id")
  vals <- dp_values(var_id = var_id, missing_as_na = FALSE)

  out <- .dp_join_code_info(vals)
  if (missing_as_na) {
    out <- .dp_missing_as_na(out)
  }

  if (isTRUE(society_info)) {
    soc <- dplace_societies[, c("soc_id", "name", "latitude", "longitude",
                                 "glottocode", "region")]
    names(soc)[names(soc) == "name"] <- "society_name"
    out <- merge(out, soc, by = "soc_id", all.x = TRUE, sort = FALSE)
  }

  out <- out[, c(
    "soc_id", "var_id", "value", "code_id", "code_label", "code_ord", "year", "source",
    setdiff(names(out), c("soc_id", "var_id", "value", "code_id", "code_label", "code_ord",
                           "year", "source", "id", "admin_comment"))
  )]

  tibble::as_tibble(out)
}
