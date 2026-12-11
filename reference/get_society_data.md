# Search and assemble a table of societies' cultural measurements

The variable-selection counterpart to \[get_society_meta()\] (which adds
society metadata to a table you already have): this builds a table of
D-PLACE's coded cultural data for a chosen set of societies and a chosen
set of variables – named explicitly with \`var_id\`, or found by
searching with \`category\`, \`type\`, and/or \`search\` (all passed
straight to \[dp_variables()\] and combined with AND, like there). At
least one of \`var_id\`, \`category\`, \`type\`, \`search\`, or
\`dataset\` must be supplied, so you don't accidentally build a table
across all several thousand bundled variables – use \[dp_variables()\]
or \[dp_search_variables()\] to see what's available first.

## Usage

``` r
get_society_data(
  soc_id = NULL,
  var_id = NULL,
  category = NULL,
  type = NULL,
  search = NULL,
  dataset = NULL,
  format = c("long", "wide"),
  society_info = TRUE,
  missing_as_na = TRUE,
  ordinal = c("ordered", "character")
)
```

## Arguments

- soc_id:

  Optional character vector of society ID(s) to include (see
  \[dp_societies()\]). Also accepts a data frame/tibble with a
  \`soc_id\` column, from which the column is used automatically.
  Defaults to every society with coded cultural data (\`type =
  "society"\`).

- var_id, category, type, search, dataset:

  Optional variable-selection criteria, passed straight to
  \[dp_variables()\] and combined with AND – see its documentation for
  what each means (including \[\`contains()\`\]\[partial_matching\]
  support for \`category\`, and a data frame/tibble with a \`var_id\`
  column for \`var_id\`). \`dataset\` restricts to variables from the
  given source dataset(s), e.g. \`"ea"\` – see \[dp_datasets()\]; since
  a society is only coded for its own dataset's variables, combining it
  with \`category\` avoids selecting hundreds of variables that are
  empty for your societies. At least one must be supplied.

- format:

  One of \`"long"\` (default) or \`"wide"\` – see Details.

- society_info:

  Logical; if \`TRUE\` (the default), join in society \`name\` (as
  \`society_name\`), \`latitude\`, \`longitude\`, \`glottocode\`, and
  \`region\`.

- missing_as_na:

  Logical; if \`TRUE\` (the default), an observation recorded with
  D-PLACE's dedicated missing-data code is returned as \`NA\` – see
  Details and \[missing_data\]. If \`FALSE\`, its label (usually
  \`"Missing data"\`) is returned as if it were a state, as D-PLACE
  recorded it; for an ordinal column it then becomes the highest level.

- ordinal:

  For \`format = "wide"\`: how to return ordinal variables' columns –
  \`"ordered"\` (the default), an ordered factor, or \`"character"\`,
  plain text labels. See Details.

## Value

A tibble – see Details for the two possible shapes.

## Details

\# Output shape (\`format\`)

- \`"long"\` (default):

  One row per society/variable \*observation\* – the same shape as
  \[dp_variable_data()\], with variable metadata (\`var_name\`,
  \`var_category\`, \`var_type\`) added so search results are
  self-describing. Every recorded observation is kept, including more
  than one per society/variable where D-PLACE has them (see
  \[dp_values()\]). \`code_label\` is the human-readable label of a
  categorical/ordinal state and \`code_ord\` its position among the
  variable's codes – for an ordinal variable, the rank of the state on
  its scale, so sort or compare by \`code_ord\`, not \`code_label\`.

- \`"wide"\`:

  One row per society, one column per variable (named by \`var_id\`) –
  ready to use directly as a data frame for analysis. Where a society
  has more than one recorded observation for a variable, the most recent
  one (by \`year\`, or the first recorded if tied/unknown) is kept, with
  a warning – see \[dp_values()\] yourself for full control over this. A
  genuine observation always takes precedence over one recorded with the
  missing-data code, whatever their years. Column types follow the
  variable's type:

  - \`"Continuous"\`: numeric.

  - \`"Ordinal"\`: an ordered factor of the human-readable code labels,
    whose levels are all of the states in D-PLACE's codebook for the
    variable, from lowest to highest (see \[dp_codes()\]) – including
    states no selected society happens to have, so the scale is the same
    whichever societies you select. See "Working with ordinal columns"
    below. (A handful of variables D-PLACE types as ordinal have no
    coded states, only numbers – e.g. \`SCCS1756\` – and are returned as
    numeric.)

  - \`"Categorical"\`: character, holding the human-readable code label.

\# Missing data An observation recorded with D-PLACE's dedicated
missing-data code is \`NA\` by default, in both formats, exactly like a
society with no observation at all – see \[missing_data\]. So in the
wide format \`NA\` always means "no usable data", and a complete-case
analysis is just \`stats::na.omit()\`.

\# Working with ordinal columns An ordered factor sorts, compares
(\`\<\`, \`max()\`), tabulates and plots in scale order, where plain
text would sort alphabetically (\`"16-25 before \`"6-15 \*
\`as.integer(x)\` gives the rank of each state, \`1\` for the lowest.
Use this for a rank correlation or to treat the scale as roughly
numeric. It is the rank, not D-PLACE's own \`ord\` value (which starts
at \`0\` for some variables) – for that, use the long format's
\`code_ord\`. \* As a predictor in \`lm()\`/\`glm()\`, R fits an ordered
factor with polynomial contrasts (coefficients named \`.L\`, \`.Q\`,
\`.C\`, ...), which surprises people expecting one coefficient per
level. Use \`factor(x, ordered = FALSE)\` for ordinary dummy coding, or
\`as.integer(x)\` for a single linear trend. \* As a response, an
ordered factor is what ordinal regression expects (e.g.
\`MASS::polr()\`). Pass \`ordinal = "character"\` to get plain text
labels instead.

## Examples

``` r
if (FALSE) { # \dontrun{
get_society_data(soc_id = c("B72", "B73"), var_id = c("B001", "B004"))
get_society_data(category = contains("Subsistence"), format = "wide")
get_society_data(search = "descent", type = "Categorical")
get_society_data(dp_societies(dataset = "ea"), dataset = "ea", category = contains("Marriage"))
} # }
```
