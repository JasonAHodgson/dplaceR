# --- internal helpers for the `dataset` filter argument (not exported) ------

# D-PLACE's contribution IDs for datasets all share this prefix
# ("dplace-dataset-ea"); the part after it ("ea") is the short dataset name
# users type, and what dp_datasets() reports in its `dataset` column.
.dp_dataset_prefix <- "dplace-dataset-"

# Named character vector: short dataset name -> full contribution_id, for
# every contribution of type "dataset" (phylogenies are not datasets).
.dp_dataset_lookup <- function() {
  ids <- dplace_contributions$contribution_id[
    !is.na(dplace_contributions$type) & dplace_contributions$type == "dataset"
  ]
  ids <- sort(ids)
  stats::setNames(ids, sub(.dp_dataset_prefix, "", ids, fixed = TRUE))
}

# Resolves a `dataset` argument to `NULL` (no filter) or a character vector
# of full contribution IDs. Accepts, per value, either the short dataset
# name ("ea", case-insensitive) or the full contribution ID
# ("dplace-dataset-ea"); or a selection helper (see ?partial_matching),
# matched against the short names.
#
# Unlike the other text filters, an unrecognised value is an ERROR listing
# the valid names, not a silent zero-row result: there are only a handful of
# datasets, so a value that matches none is always a mistake.
#
# As with .gs_resolve(), THIS MUST BE CALLED BEFORE ANYTHING ELSE TOUCHES
# THE ARGUMENT (a selection helper forced outside it errors).
.gs_resolve_dataset <- function(spec, arg_name = "dataset") {
  lookup <- .dp_dataset_lookup()
  # plain values are validated (as an error) just below
  out <- .gs_resolve(spec, names(lookup), arg_name, warn_values = FALSE)
  if (is.null(out)) {
    return(NULL)
  }
  if (anyNA(out)) {
    stop("`", arg_name, "` must not contain missing values.", call. = FALSE)
  }

  short <- sub(.dp_dataset_prefix, "", tolower(out), fixed = TRUE)
  unknown <- unique(out[!short %in% names(lookup)])
  if (length(unknown) > 0) {
    stop(
      "Unknown dataset(s) in `", arg_name, "`: ",
      paste0("\"", unknown, "\"", collapse = ", "),
      ". Valid datasets are: ", paste0("\"", names(lookup), "\"", collapse = ", "),
      " -- see dp_datasets() for what each one is.",
      call. = FALSE
    )
  }
  unname(lookup[unique(short)])
}
