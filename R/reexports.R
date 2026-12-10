# tidyselect's selection helpers, re-exported so that
# `dp_societies(region = contains("Africa"))` works with only dplaceR
# attached. Because these are the very same objects dplyr and tidyr
# re-export, attaching those packages alongside dplaceR (in either order)
# produces no masking and no conflict. See ?partial_matching for how dplaceR
# uses them.

#' @importFrom tidyselect contains
#' @export
tidyselect::contains

#' @importFrom tidyselect starts_with
#' @export
tidyselect::starts_with

#' @importFrom tidyselect ends_with
#' @export
tidyselect::ends_with

#' @importFrom tidyselect matches
#' @export
tidyselect::matches
