test_that("dp_variables filters by dataset", {
  out <- dp_variables(dataset = "ea")
  expect_gt(nrow(out), 0)
  expect_true(all(out$contribution_id == "dplace-dataset-ea"))

  both <- dp_variables(dataset = c("ea", "sccs"))
  expect_setequal(unique(both$contribution_id), c("dplace-dataset-ea", "dplace-dataset-sccs"))
  expect_equal(nrow(both), nrow(out) + nrow(dp_variables(dataset = "sccs")))
})

test_that("dataset combines with the other variable filters (AND)", {
  out <- dp_variables(dataset = "ea", category = contains("Marriage"))
  expect_gt(nrow(out), 0)
  expect_true(all(out$contribution_id == "dplace-dataset-ea"))
  expect_true(all(grepl("Marriage", out$category)))
  expect_lt(nrow(out), nrow(dp_variables(category = contains("Marriage"))))

  expect_identical(
    dp_search_variables("marriage", dataset = "ea"),
    dp_variables(search = "marriage", dataset = "ea")
  )
})

test_that("dp_societies and get_society filter by dataset", {
  out <- dp_societies(dataset = "sccs")
  expect_gt(nrow(out), 0)
  expect_true(all(out$contribution_id == "dplace-dataset-sccs"))
  expect_identical(get_society(dataset = "sccs"), out)
  expect_identical(get_society(contribution_id = "dplace-dataset-sccs"), out)

  # an environmental dataset is valid, but has no societies of its own
  expect_equal(nrow(with_no_match_warning(dp_societies(dataset = "ecoclimate"))), 0)

  # dataset and contribution_id combine with AND
  expect_equal(
    nrow(with_no_match_warning(
      get_society(dataset = "ea", contribution_id = "dplace-dataset-sccs")
    )), 0
  )
})

test_that("dp_topics, dp_topic_list and dp_topic_table filter by dataset", {
  ea_vars <- dp_variables(dataset = "ea")$var_id
  topics <- dp_topics(dataset = "ea")
  expect_true(all(topics$var_id %in% ea_vars))
  expect_identical(dp_topic_list(dataset = "ea"), sort(unique(topics$topic)))

  tab <- dp_topic_table(dataset = "ea")
  expect_identical(tab$topic, dp_topic_list(dataset = "ea"))
  expect_equal(sum(tab$n_variables), nrow(topics))
  expect_identical(dp_topic_table(dataset = starts_with("ea")), tab)
})

test_that("dataset alone is enough to select variables", {
  soc <- c("B72", "B73", "B79")
  binford_vars <- dp_variables(dataset = "binford")$var_id

  long <- get_society_data(soc, dataset = "binford")
  expect_true(all(long$var_id %in% binford_vars))
  expect_gt(nrow(long), 0)

  cov <- get_variable_coverage(soc, dataset = "binford")
  expect_setequal(cov$var_id, binford_vars)
})

test_that("dataset narrows a category search in the distance and Fst functions", {
  soc <- c("B72", "B73", "B79")
  vars <- dp_variables(dataset = "binford", category = contains("Subsistence"))$var_id
  expect_gt(length(vars), 1)

  with_dataset <- suppressWarnings(get_pairwise_cult_distance(
    soc, dataset = "binford", category = contains("Subsistence"), metric = "both"
  ))
  explicit <- suppressWarnings(get_pairwise_cult_distance(soc, var_id = vars, metric = "both"))
  expect_identical(with_dataset, explicit)

  one <- suppressWarnings(get_cult_distance(
    "B72", c("B73", "B79"), dataset = "binford", category = contains("Subsistence")
  ))
  one_explicit <- suppressWarnings(get_cult_distance("B72", c("B73", "B79"), var_id = vars))
  expect_identical(one, one_explicit)

  grp <- dp_societies(region = c("Southern Africa", "Australia"), dataset = "binford")
  fst <- suppressWarnings(get_cultural_FST(
    grp, group = "region", dataset = "binford", category = contains("Subsistence")
  ))
  expect_setequal(fst$by_variable$var_id, vars)
  pfst <- suppressWarnings(get_pairwise_cultural_FST(
    grp, group = "region", dataset = "binford", category = contains("Subsistence")
  ))
  expect_setequal(unique(pfst$by_variable$var_id), vars)
})

test_that("the variable-selecting functions still require some selection", {
  expect_error(get_society_data(c("B72", "B73")), "`dataset`")
  expect_error(get_pairwise_cult_distance(c("B72", "B73")), "`dataset`")
})
