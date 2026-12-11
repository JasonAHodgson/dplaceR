test_that("dp_datasets returns one row per dataset, with the documented columns", {
  out <- dp_datasets()
  expect_s3_class(out, "tbl_df")
  expect_equal(nrow(out), sum(dplace_contributions$type == "dataset", na.rm = TRUE))
  expect_false(anyDuplicated(out$dataset) > 0)
  expect_named(out, c(
    "dataset", "title", "kind", "n_societies", "n_variables", "n_categorical",
    "n_ordinal", "n_continuous", "n_societies_coded", "societies_coded_from",
    "n_xd_linked", "focal_year_min", "focal_year_max", "n_focal_year_missing",
    "contribution_id", "description", "citation", "doi"
  ))
  expect_equal(out$contribution_id, paste0("dplace-dataset-", out$dataset))
})

test_that("dp_datasets' counts agree with the bundled tables", {
  out <- dp_datasets()
  expect_equal(sum(out$n_societies), nrow(dp_societies()))
  expect_equal(sum(out$n_variables), nrow(dp_variables()))

  ea <- out[out$dataset == "ea", ]
  expect_equal(ea$n_societies, nrow(dp_societies(dataset = "ea")))
  expect_equal(ea$n_variables, nrow(dp_variables(dataset = "ea")))
  expect_equal(ea$n_continuous, nrow(dp_variables(dataset = "ea", type = "Continuous")))
  expect_equal(
    ea$n_categorical + ea$n_ordinal + ea$n_continuous,
    ea$n_variables
  )
  ea_soc <- dp_societies(dataset = "ea")
  expect_equal(ea$n_focal_year_missing, sum(is.na(ea_soc$main_focal_year)))
  expect_equal(ea$focal_year_max, max(ea_soc$main_focal_year, na.rm = TRUE))
})

test_that("dp_datasets separates cultural from environmental datasets", {
  out <- dp_datasets()
  expect_setequal(unique(out$kind), c("cultural", "environmental"))
  expect_true(all(out$n_societies[out$kind == "environmental"] == 0))
  expect_true(all(out$n_societies[out$kind == "cultural"] > 0))
  # cultural datasets come first, largest first
  cultural <- out[out$kind == "cultural", ]
  expect_equal(out$kind[seq_len(nrow(cultural))], rep("cultural", nrow(cultural)))
  expect_false(is.unsorted(rev(cultural$n_societies)))

  # a cultural dataset's variables are coded only for its own societies
  expect_equal(cultural$societies_coded_from, cultural$dataset)
  # an environmental dataset's variables are coded for other datasets' societies
  eco <- out[out$dataset == "ecoclimate", ]
  expect_gt(eco$n_societies_coded, 0)
  expect_match(eco$societies_coded_from, "ea")
})

test_that("dp_datasets counts cross-dataset links", {
  out <- dp_datasets()
  # every SCCS society is also in the Ethnographic Atlas or Binford
  sccs <- out[out$dataset == "sccs", ]
  expect_gt(sccs$n_xd_linked, 0)
  expect_lte(sccs$n_xd_linked, sccs$n_societies)
  expect_true(all(out$n_xd_linked[out$kind == "environmental"] == 0))
})

test_that("dp_datasets filters by dataset, in any accepted form", {
  expect_equal(dp_datasets("ea")$dataset, "ea")
  expect_equal(dp_datasets("EA")$dataset, "ea")
  expect_equal(dp_datasets("dplace-dataset-ea")$dataset, "ea")
  expect_setequal(dp_datasets(c("ea", "sccs"))$dataset, c("ea", "sccs"))
  expect_setequal(dp_datasets(starts_with("carneiro"))$dataset, c("carneiro4", "carneiro6"))
  expect_equal(nrow(with_no_match_warning(dp_datasets(contains("no-such-thing")))), 0)
})

test_that("an unknown dataset is an error naming the valid ones", {
  expect_error(dp_datasets("murdock"), "Unknown dataset.*\"murdock\".*\"ea\"")
  expect_error(dp_variables(dataset = "murdock"), "Unknown dataset")
  expect_error(dp_societies(dataset = c("ea", "nope")), "Unknown dataset.*\"nope\"")
  expect_error(dp_variables(dataset = NA_character_), "missing values")
  expect_error(dp_variables(dataset = 1), "must be a character vector")
})
