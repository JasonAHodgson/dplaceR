# --- internal helpers shared by dp_societies(), get_society(),
# dp_variables(), dp_topics(), and every function that passes `category`
# through to dp_variables() ---------------------------------------------------

# Resolves a filter argument `spec` against `values` (the full, unfiltered
# column it will be matched against) and returns either `NULL` (no filter)
# or a plain character vector of values to match exactly.
#
# `spec` may be:
#  - `NULL`;
#  - a character vector (returned as is -- an exact match);
#  - a tidyselect selection helper call -- contains(), starts_with(),
#    ends_with(), matches() -- or several combined with c() (see
#    ?partial_matching). These return integer positions into the variables
#    currently registered with tidyselect, so the distinct non-missing
#    `values` are registered while `spec` is evaluated, and the positions
#    are mapped back to the values they select.
#
# This relies on R's lazy evaluation: `spec` must reach this function as a
# still-unevaluated promise, so that the helper call is first evaluated
# here, inside tidyselect::with_vars(). A CALLER MUST THEREFORE CALL THIS
# BEFORE TOUCHING THE ARGUMENT IN ANY OTHER WAY (even `is.null(arg)` forces
# it, and a helper forced outside with_vars() errors).
.gs_resolve <- function(spec, values, arg_name, warn_values = TRUE) {
  candidates <- unique(values[!is.na(values)])
  # The candidates are registered twice over -- see .gs_interpret_spec().
  out <- tidyselect::with_vars(c(candidates, candidates), spec)
  .gs_interpret_spec(out, candidates, arg_name, warn_values = warn_values)
}

# As .gs_resolve(), for `soc_id`/`var_id`-style arguments that also accept a
# data frame/tibble with an `id_col` column (see .gs_coerce_ids()). `spec`
# is still evaluated exactly once, inside with_vars(): a promise whose
# first evaluation failed can't be cleanly retried.
.gs_resolve_ids <- function(spec, values, id_col, arg_name) {
  candidates <- unique(values[!is.na(values)])
  out <- tidyselect::with_vars(c(candidates, candidates), spec)
  if (is.data.frame(out)) {
    return(.gs_coerce_ids(out, id_col, arg_name))
  }
  .gs_interpret_spec(out, candidates, arg_name)
}

# Turns an evaluated filter argument into `NULL` or a character vector of
# values to match exactly, warning (see utils-no-match.R) about any value,
# or a selection helper, that matches nothing in `candidates`
# (`warn_values = FALSE` leaves plain values to the caller to validate). `out` was evaluated with `candidates` registered
# with tidyselect TWICE over (`c(candidates, candidates)`), so a genuine
# helper result selects every matching value at two positions, `i` and
# `i + n`. A plain integer vector supplied by mistake (e.g. `soc_id = 1:3`)
# doesn't have that mirrored structure, which is how the two are told apart
# -- otherwise it would be silently treated as positions and "match" the
# first few values of the column.
.gs_interpret_spec <- function(out, candidates, arg_name, warn_values = TRUE) {
  if (is.null(out)) {
    return(NULL)
  }
  if (is.character(out)) {
    if (warn_values) {
      .dp_warn_unmatched(out, candidates, arg_name)
    }
    return(out)
  }
  n <- length(candidates)
  if (is.integer(out) && !anyNA(out)) {
    first <- sort(unique(out[out <= n]))
    second <- sort(unique(out[out > n])) - n
    if (identical(first, second)) {
      if (length(first) == 0) {
        .dp_warn_no_match(
          "`", arg_name, "`: the selection helper matched none of the ", n,
          " distinct values. (contains(), starts_with() and ends_with() match ",
          "literal text; matches() takes a regular expression.)"
        )
      }
      return(candidates[first])
    }
  }
  stop(
    "`", arg_name, "` must be a character vector for an exact match, or a ",
    "selection helper such as contains(...) for a partial match -- see ",
    "?partial_matching.",
    call. = FALSE
  )
}

# Matches column `x` against an already-resolved `spec` (see .gs_resolve()):
# an exact, NA-safe `%in%`.
.gs_match_column <- function(x, spec, arg_name) {
  !is.na(x) & x %in% spec
}

# Rejects a selection helper passed to an argument that doesn't support one
# -- rather than tidyselect's own "must be used within a *selecting*
# function" error, which wouldn't tell the user which argument was at fault
# or why. Forces `x`; any other error raised while evaluating it is
# re-raised unchanged.
.gs_reject_helper <- function(x, arg_name, reason) {
  tryCatch(
    force(x),
    error = function(e) {
      if (grepl("selecting", conditionMessage(e), fixed = TRUE)) {
        stop(
          "`", arg_name, "` doesn't support contains() or the other ",
          "selection helpers -- ", reason, call. = FALSE
        )
      }
      stop(e)
    }
  )
  invisible(NULL)
}
