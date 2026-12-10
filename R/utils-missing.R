# --- internal helpers: D-PLACE's missing-data code (not exported) -----------
#
# The single place that decides what counts as "missing". See ?missing_data
# for the user-facing account of the rule every function follows.
#
# D-PLACE gives every coded (categorical/ordinal) variable its own dedicated
# "no data" code (e.g. "B017-NA" for variable B017), always with `ord = 99`
# -- confirmed empirically that every code_id ending "-NA" has ord == 99 and
# vice versa (bar a handful of real substantive codes that happen to also
# use ord = 99 without the "-NA" suffix, which are deliberately left alone
# here). The code is identified by that code_id suffix, NOT by its label:
# most are labelled "Missing data", but some are "missing data", and a few
# say something else entirely ("No sex ratio calculated", "Missing for at
# least 1 activity", "No in-law avoidance or missing data").
#
# Roughly a quarter of recorded categorical observations and 40% of recorded
# ordinal observations in the bundled snapshot use this code rather than a
# genuine state. Because it's a real (non-NA) code_id, it would otherwise
# flow through as if it were an ordinary recorded state: two societies both
# explicitly coded "missing" would register as matching on that variable,
# and (for ordinal variables) its ord = 99 would be treated as a real
# position at the top of the scale.
.dp_is_missing_code <- function(code_id) {
  !is.na(code_id) & endsWith(code_id, "-NA")
}

# Drops observations recorded with the missing-data code entirely, leaving
# the society/variable combination with no recorded state at all, exactly
# as if D-PLACE had never recorded anything for it. What the analysis
# functions do -- and they do it BEFORE duplicate-collapsing, so a genuine
# observation from a different source/year for the same society/variable is
# never displaced by a "missing" row that happens to have a more recent
# year.
.dp_drop_missing <- function(vals) {
  vals[!.dp_is_missing_code(vals$code_id), , drop = FALSE]
}

# Keeps observations recorded with the missing-data code, but blanks them:
# `value`, `code_id`, and (where present) `code_label`/`code_ord` become
# NA. What the value-returning functions do by default, so the row's
# `year`/`source` survive but nothing in it can be mistaken for a state.
.dp_missing_as_na <- function(vals) {
  is_missing <- .dp_is_missing_code(vals$code_id)
  for (col in intersect(c("value", "code_label", "code_ord", "code_id"), names(vals))) {
    vals[[col]][is_missing] <- NA
  }
  vals
}

# Validates a `missing_as_na` argument.
.dp_check_missing_as_na <- function(missing_as_na) {
  if (!is.logical(missing_as_na) || length(missing_as_na) != 1 || is.na(missing_as_na)) {
    stop("`missing_as_na` must be TRUE or FALSE.", call. = FALSE)
  }
  invisible(NULL)
}

# Adds `code_label` and `code_ord` (the code's human-readable name and its
# `ord` position among its variable's codes) to a table of values, matching
# on `code_id`; row order and count are unchanged. Both are NA where
# `code_id` is NA (continuous variables).
.dp_join_code_info <- function(vals) {
  idx <- match(vals$code_id, dplace_codes$code_id)
  vals$code_label <- dplace_codes$name[idx]
  vals$code_ord <- as.integer(dplace_codes$ord[idx])
  vals
}

# The levels of a coded variable, lowest `ord` first, as code labels.
# Excludes the missing-data code unless `include_missing`.
.dp_code_levels <- function(var_id, include_missing = FALSE) {
  codes <- dplace_codes[dplace_codes$var_id == var_id, c("code_id", "name", "ord"), drop = FALSE]
  if (!include_missing) {
    codes <- codes[!.dp_is_missing_code(codes$code_id), , drop = FALSE]
  }
  unique(codes$name[order(codes$ord)])
}
