# How dplaceR handles D-PLACE's missing-data code

D-PLACE records "we have no data on this" in two different ways, and
dplaceR treats both as missing (\`NA\`), everywhere:

## Details

\* \*\*No observation at all.\*\* The society simply has no row for the
variable in \[dplace_values\]. (A society is only ever coded for its own
dataset's variables – see \[dp_datasets()\] – so this is the normal
state of affairs for most society/variable combinations.) \* \*\*An
observation recorded with the variable's missing-data code.\*\* Every
categorical and ordinal variable has its own dedicated code for this,
with a \`code_id\` ending \`-NA\` (e.g. \`"EA015-NA"\`) and \`ord =
99\`. It is common: roughly a quarter of all recorded categorical
observations, and 40 state.

The second kind is the hazard. It is a real, non-\`NA\` code, so unless
it is dealt with it behaves like an ordinary state: two societies both
coded "missing" look as if they share a trait, and on an ordinal
variable "missing" sits at the top of the scale. dplaceR therefore never
lets it through as a state unless you ask.

\# What each function does \* \*\*Functions that return coded values\*\*
– \[dp_values()\], \[dp_variable_data()\], \[get_society_data()\] – take
a \`missing_as_na\` argument, \`TRUE\` by default. An observation
recorded with the missing-data code keeps its row (so its \`year\` and
\`source\` are still there), but its \`value\`, \`code_id\`,
\`code_label\` and \`code_ord\` are \`NA\`. In \[get_society_data()\]'s
wide format the cell is \`NA\`, and a genuine observation always wins
over a missing-data one for the same society and variable. Pass
\`missing_as_na = FALSE\` to see the codes exactly as D-PLACE recorded
them. \* \*\*Functions that compute something\*\* –
\[get_variable_coverage()\], \[get_cult_distance()\],
\[get_pairwise_cult_distance()\], \[get_cultural_FST()\],
\[get_pairwise_cultural_FST()\], \[dp_datasets()\], and the plotting
functions \[plot_variable_map()\] and \[plot_variable_time()\] – always
exclude it: such an observation counts as not coded, exactly as if the
row weren't there. \* \*\*\[dp_codes()\]\*\* is the codebook, so it
still lists the code, flagged in an \`is_missing\` column.

\# Identifying the code The code is identified by its \`code_id\`
suffix, not by its label. Most are labelled \`"Missing data"\`, but some
are \`"missing data"\`, and a few say something more specific (\`"No sex
ratio calculated"\`, \`"Missing for at least 1 activity"\`, \`"No in-law
avoidance or missing data"\`). Testing a label against \`"Missing
data"\` yourself therefore misses some; use \`is.na()\` on the default
output, or \`dp_codes()\$is_missing\`.

\# What is \*not\* treated as missing \* Ordinary codes that merely
mention incomplete information – mostly in the Standard Cross-Cultural
Sample, e.g. \`"Men, no data on women"\`, \`"Agriculture, type
unknown"\`, or \`"Not applicable"\`. These are substantive states
D-PLACE chose to code, and are left alone. Whether to treat any of them
as missing is a judgement for your analysis; see \`dp_codes()\` for a
variable's full code list. \* Continuous variables have no codes. A
missing continuous observation is simply a row whose \`value\` is
already \`NA\` in D-PLACE itself.

## See also

\[get_variable_coverage()\] to see how much genuine data a set of
societies has for each variable.

## Examples

``` r
# EA015's codes, with the missing-data code flagged
dp_codes("EA015")
#> # A tibble: 7 × 6
#>   code_id  var_id name                  description               ord is_missing
#>   <chr>    <chr>  <chr>                 <chr>                   <int> <lgl>     
#> 1 EA015-1  EA015  Demes                 "Demes, i.e., communit…     1 FALSE     
#> 2 EA015-2  EA015  Segmented, no exogamy "Segmented communities…     2 FALSE     
#> 3 EA015-3  EA015  Agamous               "Agamous communities w…     3 FALSE     
#> 4 EA015-4  EA015  Exogamous             "Exogamous communities…     4 FALSE     
#> 5 EA015-5  EA015  Segmented, exogamy    "Segmented communities…     5 FALSE     
#> 6 EA015-6  EA015  Clans                 "Clan-communities, eac…     6 FALSE     
#> 7 EA015-NA EA015  Missing data          "Missing data"             99 TRUE      

# by default it comes back as NA ...
x <- dp_variable_data("EA015")
sum(is.na(x$code_label))
#> [1] 189

# ... unless you ask for D-PLACE's own codes
raw <- dp_variable_data("EA015", missing_as_na = FALSE)
table(raw$code_label)
#> 
#>               Agamous                 Clans                 Demes 
#>                   396                   237                    83 
#>             Exogamous          Missing data    Segmented, exogamy 
#>                   117                   189                     8 
#> Segmented, no exogamy 
#>                   261 
```
