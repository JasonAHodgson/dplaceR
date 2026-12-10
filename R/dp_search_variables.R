#' Search D-PLACE variables by keyword
#'
#' A thin, more discoverable wrapper around `dp_variables(search = keyword)`.
#'
#' @param keyword A search term matched (case-insensitively) against
#'   variable names and descriptions.
#' @param type Optional character vector restricting to variable type(s):
#'   `"Categorical"`, `"Ordinal"`, and/or `"Continuous"`. Does not support
#'   [`contains()`][partial_matching]. Passed straight to [dp_variables()].
#'
#' @param dataset Optional; restrict to variables contributed by these
#'   source dataset(s), e.g. `"ea"` -- passed straight to [dp_variables()];
#'   see there, and [dp_datasets()] for the datasets available.
#' @return A tibble of matching variables (see [dplace_variables] for column
#'   definitions).
#'
#' @examples
#' dp_search_variables("marriage")
#' dp_search_variables("descent", type = "Categorical")
#' dp_search_variables("marriage", dataset = "ea")
#'
#' @export
dp_search_variables <- function(keyword, type = NULL, dataset = NULL) {
  dp_variables(search = keyword, type = type, dataset = dataset)
}
