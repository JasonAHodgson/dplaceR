no_match_warnings <- function(expr) {
  msgs <- character()
  withCallingHandlers(
    expr,
    dplaceR_no_match = function(w) {
      msgs <<- c(msgs, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
  msgs
}

test_that("an exact value that matches nothing warns, and suggests contains()", {
  expect_warning(
    out <- dp_societies(region = "Africa"),
    "`region`: nothing matches \"Africa\".*7 values contain it.*region = contains\\(\"Africa\"\\)",
    class = "dplaceR_no_match"
  )
  expect_equal(nrow(out), 0)
  expect_warning(get_society(region = "Africa"), "`region`: nothing matches", class = "dplaceR_no_match")
  expect_warning(
    dp_variables(category = "Property"), "`category`: nothing matches \"Property\".*contains",
    class = "dplaceR_no_match"
  )
})

test_that("a wrong letter case is pointed out", {
  expect_warning(
    dp_societies(lang_family = "austronesian"),
    "Did you mean \"Austronesian\"\\? \\(Matching is case-sensitive.\\)"
  )
  expect_warning(dp_variables(var_id = "ea015"), "`var_id`: nothing matches \"ea015\". Did you mean \"EA015\"")
})

test_that("a near miss is suggested", {
  expect_warning(dp_societies(lang_family = "Austronesean"), "Did you mean \"Austronesian\"")
})

test_that("only the unmatched values are reported, and matched ones still filter", {
  msgs <- no_match_warnings(out <- dp_societies(region = c("Malesia", "Nowhereland")))
  expect_length(msgs, 1)
  expect_match(msgs, "`region`: nothing matches \"Nowhereland\"", fixed = TRUE)
  expect_equal(unique(out$region), "Malesia")
})

test_that("several unmatched values are summarised in one warning", {
  msgs <- no_match_warnings(dp_societies(soc_id = c("B72", paste0("fake", 1:8))))
  expect_length(msgs, 1)
  expect_match(msgs, "nothing matches 8 of the 9 values given")
  expect_match(msgs, "3 more")
})

test_that("a selection helper that matches nothing warns", {
  expect_warning(
    out <- dp_societies(region = contains("Atlantis")),
    "`region`: the selection helper matched none of the", class = "dplaceR_no_match"
  )
  expect_equal(nrow(out), 0)
  expect_warning(dp_topics(topic = starts_with("zzz")), "`topic`: the selection helper matched none")
})

test_that("an invalid `type` lists the valid values", {
  expect_warning(
    dp_variables(type = "continuous"),
    "`type`: nothing matches \"continuous\". Valid values are \"Categorical\", \"Ordinal\", \"Continuous\"",
    class = "dplaceR_no_match"
  )
  expect_warning(dp_societies(type = "Society"), "Valid values are \"society\", \"languoid\"")
  expect_warning(dp_topics(type = "ordinal"), "`type`: nothing matches")
})

test_that("filters that each match something, but not together, warn once", {
  # both are real, but no Austronesian-speaking society is in this region
  msgs <- no_match_warnings(
    out <- dp_societies(region = "Northern Europe", lang_family = "Austronesian")
  )
  expect_equal(nrow(out), 0)
  expect_length(msgs, 1)
  expect_match(msgs, "No societies match all of the filters given (`region`, `lang_family`)", fixed = TRUE)

  msgs <- no_match_warnings(dp_variables(dataset = "ea", type = "Continuous", search = "zzzz"))
  expect_length(msgs, 1)
  expect_match(msgs, "No variables match all of the filters given")
})

test_that("pattern and range filters that match nothing warn", {
  expect_warning(get_society(name = "zzzzqqqq"), "`name`: no society's name matches", class = "dplaceR_no_match")
  expect_warning(dp_variables(search = "zzzzqqqq"), "No variables match `search`", class = "dplaceR_no_match")
  expect_warning(get_society(latitude = c(89, 90)), "No societies match `latitude`", class = "dplaceR_no_match")
})

test_that("an empty result is reported once, not once per cause", {
  # the per-argument warning already explains the empty result
  expect_length(no_match_warnings(dp_societies(region = "Africa")), 1)
  expect_length(no_match_warnings(dp_societies(region = "Africa", dataset = "ea")), 1)
})

test_that("an environmental dataset has no societies, and says so", {
  expect_warning(dp_societies(dataset = "ecoclimate"), "No societies match `dataset`", class = "dplaceR_no_match")
})

test_that("unknown IDs warn in dp_values and dp_variable_data", {
  expect_warning(dp_values(var_id = "EA999"), "`var_id`: nothing matches \"EA999\"", class = "dplaceR_no_match")
  expect_warning(dp_values(soc_id = "nobody"), "`soc_id`: nothing matches \"nobody\"", class = "dplaceR_no_match")
  expect_warning(out <- dp_variable_data("EA999"), "`var_id`: nothing matches", class = "dplaceR_no_match")
  expect_equal(nrow(out), 0)
})

test_that("filters that match something are silent", {
  expect_silent(dp_societies(region = "Malesia"))
  expect_silent(dp_societies(region = contains("Africa"), dataset = "ea"))
  expect_silent(get_society(name = "merina"))
  expect_silent(dp_variables(category = contains("Marriage"), dataset = "ea", type = "Categorical"))
  expect_silent(dp_topics(dataset = "ea", topic = "Marriage"))
  expect_silent(dp_values(var_id = "EA015", soc_id = c("Aa1", "Aa2")))
  expect_silent(dp_societies())
  expect_silent(dp_variables())
})

test_that("functions with their own messages don't repeat the warning", {
  # get_variable_coverage reports unknown IDs itself, in its own words
  msgs <- character()
  withCallingHandlers(
    get_variable_coverage(c("B72", "not-a-real-soc"), var_id = c("B004", "not-a-real-var")),
    warning = function(w) {
      msgs <<- c(msgs, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
  expect_length(msgs, 2)
  expect_match(msgs[1], "Society ID\\(s\\) not found, dropped")
  expect_match(msgs[2], "Variable ID\\(s\\) not found, dropped")
})

test_that("the warning can be muffled by class, leaving other warnings alone", {
  expect_silent(
    withCallingHandlers(
      dp_societies(region = "Africa"),
      dplaceR_no_match = function(w) invokeRestart("muffleWarning")
    )
  )
})
