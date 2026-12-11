# D-PLACE's dedicated missing-data code (code_id ending "-NA") must be NA
# everywhere a user sees values, and excluded everywhere something is
# computed -- see ?missing_data.

n_missing_obs <- sum(endsWith(dplace_values$code_id, "-NA"), na.rm = TRUE)

test_that("the snapshot really contains missing-data observations to handle", {
  expect_gt(n_missing_obs, 0)
})

test_that("dp_values returns the missing-data code as NA by default", {
  out <- dp_values()
  expect_equal(nrow(out), nrow(dplace_values))
  expect_false(any(endsWith(out$code_id, "-NA"), na.rm = TRUE))
  # value is blanked too, even for the few rows where D-PLACE gave it a label
  was_missing <- endsWith(dplace_values$code_id, "-NA") & !is.na(dplace_values$code_id)
  expect_true(all(is.na(out$value[was_missing])))
  expect_true(all(is.na(out$code_id[was_missing])))
  # nothing else is touched
  expect_identical(out$code_id[!was_missing], dplace_values$code_id[!was_missing])
  expect_identical(out$value[!was_missing], dplace_values$value[!was_missing])
  expect_identical(out$year, dplace_values$year)
})

test_that("dp_values(missing_as_na = FALSE) returns D-PLACE's codes untouched", {
  expect_identical(dp_values(missing_as_na = FALSE), tibble::as_tibble(dplace_values))
})

test_that("dp_codes flags the missing-data code, by code_id not by label", {
  codes <- dp_codes("EA015")
  expect_true("is_missing" %in% names(codes))
  expect_equal(codes$code_id[codes$is_missing], "EA015-NA")

  # EA042's missing-data code isn't labelled "Missing data"
  ea042 <- dp_codes("EA042")
  expect_equal(sum(ea042$is_missing), 1)
  expect_false(ea042$name[ea042$is_missing] == "Missing data")
})

test_that("dp_variable_data returns the missing-data code as NA by default", {
  out <- dp_variable_data("EA015")
  raw <- dp_variable_data("EA015", missing_as_na = FALSE)
  expect_equal(nrow(out), nrow(raw))
  n_miss <- sum(raw$code_id == "EA015-NA")
  expect_gt(n_miss, 0)
  expect_equal(sum(is.na(out$code_id)), n_miss)
  expect_equal(sum(is.na(out$code_label)), n_miss)
  expect_equal(sum(is.na(out$code_ord)), n_miss)
  expect_false("Missing data" %in% out$code_label)
  expect_true("Missing data" %in% raw$code_label)
  expect_equal(unique(raw$code_ord[raw$code_id == "EA015-NA"]), 99L)
})

test_that("get_society_data (long) returns the missing-data code as NA by default", {
  soc <- dp_societies(dataset = "ea")
  out <- get_society_data(soc, var_id = "EA015")
  raw <- get_society_data(soc, var_id = "EA015", missing_as_na = FALSE)
  expect_equal(nrow(out), nrow(raw))
  expect_false("Missing data" %in% out$code_label)
  expect_equal(sum(is.na(out$code_label)), sum(raw$code_label == "Missing data"))
  expect_true(all(is.na(out$value[is.na(out$code_id)])))
})

test_that("get_society_data (wide) returns the missing-data code as NA by default", {
  soc <- dp_societies(dataset = "ea")
  out <- get_society_data(soc, var_id = c("EA015", "EA042"), format = "wide")
  raw <- get_society_data(soc, var_id = c("EA015", "EA042"), format = "wide", missing_as_na = FALSE)
  expect_false("Missing data" %in% out$EA015)
  expect_equal(sum(is.na(out$EA015)), sum(raw$EA015 == "Missing data", na.rm = TRUE) + sum(is.na(raw$EA015)))
  # a missing-data code with an unusual label is caught too
  expect_true("Missing for at least 1 activity" %in% raw$EA042)
  expect_false("Missing for at least 1 activity" %in% out$EA042)
})

test_that("wide NA agrees with what get_variable_coverage counts as coded", {
  soc <- dp_societies(dataset = "ea")
  vars <- c("EA001", "EA015", "EA023", "EA042")
  wide <- get_society_data(soc, var_id = vars, format = "wide")
  cov <- get_variable_coverage(soc, var_id = vars)
  n_coded <- vapply(cov$var_id, function(v) sum(!is.na(wide[[v]])), integer(1))
  expect_equal(unname(n_coded), cov$n_coded)
})

test_that("a genuine observation beats a more recent missing-data one", {
  # The bundled snapshot has no society/variable with both kinds of
  # observation, so this exercises the two steps the wide format relies on
  # directly: missing-data rows are dropped BEFORE duplicates are collapsed
  # to the most recent.
  vals <- tibble::tibble(
    soc_id = c("S1", "S1"), var_id = c("V1", "V1"),
    value = c("a", NA), code_id = c("V1-1", "V1-NA"), year = c(1900L, 1950L)
  )
  kept <- .cult_dist_collapse_duplicates(.dp_drop_missing(vals))
  expect_equal(kept$code_id, "V1-1")
  # without dropping first, the more recent missing-data row would win
  wrong <- suppressWarnings(.cult_dist_collapse_duplicates(vals))
  expect_equal(wrong$code_id, "V1-NA")
})

test_that(".dp_missing_as_na blanks only missing-data rows", {
  vals <- tibble::tibble(
    value = c("a", "x", "3.5"), code_id = c("V1-1", "V1-NA", NA),
    code_label = c("A", "Missing data", NA), code_ord = c(1L, 99L, NA), year = 1:3
  )
  out <- .dp_missing_as_na(vals)
  expect_equal(out$value, c("a", NA, "3.5"))
  expect_equal(out$code_id, c("V1-1", NA, NA))
  expect_equal(out$code_label, c("A", NA, NA))
  expect_equal(out$code_ord, c(1L, NA, NA))
  expect_equal(out$year, 1:3)
})

test_that("missing_as_na is validated", {
  expect_error(dp_values(missing_as_na = NA), "`missing_as_na` must be TRUE or FALSE")
  expect_error(dp_variable_data("EA015", missing_as_na = "yes"), "`missing_as_na` must be TRUE or FALSE")
  expect_error(
    get_society_data("Aa1", var_id = "EA015", missing_as_na = c(TRUE, FALSE)),
    "`missing_as_na` must be TRUE or FALSE"
  )
})

test_that("the analysis functions are unaffected by dp_values' new default", {
  # they exclude the missing-data code themselves; two societies both coded
  # "missing" must not count as a compared (let alone matching) variable
  soc <- dp_societies(dataset = "ea")
  raw <- dp_values(var_id = "EA015", soc_id = soc, missing_as_na = FALSE)
  both_missing <- raw$soc_id[raw$code_id == "EA015-NA"][1:2]
  d <- suppressWarnings(get_pairwise_cult_distance(both_missing, var_id = "EA015", metric = "both"))
  expect_equal(d$n_compared, 0)
})
