test_that("the selection helpers are tidyselect's own, so dplyr/tidyr can't conflict", {
  expect_identical(dplaceR::contains, tidyselect::contains)
  expect_identical(dplaceR::starts_with, tidyselect::starts_with)
  expect_identical(dplaceR::ends_with, tidyselect::ends_with)
  expect_identical(dplaceR::matches, tidyselect::matches)
})

test_that("namespaced helpers from tidyselect (and dplyr) work too", {
  ref <- dp_societies(region = contains("Africa"))
  expect_identical(dp_societies(region = tidyselect::contains("Africa")), ref)
  skip_if_not_installed("dplyr")
  expect_identical(dp_societies(region = dplyr::contains("Africa")), ref)
})

test_that("contains() is a literal match; matches() is the regex one", {
  # "^xd1$" as literal text appears in no xd_id; as a regex it is exactly xd1
  expect_equal(nrow(with_no_match_warning(dp_societies(xd_id = contains("^xd1$")))), 0)
  expect_identical(dp_societies(xd_id = matches("^xd1$")), dp_societies(xd_id = "xd1"))
})

test_that("starts_with()/ends_with() work", {
  out <- dp_societies(region = ends_with("Africa"))
  expect_gt(nrow(out), 0)
  expect_true(all(grepl("Africa$", out$region)))

  out2 <- dp_societies(soc_id = starts_with("SCCS"))
  expect_gt(nrow(out2), 0)
  expect_true(all(startsWith(out2$soc_id, "SCCS")))
})

test_that("several helpers combine with c() as OR", {
  out <- dp_societies(region = c(contains("Africa"), starts_with("Mal")))
  expect_true(all(grepl("Africa", out$region) | startsWith(out$region, "Mal")))
  expect_true("Malesia" %in% out$region)
  expect_true("Southern Africa" %in% out$region)
})

test_that("a helper passed through a user's own wrapper function still works", {
  wrapper <- function(...) dp_societies(...)
  expect_identical(
    wrapper(region = contains("Africa")),
    dp_societies(region = contains("Africa"))
  )
  wrapper2 <- function(r) get_society(region = r)
  expect_identical(
    wrapper2(contains("Africa")),
    get_society(region = contains("Africa"))
  )
})

test_that("a helper that matches nothing returns zero rows, not an error", {
  expect_equal(nrow(with_no_match_warning(dp_societies(region = contains("Atlantis")))), 0)
  expect_equal(nrow(with_no_match_warning(dp_variables(category = contains("Atlantis")))), 0)
})

test_that("plain character vectors, including variables, are still an exact match", {
  my_regions <- c("Malesia", "Australia")
  out <- dp_societies(region = my_regions)
  expect_setequal(unique(out$region), my_regions)
})

test_that("a non-character, non-helper value is rejected clearly", {
  expect_error(dp_societies(region = 1.5), "must be a character vector")
  expect_error(dp_societies(region = TRUE), "must be a character vector")
  # an integer vector must not be mistaken for a helper's positions
  expect_error(dp_societies(soc_id = 1:3), "must be a character vector")
  expect_error(dp_societies(region = 2L), "must be a character vector")
})

test_that("a helper on an unsupported argument names the argument", {
  expect_error(get_cult_distance("B72", "B73", type = contains("Cont")), "`type` doesn't support contains")
  expect_error(get_society_data(type = contains("Cont")), "`type` doesn't support contains")
})

test_that("an unrelated error in an unsupported argument is not swallowed", {
  expect_error(dp_societies(type = stop("boom")), "boom")
})

test_that("category helpers pass through every variable-selecting function", {
  soc <- c("B72", "B73", "B79")
  vars <- dp_variables(category = contains("Property"), type = "Continuous")$var_id
  expect_gt(length(vars), 0)

  expect_setequal(
    unique(get_society_data(soc, category = contains("Property"), type = "Continuous")$var_id),
    intersect(vars, dp_values(soc_id = soc)$var_id)
  )
  expect_setequal(
    get_variable_coverage(soc, category = contains("Property"), type = "Continuous")$var_id,
    vars
  )
  fst <- suppressWarnings(get_cultural_FST(
    dp_societies(region = c("Southern Africa", "Australia"), soc_id = starts_with("B")),
    group = "region", category = contains("Property"), type = "Continuous"
  ))
  expect_setequal(fst$by_variable$var_id, vars)
})
