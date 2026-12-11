# Build an analysis-ready table for one or more variables

Joins the coded values for the given variable(s) to society information
(name, coordinates, glottocode) and, for categorical/ordinal variables,
to human-readable code labels.

## Usage

``` r
dp_variable_data(var_id, society_info = TRUE, missing_as_na = TRUE)
```

## Arguments

- var_id:

  Character vector of variable ID(s). Also accepts a data frame/tibble
  with a \`var_id\` column, from which the column is used automatically.

- society_info:

  Logical; if \`TRUE\` (the default), join in \`name\`, \`latitude\`,
  \`longitude\`, \`glottocode\`, and \`region\` from
  \[dplace_societies\].

- missing_as_na:

  Logical; if \`TRUE\` (the default), an observation recorded with
  D-PLACE's dedicated missing-data code is returned as missing: its
  \`value\`, \`code_id\`, \`code_label\` and \`code_ord\` become \`NA\`
  (the row itself is kept, with its \`year\` and \`source\`). If
  \`FALSE\`, the code is returned exactly as D-PLACE recorded it. See
  \[missing_data\] for the rule dplaceR follows throughout.

## Value

A tibble with one row per society/variable value, including: \`soc_id\`,
\`var_id\`, \`value\` (raw), \`code_id\`, \`code_label\`, \`code_ord\`,
\`year\`, \`source\`, and (if \`society_info = TRUE\`) \`society_name\`,
\`latitude\`, \`longitude\`, \`glottocode\`, \`region\`. \`code_label\`
is the human-readable label of the code and \`code_ord\` its position
among the variable's codes (see \[dp_codes()\]) – for an ordinal
variable, the rank of the state on its scale, so \`code_ord\` is what to
sort or compare by. All three \`code\_\*\` columns are \`NA\` for
continuous variables. (For ordinal variables as ordered factors, one
column per variable, see \[get_society_data()\] with \`format =
"wide"\`.)

## Examples

``` r
dp_variable_data("B035")
#> # A tibble: 339 × 13
#>    soc_id var_id value     code_id code_label code_ord  year source society_name
#>    <chr>  <chr>  <chr>     <chr>   <chr>         <int> <int> <chr>  <chr>       
#>  1 B1     B035   Endogamo… B035-4  Endogamou…        4  1970 avadh… Punan       
#>  2 B10    B035   Endogamo… B035-5  Endogamou…        5  1900 baile… Vedda       
#>  3 B100   B035   Endogamo… B035-5  Endogamou…        5    NA blund… Worrorra    
#>  4 B101   B035   Agamous   B035-3  Agamous           3  1934 kaber… Kija        
#>  5 B102   B035   Agamous   B035-3  Agamous           3  1909 memmo… Lardil      
#>  6 B103   B035   Agamous   B035-3  Agamous           3  1928 tinda… Kaiadilt    
#>  7 B104   B035   Agamous   B035-3  Agamous           3    NA NA     Karajarri   
#>  8 B105   B035   Endogamo… B035-4  Endogamou…        4  1900 birds… Mamu        
#>  9 B106   B035   Agamous   B035-3  Agamous           3  1910 cleme… Kariyarra   
#> 10 B107   B035   Agamous   B035-3  Agamous           3  1870 brays… Warunggu    
#> # ℹ 329 more rows
#> # ℹ 4 more variables: latitude <dbl>, longitude <dbl>, glottocode <chr>,
#> #   region <chr>
```
