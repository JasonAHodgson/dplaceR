# Evaluates `expr`, asserting that it raises a "filter matched nothing"
# warning (class "dplaceR_no_match"), and returns its value.
with_no_match_warning <- function(expr) {
  expect_warning(out <- expr, class = "dplaceR_no_match")
  out
}
