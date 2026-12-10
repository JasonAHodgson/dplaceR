test_that("wide ordinal columns are ordered factors with levels in scale order", {
  soc <- dp_societies(dataset = "ea")
  wide <- get_society_data(soc, var_id = c("EA001", "EA015", "EA202"), format = "wide")

  expect_s3_class(wide$EA001, "ordered")
  expect_type(wide$EA015, "character") # categorical: unchanged
  expect_type(wide$EA202, "double")    # continuous: unchanged

  codes <- dp_codes("EA001")
  expect_identical(levels(wide$EA001), codes$name[!codes$is_missing])
  expect_false("Missing data" %in% levels(wide$EA001))
  # scale order, not alphabetical: "6-15%" sits between "0-5%" and "16-25%"
  expect_identical(levels(wide$EA001)[1:3], c("0-5%", "6-15%", "16-25%"))
})

test_that("ordinal levels are the full scale, whichever societies are selected", {
  few <- get_society_data(c("Aa1", "Aa2"), var_id = "EA001", format = "wide")
  all_ea <- get_society_data(dp_societies(dataset = "ea"), var_id = "EA001", format = "wide")
  expect_identical(levels(few$EA001), levels(all_ea$EA001))
  expect_lt(length(unique(few$EA001)), nlevels(few$EA001))
})

test_that("the factor's order agrees with the long format's code_ord", {
  soc <- dp_societies(dataset = "ea")
  wide <- get_society_data(soc, var_id = "EA001", format = "wide")
  long <- get_society_data(soc, var_id = "EA001")
  long <- long[!is.na(long$code_ord), ]
  m <- merge(
    data.frame(soc_id = wide$soc_id, rank = as.integer(wide$EA001)),
    long[, c("soc_id", "code_ord")],
    by = "soc_id"
  )
  expect_gt(nrow(m), 1000)
  # same ordering: rank is a strictly increasing function of code_ord
  expect_equal(cor(m$rank, m$code_ord, method = "spearman"), 1)
  expect_true(all(tapply(m$rank, m$code_ord, function(x) length(unique(x))) == 1))
})

test_that("ordered columns compare and summarise in scale order", {
  wide <- get_society_data(c("Aa1", "Aa2"), var_id = "EA001", format = "wide")
  # Aa1 is coded "76-85%", Aa2 "36-45%"
  expect_true(wide$EA001[wide$soc_id == "Aa1"] > wide$EA001[wide$soc_id == "Aa2"])
  expect_equal(as.character(max(wide$EA001)), "76-85%")
})

test_that("ordinal = 'character' returns plain labels", {
  wide <- get_society_data(c("Aa1", "Aa2"), var_id = "EA001", format = "wide", ordinal = "character")
  expect_type(wide$EA001, "character")
  expect_setequal(wide$EA001, c("76-85%", "36-45%"))
  expect_error(
    get_society_data("Aa1", var_id = "EA001", format = "wide", ordinal = "integer"),
    "should be one of"
  )
})

test_that("with missing_as_na = FALSE the missing-data label is the top level", {
  soc <- dp_societies(dataset = "ea")
  wide <- get_society_data(soc, var_id = "EA036", format = "wide", missing_as_na = FALSE)
  expect_s3_class(wide$EA036, "ordered")
  lv <- levels(wide$EA036)
  expect_equal(lv[length(lv)], "Missing data")
  expect_gt(sum(wide$EA036 == "Missing data", na.rm = TRUE), 0)
})

test_that("every ordinal variable yields valid, duplicate-free levels", {
  ord_vars <- dp_variables(type = "Ordinal")$var_id
  lv <- lapply(ord_vars, .dp_code_levels)
  expect_false(any(vapply(lv, anyDuplicated, integer(1)) > 0))
  expect_false(any(vapply(lv, anyNA, logical(1))))
  # the great majority have a real scale; a few have one state or none
  expect_gt(mean(lengths(lv) >= 2), 0.98)
})

test_that("an 'ordinal' variable with no coded states is returned as numeric", {
  # SCCS1756 is typed Ordinal but holds uncoded numbers; a factor of its
  # (non-existent) code labels would be all NA and lose the data
  expect_length(.dp_code_levels("SCCS1756"), 0)
  wide <- get_society_data(dp_societies(dataset = "sccs"), var_id = "SCCS1756", format = "wide")
  expect_type(wide$SCCS1756, "double")
  expect_gt(sum(!is.na(wide$SCCS1756)), 50)
})

test_that("long tables carry code_ord", {
  long <- get_society_data(c("Aa1", "Aa2"), var_id = c("EA001", "EA202"))
  expect_true("code_ord" %in% names(long))
  expect_type(long$code_ord, "integer")
  expect_true(all(is.na(long$code_ord[long$var_id == "EA202"])))
  expect_equal(long$code_ord[long$soc_id == "Aa1" & long$var_id == "EA001"], 8L)

  expect_true("code_ord" %in% names(dp_variable_data("EA001")))
})
