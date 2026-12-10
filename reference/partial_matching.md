# Partial and pattern matching in dplaceR's search arguments

Most of dplaceR's text filters are exact matches by default: a society
is kept if its value is one of those you supply. To match on part of a
value instead, pass one of the standard tidyselect selection helpers –
\[contains()\], \[starts_with()\], \[ends_with()\] or \[matches()\] –
exactly as you would inside \`dplyr::select()\`. This is what turns
\`get_society(region = "Africa")\` (which matches nothing, since D-PLACE
has no region literally called \`"Africa"\` – see
\`unique(dplace_societies\$region)\`) into \`get_society(region =
contains("Africa"))\` (which matches every region whose name contains
"Africa").

## Details

These are tidyselect's own functions, re-exported by dplaceR, so they
behave identically whether or not dplyr, tidyr, or the tidyverse is also
attached, and attaching those packages in any order causes no conflict.

\# Which helper does what

- \`contains("Africa")\`:

  Values containing the literal text.

- \`starts_with("CARNEIRO4")\`, \`ends_with("Africa")\`:

  Values starting/ending with the literal text.

- \`matches("^xd1\$")\`:

  Values matching a regular expression.

All four are case-insensitive by default (\`ignore.case = TRUE\`) and
accept several patterns at once, matching a value if ANY of them matches
(OR) – e.g. \`contains(c("Africa", "Asia"))\`. Several helpers can be
combined with \`c()\`, again as OR: \`region = c(contains("Africa"),
starts_with("Mal"))\`. Note that \`contains()\` matches literal text,
not a regular expression; use \`matches()\` for a regular expression.

\# Which arguments support them \* \[dp_societies()\] and
\[get_society()\]: \`soc_id\`, \`glottocode\`, \`region\`, \`xd_id\`,
\`lang_family\`, \`lang_family_id\` (and, for \[get_society()\] only,
\`iso_code\`, \`contribution_id\`, \`language_level_glottocodes\`). \*
\[dp_variables()\] – and every function that passes its
variable-selection arguments on to it (\[get_society_data()\],
\[get_variable_coverage()\], \[get_cult_distance()\],
\[get_pairwise_cult_distance()\], \[get_cultural_FST()\],
\[get_pairwise_cultural_FST()\]): \`category\`. \* \[dp_topics()\]:
\`topic\`.

Arguments with a fixed vocabulary (\`type\`), or that are already
partial matches (\`name\`, \`search\`, \`country\`), don't support them
and say so.

\# How it works, and two things to know A helper is resolved against the
distinct values of the relevant column in the full bundled table, and
replaced by the values it matches; from there on, filtering is an
ordinary exact match. As a consequence: \* A helper must be written
directly in the call (or passed straight through from your own wrapper
function's argument). It can't be computed beforehand and stored – \`x
\<- contains("Africa")\` on its own is an error, as it is for
\`dplyr::select()\`. \* Only the helper functions are supported, not the
rest of tidyselect's selection syntax (\`!\`, \`&\`, \`where()\`,
\`all_of()\`, bare names).

## See also

\[get_society()\], \[dp_societies()\], \[dp_variables()\],
\[dp_topics()\]

## Examples

``` r
dp_societies(region = contains("Africa"))
#> # A tibble: 707 × 14
#>    soc_id name    latitude longitude glottocode iso_code region            type 
#>    <chr>  <chr>      <dbl>     <dbl> <chr>      <chr>    <chr>             <chr>
#>  1 B72    !Kung     -20         21.2 juho1239   NA       Southern Africa   soci…
#>  2 B70    Dorobo      0         36   okie1245   NA       East Tropical Af… soci…
#>  3 B65    Mbuti       1.54      28.6 bila1255   NA       West-Central Tro… soci…
#>  4 B73    Naron     -21.6       21.6 naro1249   NA       Southern Africa   soci…
#>  5 B79    /Xam      -31.5       19.8 xamm1241   NA       Southern Africa   soci…
#>  6 B69    Hadza      -3.82      35.3 hadz1240   NA       East Tropical Af… soci…
#>  7 B60    Aka         2         17   base1242   NA       West-Central Tro… soci…
#>  8 B61    Bayaka      3.58      17.8 beka1240   NA       West-Central Tro… soci…
#>  9 B62    Bambote    -6.64      28.3 holo1240   NA       West-Central Tro… soci…
#> 10 B63    Baka        2.39      15.3 baka1272   NA       West-Central Tro… soci…
#> # ℹ 697 more rows
#> # ℹ 6 more variables: main_focal_year <int>, language_level_glottocodes <chr>,
#> #   contribution_id <chr>, xd_id <chr>, lang_family_id <chr>, lang_family <chr>
dp_societies(region = contains(c("Africa", "Asia")))
#> # A tibble: 882 × 14
#>    soc_id name    latitude longitude glottocode iso_code region            type 
#>    <chr>  <chr>      <dbl>     <dbl> <chr>      <chr>    <chr>             <chr>
#>  1 B72    !Kung     -20         21.2 juho1239   NA       Southern Africa   soci…
#>  2 B70    Dorobo      0         36   okie1245   NA       East Tropical Af… soci…
#>  3 B65    Mbuti       1.54      28.6 bila1255   NA       West-Central Tro… soci…
#>  4 B22    Ainu       44.0      144.  ainu1240   NA       Eastern Asia      soci…
#>  5 B73    Naron     -21.6       21.6 naro1249   NA       Southern Africa   soci…
#>  6 B79    /Xam      -31.5       19.8 xamm1241   NA       Southern Africa   soci…
#>  7 B69    Hadza      -3.82      35.3 hadz1240   NA       East Tropical Af… soci…
#>  8 B60    Aka         2         17   base1242   NA       West-Central Tro… soci…
#>  9 B61    Bayaka      3.58      17.8 beka1240   NA       West-Central Tro… soci…
#> 10 B62    Bambote    -6.64      28.3 holo1240   NA       West-Central Tro… soci…
#> # ℹ 872 more rows
#> # ℹ 6 more variables: main_focal_year <int>, language_level_glottocodes <chr>,
#> #   contribution_id <chr>, xd_id <chr>, lang_family_id <chr>, lang_family <chr>
dp_societies(soc_id = starts_with("CARNEIRO4_00"))
#> # A tibble: 9 × 14
#>   soc_id        name         latitude longitude glottocode iso_code region type 
#>   <chr>         <chr>           <dbl>     <dbl> <chr>      <chr>    <chr>  <chr>
#> 1 CARNEIRO4_001 Ancient Egy…     30       31    egyp1246   NA       North… soci…
#> 2 CARNEIRO4_002 Ancient Rom…     41.9     12.5  lati1261   NA       South… soci…
#> 3 CARNEIRO4_003 Assyrian Em…     36.4     43.2  assy1242   NA       Weste… soci…
#> 4 CARNEIRO4_004 Aztec            19      -99    clas1250   NA       Mexico soci…
#> 5 CARNEIRO4_005 China (Han …     34.3    109.   oldc1244   NA       China  soci…
#> 6 CARNEIRO4_006 Inca            -13      -72    cusc1236   NA       Weste… soci…
#> 7 CARNEIRO4_007 Kingdom of …     42.6     -5.57 leon1250   NA       South… soci…
#> 8 CARNEIRO4_008 Vikings          59       11.1  oldn1244   NA       North… soci…
#> 9 CARNEIRO4_009 Fon               7        2    fonn1241   NA       West … soci…
#> # ℹ 6 more variables: main_focal_year <int>, language_level_glottocodes <chr>,
#> #   contribution_id <chr>, xd_id <chr>, lang_family_id <chr>, lang_family <chr>
dp_societies(xd_id = matches("^xd1$"))
#> # A tibble: 3 × 14
#>   soc_id name  latitude longitude glottocode iso_code region          type   
#>   <chr>  <chr>    <dbl>     <dbl> <chr>      <chr>    <chr>           <chr>  
#> 1 B72    !Kung    -20        21.2 juho1239   NA       Southern Africa society
#> 2 Aa1    !Kung    -20        21   juho1239   NA       Southern Africa society
#> 3 SCCS2  !Kung    -19.8      20.6 juho1239   NA       Southern Africa society
#> # ℹ 6 more variables: main_focal_year <int>, language_level_glottocodes <chr>,
#> #   contribution_id <chr>, xd_id <chr>, lang_family_id <chr>, lang_family <chr>
dp_variables(category = contains("Subsistence"))
#> # A tibble: 294 × 7
#>    var_id        name           description category type  unit  contribution_id
#>    <chr>         <chr>          <chr>       <chr>    <chr> <chr> <chr>          
#>  1 B001          "Subsistence … "Group's d… Economy… Cont… %     dplace-dataset…
#>  2 B002          "Subsistence … "Group's d… Economy… Cont… %     dplace-dataset…
#>  3 B003          "Subsistence … "Group's d… Economy… Cont… %     dplace-dataset…
#>  4 B004          "Subsistence … "Subsisten… Economy… Cate… NA    dplace-dataset…
#>  5 B005          "Subsistence … "Character… Economy… Cate… NA    dplace-dataset…
#>  6 B007          "Area occupie… "Ethnograp… Populat… Cont… km2   dplace-dataset…
#>  7 B008          "Population d… "Populatio… Populat… Cont… indi… dplace-dataset…
#>  8 B010          "Size of smal… "Mean size… Communi… Cont… indi… dplace-dataset…
#>  9 B037          "Ownership of… "Ownership… Economy… Cate… NA    dplace-dataset…
#> 10 CARNEIRO4_001 "Agriculture … "Agricultu… Subsist… Cate… NA    dplace-dataset…
#> # ℹ 284 more rows
```
