# --- internal helpers: warning when a filter matches nothing (not exported) --
#
# A filter that matches nothing is almost always a mistake (a misspelt
# value, an exact match where a partial one was meant, the wrong letter
# case), and a silent zero-row result hides it. Every such warning is
# raised here, with class "dplaceR_no_match", so that:
#  - a function that calls another dplaceR function internally, and reports
#    the problem in its own words, can muffle just these (.dp_quiet());
#  - a user can do the same, e.g. in a loop where empty results are
#    expected: withCallingHandlers(..., dplaceR_no_match = function(w)
#    invokeRestart("muffleWarning")), or simply suppressWarnings().

.dp_state <- new.env(parent = emptyenv())
.dp_state$n_no_match <- 0L

# Number of no-match warnings raised so far this session (muffled or not).
# A function notes it on entry; if it is unchanged on exit, no individual
# filter was reported as matching nothing -- see .dp_warn_if_empty().
.dp_no_match_count <- function() {
  .dp_state$n_no_match
}

.dp_warn_no_match <- function(...) {
  .dp_state$n_no_match <- .dp_state$n_no_match + 1L
  warning(structure(
    class = c("dplaceR_no_match", "warning", "condition"),
    list(message = paste0(...), call = NULL)
  ))
}

# Evaluates `expr` with no-match warnings muffled. For internal calls whose
# caller already reports unknown IDs / empty selections itself.
.dp_quiet <- function(expr) {
  withCallingHandlers(
    expr,
    dplaceR_no_match = function(w) invokeRestart("muffleWarning")
  )
}

.dp_quote <- function(x, max = 5) {
  out <- paste0("\"", utils::head(x, max), "\"", collapse = ", ")
  if (length(x) > max) {
    out <- paste0(out, ", ... (", length(x) - max, " more)")
  }
  out
}

# A hint for one value that matched nothing in `candidates`, or "" if there
# is nothing useful to say. In order of preference: the same text in a
# different letter case; values that contain it (where a partial match is
# probably what was meant); values that are a near miss.
.dp_suggest <- function(value, candidates, arg_name, helpers) {
  same <- candidates[tolower(candidates) == tolower(value)]
  if (length(same) > 0) {
    return(paste0(" Did you mean ", .dp_quote(same), "? (Matching is case-sensitive.)"))
  }

  holds <- candidates[grepl(value, candidates, fixed = TRUE)]
  if (length(holds) == 0) {
    holds <- candidates[grepl(tolower(value), tolower(candidates), fixed = TRUE)]
  }
  if (length(holds) > 0 && nzchar(value)) {
    hint <- paste0(
      " ", length(holds), " value", if (length(holds) != 1) "s", " contain",
      if (length(holds) == 1) "s", " it (", .dp_quote(sort(holds), 3), ")"
    )
    if (helpers) {
      hint <- paste0(
        hint, " -- for a partial match use `", arg_name, " = contains(\"", value,
        "\")`; see ?partial_matching."
      )
    } else {
      hint <- paste0(hint, ".")
    }
    return(hint)
  }

  near <- tryCatch(
    agrep(value, candidates, max.distance = 0.2, ignore.case = TRUE, value = TRUE),
    error = function(e) character(0)
  )
  if (length(near) > 0) {
    return(paste0(" Did you mean ", .dp_quote(sort(near), 3), "?"))
  }
  ""
}

# Warns about the exact-match value(s) in `values` that are not among
# `candidates`. `helpers` says whether the argument supports selection
# helpers (and so whether to suggest contains()).
.dp_warn_unmatched <- function(values, candidates, arg_name, helpers = TRUE) {
  unmatched <- unique(values[!is.na(values) & !values %in% candidates])
  if (length(unmatched) == 0) {
    return(invisible(NULL))
  }
  if (length(unmatched) == 1) {
    .dp_warn_no_match(
      "`", arg_name, "`: nothing matches \"", unmatched, "\".",
      .dp_suggest(unmatched, candidates, arg_name, helpers)
    )
  } else {
    .dp_warn_no_match(
      "`", arg_name, "`: nothing matches ", length(unmatched), " of the ",
      length(unique(values[!is.na(values)])), " values given: ", .dp_quote(unmatched), ".",
      " For the first:", .dp_suggest(unmatched[1], candidates, arg_name, helpers)
    )
  }
  invisible(NULL)
}

# For an argument with a small fixed vocabulary (`type`): warns about
# values outside it, listing the valid ones.
.dp_warn_vocab <- function(values, vocab, arg_name) {
  if (is.null(values)) {
    return(invisible(NULL))
  }
  unmatched <- unique(values[!is.na(values) & !values %in% vocab])
  if (length(unmatched) > 0) {
    .dp_warn_no_match(
      "`", arg_name, "`: nothing matches ", .dp_quote(unmatched), ". Valid values are ",
      .dp_quote(vocab, max = length(vocab)), " (case-sensitive)."
    )
  }
  invisible(NULL)
}

# Called at the end of a filtering function. If the result is empty and no
# individual filter was already reported as matching nothing since
# `count_on_entry`, the filters each match something but nothing satisfies
# all of them at once (or a pattern/range filter matched nothing) -- say so.
# `supplied` is a named logical vector: which filter arguments were given.
.dp_warn_if_empty <- function(out, count_on_entry, what, supplied) {
  given <- names(supplied)[supplied]
  if (nrow(out) > 0 || length(given) == 0 || .dp_no_match_count() != count_on_entry) {
    return(invisible(NULL))
  }
  if (length(given) == 1) {
    .dp_warn_no_match("No ", what, " match `", given, "`; returning zero rows.")
  } else {
    .dp_warn_no_match(
      "No ", what, " match all of the filters given (",
      paste0("`", given, "`", collapse = ", "),
      "); returning zero rows. Each may match something on its own -- try ",
      "them one at a time to see which combination is empty."
    )
  }
  invisible(NULL)
}
