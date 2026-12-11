# Look up coded values

Filter the long-format D-PLACE data table (\[dplace_values\]) by
variable and/or society. For an analysis-ready table that also joins in
society information and (for categorical/ordinal variables) code labels,
use \[dp_variable_data()\] instead.

## Usage

``` r
dp_values(var_id = NULL, soc_id = NULL, missing_as_na = TRUE)
```

## Arguments

- var_id:

  Optional character vector of variable ID(s) to filter to. Also accepts
  a data frame/tibble with a \`var_id\` column, from which the column is
  used automatically.

- soc_id:

  Optional character vector of society ID(s) to filter to. Also accepts
  a data frame/tibble with a \`soc_id\` column, from which the column is
  used automatically.

- missing_as_na:

  Logical; if \`TRUE\` (the default), an observation recorded with
  D-PLACE's dedicated missing-data code is returned as missing: its
  \`value\` and \`code_id\` become \`NA\` (the row itself is kept, with
  its \`year\` and \`source\`). If \`FALSE\`, the code is returned
  exactly as D-PLACE recorded it. See \[missing_data\] for the rule
  dplaceR follows throughout.

## Value

A tibble of values (see \[dplace_values\] for column definitions). With
\`missing_as_na = TRUE\`, \`code_id\` is \`NA\` both for continuous
variables (which have no codes) and for observations recorded with the
missing-data code.

## Unknown IDs

A \`var_id\` or \`soc_id\` that isn't a known variable or society raises
a warning (class \`"dplaceR_no_match"\`), as in \[dp_variables()\]. A
known society that simply has no value for a known variable is not an
error and returns no row, silently – see \[get_variable_coverage()\].

## Examples

``` r
dp_values(var_id = "EA202", soc_id = "Sa1")
#> # A tibble: 1 × 8
#>   id        soc_id var_id value code_id  year source admin_comment
#>   <chr>     <chr>  <chr>  <chr> <chr>   <int> <chr>  <chr>        
#> 1 ea-121219 Sa1    EA202  NA    NA         NA NA     NA           

# D-PLACE's missing-data code comes back as NA by default ...
dp_values(var_id = "EA015", soc_id = c("Aa1", "Aa2", "Aa3"))
#> # A tibble: 3 × 8
#>   id       soc_id var_id value     code_id  year source            admin_comment
#>   <chr>    <chr>  <chr>  <chr>     <chr>   <int> <chr>             <chr>        
#> 1 ea-18075 Aa1    EA015  Exogamous EA015-4  1950 biesele1972;bies… NA           
#> 2 ea-18076 Aa2    EA015  Clans     EA015-6  1920 huntingford1929;… NA           
#> 3 ea-18077 Aa3    EA015  Clans     EA015-6  1840 hoernl1918;hoern… NA           
# ... or exactly as recorded
dp_values(var_id = "EA015", soc_id = c("Aa1", "Aa2", "Aa3"), missing_as_na = FALSE)
#> # A tibble: 3 × 8
#>   id       soc_id var_id value     code_id  year source            admin_comment
#>   <chr>    <chr>  <chr>  <chr>     <chr>   <int> <chr>             <chr>        
#> 1 ea-18075 Aa1    EA015  Exogamous EA015-4  1950 biesele1972;bies… NA           
#> 2 ea-18076 Aa2    EA015  Clans     EA015-6  1920 huntingford1929;… NA           
#> 3 ea-18077 Aa3    EA015  Clans     EA015-6  1840 hoernl1918;hoern… NA           
```
