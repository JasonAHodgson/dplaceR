# Append D-PLACE society metadata to a tibble

Looks up one or more D-PLACE society ID columns in \`data\` against
\[dplace_societies\] and appends the requested metadata column(s), in
\`data\`'s original row order. Designed to enrich the output of this
package's other functions (e.g. \[get_geo_distance()\],
\[get_pairwise_cult_distance()\]) with society details like name or
region, without having to look them up separately.

## Usage

``` r
get_society_meta(
  data,
  id_cols = NULL,
  name = FALSE,
  latitude = FALSE,
  longitude = FALSE,
  glottocode = FALSE,
  iso_code = FALSE,
  region = FALSE,
  type = FALSE,
  main_focal_year = FALSE,
  language_level_glottocodes = FALSE,
  contribution_id = FALSE,
  xd_id = FALSE,
  lang_family = FALSE,
  lang_family_id = FALSE
)
```

## Arguments

- data:

  A data frame or tibble containing one or more society ID column(s).

- id_cols:

  Optional character vector naming the society ID column(s) in \`data\`
  to look up. If omitted, any of \`soc_id\`, \`soc_id_1\`, and
  \`soc_id_2\` present in \`data\` are used automatically.

- name, latitude, longitude, glottocode, iso_code, region, type,
  main_focal_year, language_level_glottocodes, contribution_id, xd_id,
  lang_family, lang_family_id:

  Logical; append this column of \[dplace_societies\]? Default \`FALSE\`
  for all. \`lang_family\` is the name of the society's top-level
  Glottolog language family and \`lang_family_id\` its Glottocode (see
  \[dp_lang_family_table()\]); \`xd_id\` is the cross-dataset ID shared
  by records of the same real-world group in different datasets (see
  \[get_related_societies()\]), \`NA\` for a society with none.

## Value

\`data\` as a tibble, with the requested metadata column(s) appended
(one set per matched ID column, suffixed as described in Details).
Returned unchanged (with a message) if no metadata column is requested.

## Details

Each metadata column is its own logical argument (default \`FALSE\`), so
you only get the columns you ask for – see \[dplace_societies\] for what
each one means.

\`data\` may have one society ID column (e.g. \`soc_id\`, as in
\[get_geo_distance()\]'s or \[get_cult_distance()\]'s output) or two
(e.g. \`soc_id_1\`/\`soc_id_2\`, as in \[get_pairwise_geo_distance()\]'s
or \[get_pairwise_cult_distance()\]'s output) – by default,
\`get_society_meta()\` looks for columns named \`soc_id\`, \`soc_id_1\`,
and/or \`soc_id_2\` and appends metadata for each one it finds, suffixed
to match (\`name\` for \`soc_id\`, \`name_1\`/\`name_2\` for
\`soc_id_1\`/\`soc_id_2\`). Use \`id_cols\` to specify different column
name(s) instead; appended columns are then suffixed with
\`\_\<id_col\>\`.

Society IDs in \`data\` that aren't found in \[dplace_societies\] get
\`NA\` for the appended metadata, with a warning; appending a column
that would overwrite one already in \`data\` also warns.

## Examples

``` r
if (FALSE) { # \dontrun{
geo <- get_geo_distance("B72", c("B73", "B79"), method = "great_circle")
get_society_meta(geo, name = TRUE, region = TRUE)

pw <- get_pairwise_geo_distance(c("B72", "B73", "B79"), method = "great_circle")
get_society_meta(pw, name = TRUE)

# is each pair of societies in the same language family?
pw <- get_society_meta(pw, lang_family = TRUE)
pw$same_family <- pw$lang_family_1 == pw$lang_family_2
} # }
```
