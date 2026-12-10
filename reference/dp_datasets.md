# Describe and summarise the source datasets in D-PLACE

D-PLACE is not one dataset but a collection of them, and knowing how
they fit together is the key to using it. Each \*society\* belongs to
exactly one source dataset (the Ethnographic Atlas, the Standard
Cross-Cultural Sample, Binford's hunter-gatherer data, ...) and is coded
only for that dataset's own cultural variables – so the Ethnographic
Atlas's societies have no values at all for the Standard Cross-Cultural
Sample's variables, and vice versa, even where both describe the same
real-world group (see \[get_related_societies()\] for linking those).
The \*environmental\* datasets (climate, elevation, biodiversity, ...)
are different: they contribute variables but no societies of their own,
and their variables are coded for the societies of several cultural
datasets at once.

## Usage

``` r
dp_datasets(dataset = NULL)
```

## Arguments

- dataset:

  Optional; restrict to these dataset(s). Each may be a short dataset
  name (e.g. \`"ea"\`, case-insensitive) or a full contribution ID (e.g.
  \`"dplace-dataset-ea"\`); a selection helper such as
  \[\`contains()\`\]\[partial_matching\] is matched against the short
  names. An unrecognised name is an error listing the valid ones.

## Value

A tibble with one row per dataset, cultural datasets first (most
societies first), then environmental ones:

- dataset:

  Short dataset name, as accepted by every \`dataset\` argument in this
  package.

- title:

  What the dataset is derived from, e.g. \`"Murdock et al. 1999
  'Ethnographic Atlas'"\`.

- kind:

  \`"cultural"\` (contributes its own societies, coded for its own
  variables) or \`"environmental"\` (contributes variables only, coded
  for other datasets' societies).

- n_societies:

  Number of societies belonging to this dataset (\`0\` for environmental
  datasets).

- n_variables:

  Number of variables this dataset contributes.

- n_categorical, n_ordinal, n_continuous:

  \`n_variables\` broken down by variable type. (These can sum to less
  than \`n_variables\`: a variable with no recorded type is counted in
  none of them.)

- n_societies_coded:

  Number of societies with at least one genuine coded value for any of
  this dataset's variables. D-PLACE's dedicated "missing data" code
  doesn't count – see \[get_variable_coverage()\].

- societies_coded_from:

  Which dataset(s) those coded societies belong to, comma-separated. For
  a cultural dataset this is just itself; for an environmental dataset
  it shows which cultural datasets' societies it can be used with.

- n_xd_linked:

  Number of this dataset's societies that are linked, by a shared
  cross-dataset ID, to a society in at least one \*other\* dataset – see
  \[get_related_societies()\].

- focal_year_min, focal_year_max:

  Range of the dataset's societies' \`main_focal_year\` (\`NA\` where
  none is recorded).

- n_focal_year_missing:

  Number of the dataset's societies with no \`main_focal_year\`.

- contribution_id:

  The dataset's full D-PLACE contribution ID; joins to
  \`contribution_id\` in \[dplace_societies\], \[dplace_variables\], and
  \[dp_contributions()\].

- description, citation, doi:

  As in \[dp_contributions()\]: D-PLACE's own description of the dataset
  (where it gives one), how to cite it, and its DOI.

## Details

\`dp_datasets()\` returns one row per dataset, with what it is, how many
societies and variables it contributes, and which societies its
variables are actually coded for – so you can see at a glance which
dataset(s) can answer your question before choosing societies and
variables. Its \`dataset\` column is the short name every \`dataset\`
argument in this package accepts, e.g. \`dp_variables(dataset = "ea")\`
or \`dp_societies(dataset = "sccs")\`.

## See also

\[dp_contributions()\] for the raw contribution records (including
phylogenies, which aren't datasets in this sense); \[dp_societies()\]
and \[dp_variables()\], whose \`dataset\` argument filters by the
datasets listed here.

## Examples

``` r
dp_datasets()
#> # A tibble: 14 × 18
#>    dataset    title        kind  n_societies n_variables n_categorical n_ordinal
#>    <chr>      <chr>        <chr>       <int>       <int>         <int>     <int>
#>  1 ea         Murdock et … cult…        1291          94            84         9
#>  2 ccmc       Bertolo et … cult…         410           1             0         0
#>  3 binford    Binford 200… cult…         339          40            13         2
#>  4 sccs       Murdock and… cult…         186        1781           975       760
#>  5 wnai       Jorgensen 1… cult…         172         429           377        51
#>  6 carneiro4  Robert L. C… cult…         127         354           354         0
#>  7 carneiro6  Robert L. C… cult…          74         618           618         0
#>  8 ecoclimate Lima-Ribeir… envi…           0          10             0         0
#>  9 gmted2010  'Global Mul… envi…           0           2             0         0
#> 10 gshhs      Wessel and … envi…           0           1             0         0
#> 11 jenkins    Jenkins et … envi…           0           3             0         0
#> 12 kreft      Kreft and J… envi…           0           1             0         0
#> 13 modis      NASA TERRA/… envi…           0           5             0         0
#> 14 teow       Olson et al… envi…           0           2             2         0
#> # ℹ 11 more variables: n_continuous <int>, n_societies_coded <int>,
#> #   societies_coded_from <chr>, n_xd_linked <int>, focal_year_min <int>,
#> #   focal_year_max <int>, n_focal_year_missing <int>, contribution_id <chr>,
#> #   description <chr>, citation <chr>, doi <chr>

# just the columns describing size
dp_datasets()[, c("dataset", "kind", "n_societies", "n_variables", "societies_coded_from")]
#> # A tibble: 14 × 5
#>    dataset    kind          n_societies n_variables societies_coded_from   
#>    <chr>      <chr>               <int>       <int> <chr>                  
#>  1 ea         cultural             1291          94 ea                     
#>  2 ccmc       cultural              410           1 ccmc                   
#>  3 binford    cultural              339          40 binford                
#>  4 sccs       cultural              186        1781 sccs                   
#>  5 wnai       cultural              172         429 wnai                   
#>  6 carneiro4  cultural              127         354 carneiro4              
#>  7 carneiro6  cultural               74         618 carneiro6              
#>  8 ecoclimate environmental           0          10 binford, ea, sccs, wnai
#>  9 gmted2010  environmental           0           2 binford, ea, sccs, wnai
#> 10 gshhs      environmental           0           1 binford, ea, sccs, wnai
#> 11 jenkins    environmental           0           3 binford, ea, sccs, wnai
#> 12 kreft      environmental           0           1 binford, ea, sccs, wnai
#> 13 modis      environmental           0           5 binford, ea, sccs, wnai
#> 14 teow       environmental           0           2 binford, ea, sccs, wnai

# one dataset's description and citation
ea <- dp_datasets("ea")
ea$description
#> [1] "The Ethnographic Atlas (EA) describes cultural practices for 1291 societies, ranging from societies with complex agricultural economies and political systems to small hunter-gatherer groups. The societies are globally distributed with especially good coverage of Africa and western North America."
ea$citation
#> [1] "Murdock, G. P., R. Textor, H. Barry, I., D. R. White, J. P. Gray, & W. T. Divale. (2025). D-PLACE dataset derived from Murdock et al. 1999 'Ethnographic Atlas' (v3.3) [Data set]. Zenodo. https://doi.org/10.5281/zenodo.17984267\nMurdock, G. P., R. Textor, H. Barry, III, D. R. White, J. P. Gray, and W. T. Divale. 1999. Ethnographic Atlas. World Cultures 10:24-136 (codebook)"
```
