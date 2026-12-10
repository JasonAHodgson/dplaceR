# Cultural differentiation (Fst-style) between groups of societies

Computes cultural differentiation between GROUPS of societies – not
individual societies, see \`group\` – for one or more cultural
variables, using measures directly analogous to population-genetic Fst:
Nei's Gst for categorical (and, by default, ordinal) variables, and a
variance-ratio Qst for continuous variables (and ordinal variables when
\`type_aware = TRUE\`). Both measure what proportion of a variable's
total diversity/variance across all the groups is attributable to
differences BETWEEN groups rather than variation WITHIN them: \`0\`
means the groups are, on average, indistinguishable on that variable;
\`1\` means every group is internally uniform and no state/value is
shared between groups.

## Usage

``` r
get_cultural_FST(
  soc_id,
  group,
  var_id = NULL,
  category = NULL,
  type = NULL,
  search = NULL,
  dataset = NULL,
  type_aware = FALSE
)
```

## Arguments

- soc_id:

  Character vector of D-PLACE society IDs spanning at least two groups
  (see \[dp_societies()\]). Also accepts a data frame/tibble with a
  \`soc_id\` column, from which the column is used automatically.
  Unknown IDs are dropped with a warning.

- group:

  Assigns each society in \`soc_id\` to a group – see Details.

- var_id, category, type, search, dataset:

  Optional variable-selection criteria: \`var_id\` names variable ID(s)
  explicitly (also accepting a data frame/tibble with a \`var_id\`
  column), while \`category\`, \`type\`, \`search\`, and \`dataset\`
  select a subset by searching – all five are passed straight to
  \[dp_variables()\] and combined with AND, like there (including
  \[\`contains()\`\]\[partial_matching\] support for \`category\`). At
  least one must be supplied. \`dataset\` restricts to variables from
  the given source dataset(s), e.g. \`"ea"\` – see \[dp_datasets()\];
  since a society is only coded for its own dataset's variables,
  combining it with \`category\` avoids selecting hundreds of variables
  that are empty for your societies. \`var_id\` values not found (or not
  matched by the other criteria) are dropped with a warning.

- type_aware:

  Logical; if \`TRUE\`, ordinal variables are scored by Qst (using
  \`ord\` as a quantity) instead of Gst. Default \`FALSE\` – see
  Details. Does not affect categorical or continuous variables.

## Value

A list with two tibbles:

- \`by_variable\`:

  One row per variable: \`var_id\`, \`type\`, \`method\` (\`"Gst"\` or
  \`"Qst"\`), \`n_groups\` and \`n_societies\` actually used, and
  \`value\`. \`value\` is \`NA\` (with a warning) if fewer than two
  groups had a recorded value for that variable, or if no
  diversity/variance remains among the group(s) that did (e.g. every
  remaining society shares the same state).

- \`overall\`:

  One row per method actually used across the requested variables:
  \`method\`, \`n_variables\` it combines, and \`value\` – see Details.

## Details

Unlike \[get_cult_distance()\]/\[get_pairwise_cult_distance()\], which
compare individual societies, Fst/Qst require a within-group variance
term and so are only meaningful between groups of societies – see
\`group\`. For differentiation between every pair of groups, rather than
one combined calculation across all of them at once, use
\[get_pairwise_cultural_FST()\].

\# Groups (\`group\`) \`group\` assigns every society in \`soc_id\` to a
group, and is one of:

- \`"region"\`, \`"lang_family"\`, or \`"lang_family_id"\`:

  Use one of D-PLACE's/Glottolog's own built-in groupings directly (see
  \[dp_societies()\]).

- A named character vector:

  Names are society IDs, values are group labels – robust to
  \`soc_id\`'s order.

- An unnamed vector the same length as \`soc_id\`:

  Assigned by position.

Societies with an unknown/\`NA\` group are dropped (with a warning). At
least two groups, each with at least one remaining society, are
required.

\# Categorical/ordinal variables: Gst For each variable, treats each
group's distribution of coded states like a subpopulation's allele
frequencies (Nei, 1973): \`Ht\` is the "gene diversity" (\`1 -
sum(p_i^2)\`) of the pooled state frequencies across all groups; \`Hs\`
is the sample-size-weighted average of each group's own diversity. \`Gst
= (Ht - Hs) / Ht\`. Ordinal variables are treated this way by default
(their \`ord\` ranking is not used) unless \`type_aware = TRUE\` –
matching \[get_cult_distance()\]'s caution about treating \`ord\` gaps
as meaningful without first checking they're not driven by absent data.

\# Continuous variables: Qst For each variable, partitions the total
variance of its (pooled) values across all groups into between-group and
within-group components: \`Qst = Vb / (Vb + Vw)\`, the same
decomposition used for genetic Qst, directly analogous to Gst but for a
measured quantity rather than discrete states. Ordinal variables are
treated this way, using their \`ord\` rank as the quantity, only when
\`type_aware = TRUE\`.

\# Missing data D-PLACE's dedicated "no data" sentinel code for each
variable (see \[get_pairwise_cult_distance()\]'s documentation) is
excluded before any calculation, exactly as in \[get_cult_distance()\].
A society with no recorded (non-sentinel) state for a variable simply
doesn't contribute to that variable's calculation; \`n_societies\` in
\`by_variable\` reports how many did.

\# Overall summary Because Gst and Qst are different statistics on
different scales, they are never blended into a single number. Instead
\`overall\` gives one combined value per method actually used, via the
standard multi-locus combining method (sum of between-group components
over sum of total components across variables, not an average of
per-variable ratios, which would let a variable backed by little data
distort the result as much as one backed by a lot): \`"Gst"\` combines
every categorical/ ordinal-as-categorical variable; \`"Qst"\` combines
every continuous/ ordinal-as-quantitative variable, after first
rescaling each variable by its own full-dataset range (see
\[get_pairwise_cult_distance()\]'s \`type_aware\` documentation) so that
variables measured on different scales don't dominate the sum just from
their raw variance being numerically larger – this rescaling doesn't
change any individual variable's own Qst, only its weight in this
combined figure.

\# A note on interpretation Cultural Fst/Qst values are not directly
comparable to genetic Fst values – published applications of Fst-style
statistics to cultural trait data (e.g. Bell, Richerson & McElreath,
2009, PNAS) have found cultural differentiation running roughly an order
of magnitude higher than typical genetic Fst between the same groups.
Also bear in mind that societies within a group are rarely independent
observations – shared cultural ancestry or geographic diffusion can
inflate apparent between-group structure (the same "Galton's Problem"
concern that applies throughout cross-cultural research); grouping by
\[dp_lang_family_list()\] family, or checking results against it, is one
way to see how much of a result might reflect shared descent rather than
independent divergence.

## Examples

``` r
if (FALSE) { # \dontrun{
get_cultural_FST(
  dp_societies(lang_family = c("Indo-European", "Afro-Asiatic"))$soc_id,
  group = "lang_family", category = contains("Subsistence")
)
} # }
```
