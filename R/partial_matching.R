#' Partial and pattern matching in dplaceR's search arguments
#'
#' Most of dplaceR's text filters are exact matches by default: a society is
#' kept if its value is one of those you supply. To match on part of a value
#' instead, pass one of the standard tidyselect selection helpers --
#' [contains()], [starts_with()], [ends_with()] or [matches()] -- exactly as
#' you would inside `dplyr::select()`. This is what turns
#' `get_society(region = "Africa")` (which matches nothing, since D-PLACE has
#' no region literally called `"Africa"` -- see
#' `unique(dplace_societies$region)`) into
#' `get_society(region = contains("Africa"))` (which matches every region
#' whose name contains "Africa").
#'
#' These are tidyselect's own functions, re-exported by dplaceR, so they
#' behave identically whether or not dplyr, tidyr, or the tidyverse is also
#' attached, and attaching those packages in any order causes no conflict.
#'
#' @details
#' # Which helper does what
#' \describe{
#'   \item{`contains("Africa")`}{Values containing the literal text.}
#'   \item{`starts_with("CARNEIRO4")`, `ends_with("Africa")`}{Values
#'     starting/ending with the literal text.}
#'   \item{`matches("^xd1$")`}{Values matching a regular expression.}
#' }
#' All four are case-insensitive by default (`ignore.case = TRUE`) and accept
#' several patterns at once, matching a value if ANY of them matches (OR) --
#' e.g. `contains(c("Africa", "Asia"))`. Several helpers can be combined with
#' `c()`, again as OR: `region = c(contains("Africa"), starts_with("Mal"))`.
#' Note that `contains()` matches literal text, not a regular expression; use
#' `matches()` for a regular expression.
#'
#' # Which arguments support them
#' * [dp_societies()] and [get_society()]: `soc_id`, `glottocode`, `region`,
#'   `xd_id`, `lang_family`, `lang_family_id` (and, for [get_society()]
#'   only, `iso_code`, `contribution_id`, `language_level_glottocodes`).
#' * [dp_variables()] -- and every function that passes its
#'   variable-selection arguments on to it ([get_society_data()],
#'   [get_variable_coverage()], [get_cult_distance()],
#'   [get_pairwise_cult_distance()], [get_cultural_FST()],
#'   [get_pairwise_cultural_FST()]): `category`.
#' * [dp_topics()]: `topic`.
#'
#' Arguments with a fixed vocabulary (`type`), or that are already partial
#' matches (`name`, `search`, `country`), don't support them and say so.
#'
#' # How it works, and two things to know
#' A helper is resolved against the distinct values of the relevant column
#' in the full bundled table, and replaced by the values it matches; from
#' there on, filtering is an ordinary exact match. As a consequence:
#' * A helper must be written directly in the call (or passed straight
#'   through from your own wrapper function's argument). It can't be
#'   computed beforehand and stored -- `x <- contains("Africa")` on its own
#'   is an error, as it is for `dplyr::select()`.
#' * Only the helper functions are supported, not the rest of tidyselect's
#'   selection syntax (`!`, `&`, `where()`, `all_of()`, bare names).
#'
#' @name partial_matching
#' @aliases partial-matching selection-helpers
#' @seealso [get_society()], [dp_societies()], [dp_variables()], [dp_topics()]
#' @examples
#' dp_societies(region = contains("Africa"))
#' dp_societies(region = contains(c("Africa", "Asia")))
#' dp_societies(soc_id = starts_with("CARNEIRO4_00"))
#' dp_societies(xd_id = matches("^xd1$"))
#' dp_variables(category = contains("Subsistence"))
NULL
