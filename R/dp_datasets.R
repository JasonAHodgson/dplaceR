#' Describe and summarise the source datasets in D-PLACE
#'
#' D-PLACE is not one dataset but a collection of them, and knowing how they
#' fit together is the key to using it. Each *society* belongs to exactly
#' one source dataset (the Ethnographic Atlas, the Standard Cross-Cultural
#' Sample, Binford's hunter-gatherer data, ...) and is coded only for that
#' dataset's own cultural variables -- so the Ethnographic Atlas's societies
#' have no values at all for the Standard Cross-Cultural Sample's variables,
#' and vice versa, even where both describe the same real-world group (see
#' [get_related_societies()] for linking those). The *environmental*
#' datasets (climate, elevation, biodiversity, ...) are different: they
#' contribute variables but no societies of their own, and their variables
#' are coded for the societies of several cultural datasets at once.
#'
#' `dp_datasets()` returns one row per dataset, with what it is, how many
#' societies and variables it contributes, and which societies its
#' variables are actually coded for -- so you can see at a glance which
#' dataset(s) can answer your question before choosing societies and
#' variables. Its `dataset` column is the short name every `dataset`
#' argument in this package accepts, e.g. `dp_variables(dataset = "ea")` or
#' `dp_societies(dataset = "sccs")`.
#'
#' @param dataset Optional; restrict to these dataset(s). Each may be a
#'   short dataset name (e.g. `"ea"`, case-insensitive) or a full
#'   contribution ID (e.g. `"dplace-dataset-ea"`); a selection helper such
#'   as [`contains()`][partial_matching] is matched against the short
#'   names. An unrecognised name is an error listing the valid ones.
#'
#' @return A tibble with one row per dataset, cultural datasets first (most
#'   societies first), then environmental ones:
#' \describe{
#'   \item{dataset}{Short dataset name, as accepted by every `dataset`
#'     argument in this package.}
#'   \item{title}{What the dataset is derived from, e.g. `"Murdock et al.
#'     1999 'Ethnographic Atlas'"`.}
#'   \item{kind}{`"cultural"` (contributes its own societies, coded for its
#'     own variables) or `"environmental"` (contributes variables only,
#'     coded for other datasets' societies).}
#'   \item{n_societies}{Number of societies belonging to this dataset (`0`
#'     for environmental datasets).}
#'   \item{n_variables}{Number of variables this dataset contributes.}
#'   \item{n_categorical, n_ordinal, n_continuous}{`n_variables` broken down
#'     by variable type. (These can sum to less than `n_variables`: a
#'     variable with no recorded type is counted in none of them.)}
#'   \item{n_societies_coded}{Number of societies with at least one genuine
#'     coded value for any of this dataset's variables. D-PLACE's dedicated
#'     "missing data" code doesn't count -- see [get_variable_coverage()].}
#'   \item{societies_coded_from}{Which dataset(s) those coded societies
#'     belong to, comma-separated. For a cultural dataset this is just
#'     itself; for an environmental dataset it shows which cultural
#'     datasets' societies it can be used with.}
#'   \item{n_xd_linked}{Number of this dataset's societies that are linked,
#'     by a shared cross-dataset ID, to a society in at least one *other*
#'     dataset -- see [get_related_societies()].}
#'   \item{focal_year_min, focal_year_max}{Range of the dataset's
#'     societies' `main_focal_year` (`NA` where none is recorded).}
#'   \item{n_focal_year_missing}{Number of the dataset's societies with no
#'     `main_focal_year`.}
#'   \item{contribution_id}{The dataset's full D-PLACE contribution ID;
#'     joins to `contribution_id` in [dplace_societies],
#'     [dplace_variables], and [dp_contributions()].}
#'   \item{description, citation, doi}{As in [dp_contributions()]:
#'     D-PLACE's own description of the dataset (where it gives one), how
#'     to cite it, and its DOI.}
#' }
#'
#' @seealso [dp_contributions()] for the raw contribution records
#'   (including phylogenies, which aren't datasets in this sense);
#'   [dp_societies()] and [dp_variables()], whose `dataset` argument
#'   filters by the datasets listed here.
#'
#' @examples
#' dp_datasets()
#'
#' # just the columns describing size
#' dp_datasets()[, c("dataset", "kind", "n_societies", "n_variables", "societies_coded_from")]
#'
#' # one dataset's description and citation
#' ea <- dp_datasets("ea")
#' ea$description
#' ea$citation
#'
#' @export
dp_datasets <- function(dataset = NULL) {
  keep_ids <- .gs_resolve_dataset(dataset)

  lookup <- .dp_dataset_lookup()
  contrib <- dplace_contributions[match(lookup, dplace_contributions$contribution_id), , drop = FALSE]

  soc <- dplace_societies[
    !is.na(dplace_societies$type) & dplace_societies$type == "society", ,
    drop = FALSE
  ]
  vars <- dplace_variables

  count_by <- function(x) {
    as.integer(table(factor(x, levels = lookup)))
  }

  n_societies <- count_by(soc$contribution_id)
  n_variables <- count_by(vars$contribution_id)
  n_type <- function(type) {
    count_by(vars$contribution_id[!is.na(vars$type) & vars$type == type])
  }

  # Which societies have a genuine (non-sentinel) value for each dataset's
  # variables: one row per distinct society/variable-dataset combination.
  vals <- .cult_dist_drop_missing_sentinel(dplace_values[, c("soc_id", "var_id", "code_id")])
  coded <- unique(data.frame(
    soc_id = vals$soc_id,
    var_dataset = vars$contribution_id[match(vals$var_id, vars$var_id)],
    stringsAsFactors = FALSE
  ))
  coded$soc_dataset <- soc$contribution_id[match(coded$soc_id, soc$soc_id)]
  coded <- coded[!is.na(coded$var_dataset) & !is.na(coded$soc_dataset), , drop = FALSE]

  short_of <- stats::setNames(names(lookup), lookup)
  n_societies_coded <- count_by(coded$var_dataset)
  societies_coded_from <- vapply(lookup, function(id) {
    from <- sort(unique(coded$soc_dataset[coded$var_dataset == id]))
    if (length(from) == 0) NA_character_ else paste(short_of[from], collapse = ", ")
  }, character(1), USE.NAMES = FALSE)

  # Societies sharing an xd_id with a society from a different dataset.
  xd <- soc[!is.na(soc$xd_id), c("xd_id", "contribution_id"), drop = FALSE]
  n_datasets_per_xd <- tapply(xd$contribution_id, xd$xd_id, function(x) length(unique(x)))
  linked <- xd$contribution_id[n_datasets_per_xd[xd$xd_id] > 1]
  n_xd_linked <- count_by(linked)

  year_stat <- function(fun) {
    vapply(lookup, function(id) {
      y <- soc$main_focal_year[soc$contribution_id == id]
      y <- y[!is.na(y)]
      if (length(y) == 0) NA_integer_ else as.integer(fun(y))
    }, integer(1), USE.NAMES = FALSE)
  }
  n_focal_year_missing <- count_by(soc$contribution_id[is.na(soc$main_focal_year)])

  out <- tibble::tibble(
    dataset = names(lookup),
    title = sub("^D-PLACE dataset derived from ", "", contrib$name),
    kind = ifelse(n_societies > 0, "cultural", "environmental"),
    n_societies = n_societies,
    n_variables = n_variables,
    n_categorical = n_type("Categorical"),
    n_ordinal = n_type("Ordinal"),
    n_continuous = n_type("Continuous"),
    n_societies_coded = n_societies_coded,
    societies_coded_from = societies_coded_from,
    n_xd_linked = n_xd_linked,
    focal_year_min = year_stat(min),
    focal_year_max = year_stat(max),
    n_focal_year_missing = n_focal_year_missing,
    contribution_id = unname(lookup),
    description = contrib$description,
    citation = contrib$citation,
    doi = contrib$doi
  )

  out <- out[order(out$kind, -out$n_societies, out$dataset), , drop = FALSE]
  if (!is.null(keep_ids)) {
    out <- out[out$contribution_id %in% keep_ids, , drop = FALSE]
  }
  out
}
