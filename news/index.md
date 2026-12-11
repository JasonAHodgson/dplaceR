# Changelog

## dplaceR 0.1.0

- Initial release.
- Bundles a snapshot of the D-PLACE CLDF dataset (v3.3.0).
- Functions to browse societies
  ([`dp_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_societies.md)),
  variables
  ([`dp_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variables.md),
  [`dp_search_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_search_variables.md)),
  codes
  ([`dp_codes()`](https://jasonahodgson.github.io/dplaceR/reference/dp_codes.md)),
  values
  ([`dp_values()`](https://jasonahodgson.github.io/dplaceR/reference/dp_values.md),
  [`dp_variable_data()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variable_data.md)),
  dataset contributions
  ([`dp_contributions()`](https://jasonahodgson.github.io/dplaceR/reference/dp_contributions.md)),
  and language phylogenies
  ([`dp_trees()`](https://jasonahodgson.github.io/dplaceR/reference/dp_trees.md),
  [`dp_tree()`](https://jasonahodgson.github.io/dplaceR/reference/dp_tree.md)).
- [`dp_citation()`](https://jasonahodgson.github.io/dplaceR/reference/dp_citation.md)
  prints citation and licence information for the bundled data.
- [`get_pairwise_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_geo_distance.md)
  computes pairwise least-cost, land-route geographic distances between
  societies using the ‘geoGraph’ package (Andrea Manica’s group; not on
  CRAN, installed separately – see the function’s documentation).
- [`get_pairwise_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cult_distance.md)
  computes pairwise cultural (dis)similarity between societies from one
  or more coded D-PLACE variables, with configurable handling of missing
  data (`missing`), the returned metric (`metric`), and optional
  type-aware scoring of ordinal/continuous variables (`type_aware`).
- [`get_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_geo_distance.md)
  computes the geographic (land-route) distance from a single point – a
  D-PLACE society or an arbitrary coordinate – to a list of societies,
  using the same method as
  [`get_pairwise_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_geo_distance.md).
- [`get_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_cult_distance.md)
  computes cultural distance from a single reference culture – a D-PLACE
  society, a custom profile, or a computed modal (most common) profile
  across a group of societies – to a list of societies, using the same
  method as
  [`get_pairwise_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cult_distance.md).
- [`get_society_meta()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_meta.md)
  appends society metadata (name, region, coordinates, etc.) to a tibble
  by society ID, auto-detecting `soc_id`/`soc_id_1`/ `soc_id_2` columns
  as produced by this package’s other functions.
- [`dp_map_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_map_societies.md)
  plots societies on a world map (via ‘ggplot2’ and ‘maps’), optionally
  coloured by another column and labelled by society ID.
- [`get_society_country()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_country.md)
  reverse-geocodes a society’s coordinates to a country name (via
  ‘maps’), since D-PLACE itself only records a broad, multi-country
  world region – not country.
- [`get_society()`](https://jasonahodgson.github.io/dplaceR/reference/get_society.md)
  searches for societies matching metadata criteria: exact-match filters
  on `soc_id`, `glottocode`, `iso_code`, `region`, `type`,
  `contribution_id`, and `language_level_glottocodes`; a
  case-insensitive partial match on `name`; single-value-or-range
  matching on `latitude`, `longitude`, and `main_focal_year`; and a
  `country` filter (via
  [`get_society_country()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_country.md)
  and the ‘maps’ package) applied last, after every other criterion has
  narrowed the search. All supplied criteria combine with AND.
- [`contains()`](https://tidyselect.r-lib.org/reference/starts_with.html)
  switches an exact-match argument of
  [`get_society()`](https://jasonahodgson.github.io/dplaceR/reference/get_society.md)/
  [`dp_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_societies.md)
  (`soc_id`, `glottocode`, `iso_code`, `region`, `contribution_id`,
  `language_level_glottocodes`) to a partial/regex match via
  [`grepl()`](https://rdrr.io/r/base/grep.html) instead –
  e.g. `get_society(region = contains("Africa"))`, since D-PLACE splits
  Africa into several regions (“Southern Africa”, “West Tropical
  Africa”, etc.) with no single region literally called `"Africa"`.
  Supports multiple patterns (matched as OR), `ignore.case` (default
  `TRUE`), and `fixed` (literal instead of regex). Not supported for
  `type`, `name` (already a partial match), `country` (already
  case-insensitive), or the numeric arguments.
- [`get_pairwise_language_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_language_distance.md)
  and
  [`get_language_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_language_distance.md)
  compute linguistic (branch-length/“patristic”) distance between
  societies’ languages on a bundled D-PLACE language tree
  ([`dp_trees()`](https://jasonahodgson.github.io/dplaceR/reference/dp_trees.md)/[`dp_tree()`](https://jasonahodgson.github.io/dplaceR/reference/dp_tree.md)),
  mirroring
  [`get_pairwise_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_geo_distance.md)/[`get_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_geo_distance.md)‘s
  pairwise/single-point split. Societies are matched to tree tips via
  `glottocode`, falling back to `language_level_glottocodes` when it
  names a single Glottocode;
  [`get_language_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_language_distance.md)’s
  `point` can be a D-PLACE society ID or a bare Glottocode. Two
  important caveats: branch length units are NOT consistent across
  D-PLACE’s 114 bundled trees – most are Glottolog’s own family
  classification trees with small arbitrary integer branch lengths
  (classification depth, not time), while a minority are real dated
  phylogenies with branch lengths plausibly in years (check
  [`dp_trees()`](https://jasonahodgson.github.io/dplaceR/reference/dp_trees.md)’s
  `source` column, and see the functions’ documentation for details) –
  so distances from different trees should not be treated as comparable;
  and a pair/society whose language is on a different tree entirely has
  no distance at all. A required `cross_tree` argument (no default)
  controls that second case: `"na"` records `NA` with a summarizing
  warning; a planned `"join_root"` option (graft the two trees at the
  root, using a `multiplier` of the larger tree’s own root-to-tip depth
  as the cross-tree distance) is **not implemented yet** – no
  established method for this was found (a literature/web search turned
  up nothing beyond supertree methods, which require overlapping taxa
  and don’t apply here), and it needs more thought given the units
  caveat above, so `cross_tree = "join_root"` currently errors
  explaining this; `multiplier` (default `2`) is reserved in the
  signature for when it ships.
- [`get_society_data()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_data.md)
  searches and assembles D-PLACE’s coded cultural data for a chosen set
  of societies and a chosen set of variables – named explicitly
  (`var_id`), or found by searching (`category`, `type`, `search`,
  passed straight to
  [`dp_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variables.md)
  and combined with AND; at least one of the four must be supplied).
  `format = "long"` (default) returns one row per society/variable
  observation, like
  [`dp_variable_data()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variable_data.md),
  with variable metadata (`var_name`, `var_category`, `var_type`) added;
  `format = "wide"` returns one row per society and one column per
  variable (named by `var_id`), ready to use directly for analysis –
  `"Continuous"` columns are numeric, `"Categorical"`/ `"Ordinal"`
  columns hold the human-readable code label, and a society with more
  than one recorded observation for a variable has them collapsed to the
  most recent (by year), with a warning.
- [`dp_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variables.md)’s
  `category` argument now supports
  [`contains()`](https://tidyselect.r-lib.org/reference/starts_with.html)
  for a partial/regex match, for the same reason `region` needed it:
  many `category` values are several topics joined with `", "` (e.g.
  `"Economy, Property, Subsistence"`), so an exact match like
  `category = "Subsistence"` silently misses those –
  `category = contains("Subsistence")` matches any category string that
  mentions the term. Not supported for `type` (a fixed vocabulary).
- [`get_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_cult_distance.md)
  and
  [`get_pairwise_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cult_distance.md)
  gained the same variable-selection criteria as
  [`get_society_data()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_data.md):
  `var_id` is now optional, and `category`, `type`, and/or `search` can
  be given instead (or alongside it) to select the variable set by
  searching – e.g.
  `get_pairwise_cult_distance(soc_id, category = contains("Subsistence"))`
  – combined with AND and passed straight to
  [`dp_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variables.md),
  exactly as in
  [`get_society_data()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_data.md).
  At least one of `var_id`/`category`/`type`/ `search` must be supplied.
  Incidental fix:
  [`get_pairwise_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cult_distance.md)’s
  “only one variable requested” warning is now based on the *resolved*
  variable set rather than the raw `var_id` argument, so it also fires
  when other variable(s) were requested but dropped as unmatched,
  leaving only one.
- [`dp_topics()`](https://jasonahodgson.github.io/dplaceR/reference/dp_topics.md)
  splits every variable’s (often compound) `category` string into its
  individual topics and returns one row per variable/topic pair
  (`var_id`, `var_name`, `topic`), for browsing, counting, or filtering
  on a single clean topic –
  e.g. `sort(table(dp_topics()$topic), decreasing = TRUE)` for topic
  counts, or `dp_topics(topic = "Subsistence")`. Topics are split and
  trimmed but not otherwise normalized: D-PLACE’s own category text has
  a handful of near-duplicate topics (`"Labor"`/`"Labour"`,
  `"Settlement"`/`"Settlements"`, `"Dwelling"`/`"Dwellings"`,
  `"Wealth Transactions"`/`"Wealth transactions"`, `"War"`/`"Warfare"`),
  and both spellings appear as distinct topics rather than being
  silently merged – `topic` supports
  [`contains()`](https://tidyselect.r-lib.org/reference/starts_with.html)
  (case-insensitive by default) to combine them yourself,
  e.g. `topic = contains("Wealth")`.
- [`dp_topic_list()`](https://jasonahodgson.github.io/dplaceR/reference/dp_topic_list.md)
  returns a sorted character vector of every distinct topic – a quick
  `sort(unique(dp_topics()$topic))` to see what’s available before
  filtering by it.
- [`dp_topic_table()`](https://jasonahodgson.github.io/dplaceR/reference/dp_topic_table.md)
  returns a two-column tibble (`topic`, `n_variables`), one row per
  topic in the same order as
  [`dp_topic_list()`](https://jasonahodgson.github.io/dplaceR/reference/dp_topic_list.md),
  counting how many variables carry each – a quick way to see which
  topics are broad and which are narrow before filtering by one.
- Bug fix:
  [`get_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_geo_distance.md)
  and
  [`get_pairwise_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_geo_distance.md)
  no longer fail their whole call (“Not all nodes are connected by the
  graph.”) when some requested societies have no land route to each
  other (e.g. they’re on different continents, or either is on an
  island) – ‘geoGraph’‘s bundled world graphs have sea-crossing edges
  removed, so they aren’t fully connected. Unreachable societies/pairs
  are now dropped/recorded as `NA` instead, with a warning, and only
  societies/pairs with a computable land-route distance are returned.
  This uses the ’RBGL’ package (already a dependency of ‘geoGraph’
  itself), now listed in Suggests.
- Performance:
  [`get_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_geo_distance.md)
  now uses geoGraph’s single-source `dijkstraFrom()` (one shortest-path
  tree from `point`) instead of `dijkstraBetween()`’s all-pairs
  computation, which was also computing (and discarding) every
  society-to-society distance. This makes it efficient for large
  `soc_id` lists – previously its cost grew roughly quadratically with
  the number of societies requested, the same as
  [`get_pairwise_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_geo_distance.md)’s
  inherently all-pairs cost, even though
  [`get_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_geo_distance.md)
  only ever needed point-to-society distances.
- Bug fix:
  [`get_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_geo_distance.md)
  and
  [`get_pairwise_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_geo_distance.md)
  no longer error with “geoGraph’s … distance output did not have the
  expected structure” on ordinary real-world input. Two distinct issues,
  both only reproducible against a live ‘geoGraph’ install (not in a
  sandbox without it): `dijkstraFrom()`’s result is named
  `"<origin>:<destination>"`, not just the destination, which
  [`get_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_geo_distance.md)
  didn’t account for; and `gPath2dist()` returns a `dist` object with no
  [`names()`](https://rdrr.io/r/base/names.html) at all – rather than a
  named vector – whenever the requested pairs span more than one
  distinct origin node (the normal case for 3+ societies), which
  [`get_pairwise_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_geo_distance.md)
  didn’t account for either (this second issue predates the
  `dijkstraFrom()` work above and had been latent since the function was
  first written). Both functions now verify structure against the
  underlying `gPath` object, which is reliably named either way.
- Breaking change:
  [`get_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_geo_distance.md)
  and
  [`get_pairwise_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_geo_distance.md)
  gained a required `method` argument (no default) with three genuinely
  different measures: `"migration"` (their previous, only behaviour – a
  least-cost path across geoGraph’s world grid using its bundled
  habitat-based edge costs, which turns out to be an arbitrary
  graph-cost measure, *not* a physical distance despite past
  documentation implying otherwise – see below); `"great_circle"`
  (straight-line haversine distance in km, ignoring land/sea entirely –
  needs neither ‘geoGraph’ nor `graph`, and has no connectivity
  restrictions); and `"land_route_km"` (real physical distance in km
  along the same land-only route as `"migration"`, weighting each grid
  edge by its true great-circle length instead of an arbitrary cost, and
  adding each endpoint’s own distance to the graph node it snapped to –
  without that addition, routing between two *snapped* nodes could come
  out shorter than the straight line between the original, un-snapped
  coordinates, breaking the guarantee that `"land_route_km"` is always
  \>= `"great_circle"` for the same pair). The output column is now
  called `geo_distance` (was `distance_km`) for both functions, since
  its units depend on `method` – named specifically (rather than the
  generic `distance`) so it can’t be confused with
  [`get_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_cult_distance.md)/[`get_pairwise_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cult_distance.md)’s
  own `cult_distance` column when both are joined into the same tibble
  (e.g. via \[get_society_meta()\]) or plotted together. Existing code
  must be updated to pass `method` explicitly and to read `geo_distance`
  instead of `distance_km`.
- Bug fix: the values previously returned by
  [`get_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_geo_distance.md)
  and
  [`get_pairwise_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_geo_distance.md)
  (now `method = "migration"`) were mislabelled as kilometres
  (`distance_km`) but were never physical distances at all – geoGraph’s
  bundled `worldgraph.10k`/`worldgraph.40k` objects ship with a
  habitat-based edge cost (land-land edges cost ~1) with sea-crossing
  edges already removed, so the least-cost “distance” computed from them
  is effectively a hop count across the graph’s grid, in arbitrary units
  – confirmed against geoGraph’s own source and its vignette (which
  labels this exact quantity “arbitrary units”). Real physical distance
  is now available via the new `method = "great_circle"` or
  `"land_route_km"` (see above); the latter deliberately doesn’t use
  geoGraph’s own `setDistCosts()`, since it computes distance via
  [`fields::rdist.earth()`](https://rdrr.io/pkg/fields/man/rdist.earth.html)
  without overriding that function’s default of *miles*, not km –
  another silent-unit trap this package now avoids entirely by computing
  great-circle distance itself.
- `dplace_societies` gains an `xd_id` column: D-PLACE’s cross-dataset
  identifier, linking societies from different contributed datasets that
  independently code the same real-world group – e.g. the !Kung are
  coded separately by Binford’s dataset, the Ethnographic Atlas, and the
  Standard Cross-Cultural Sample, and all three share `xd_id = "xd1"`.
  This column was present in D-PLACE’s own CLDF data all along but was
  previously dropped when building this package’s bundled data. Most
  societies (roughly 70% of the bundled snapshot) have no `xd_id` at all
  (`NA`) – they haven’t been cross-referenced to another dataset.
  `xd_id` is now also a filter argument on both
  [`dp_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_societies.md)
  and
  [`get_society()`](https://jasonahodgson.github.io/dplaceR/reference/get_society.md),
  with full
  [`contains()`](https://tidyselect.r-lib.org/reference/starts_with.html)
  support, e.g. `get_society(xd_id = "xd1")`.
- [`get_related_societies()`](https://jasonahodgson.github.io/dplaceR/reference/get_related_societies.md)
  finds every other society sharing a given society’s `xd_id` –
  e.g. `get_related_societies("B72")` returns the !Kung codings from the
  Ethnographic Atlas and the SCCS alongside Binford’s own. Accepts
  multiple society IDs at once (one row per queried/related pair in the
  result, so each input’s matches stay traceable); warns (but doesn’t
  error) for an unknown society ID, a society with no `xd_id`, or an
  `xd_id` that currently has no other society sharing it – as long as at
  least one requested society has an `xd_id` at all.
- `dplace_societies` gains `lang_family_id`/`lang_family` columns: each
  society’s top-level Glottolog language family (e.g.
  `lang_family_id = "indo1319"`, `lang_family = "Indo-European"`). Named
  `lang_family*` (not plain `family`) to avoid clashing with D-PLACE’s
  own “family” cultural/kinship variables, which mean something
  unrelated. D-PLACE’s own CLDF data has no family classification at all
  (only a leaf Glottocode per society), so this is joined in from a
  separate, pinned Glottolog CLDF release (see `dplace_meta`’s new
  `glottolog_version`/`glottolog_source_repo` columns, and
  [`dp_citation()`](https://jasonahodgson.github.io/dplaceR/reference/dp_citation.md),
  which now reports it too) – every one of the 2837 distinct Glottocodes
  in the bundled D-PLACE snapshot matched. An isolate (a language with
  no known relatives, e.g. Zuni) is its own top-level family, so
  `lang_family`/`lang_family_id` equal the language’s own
  name/Glottocode in that case; `NA` for the small number of societies
  with no `glottocode` at all. `lang_family`/`lang_family_id` are now
  filter arguments on both
  [`dp_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_societies.md)
  and
  [`get_society()`](https://jasonahodgson.github.io/dplaceR/reference/get_society.md),
  with full
  [`contains()`](https://tidyselect.r-lib.org/reference/starts_with.html)
  support – e.g. `get_society(lang_family = "Indo-European")` or
  `dp_societies(lang_family = contains("Austro"))` to match both
  Austroasiatic and Austronesian at once.
- [`dp_lang_family_list()`](https://jasonahodgson.github.io/dplaceR/reference/dp_lang_family_list.md)
  returns a sorted character vector of every distinct top-level language
  family among coded (`type = "society"`) societies – a quick way to see
  what’s available before filtering by `lang_family`.
- [`dp_lang_family_table()`](https://jasonahodgson.github.io/dplaceR/reference/dp_lang_family_table.md)
  returns a two-column tibble (`lang_family`, `n_societies`), one row
  per family in the same order as
  [`dp_lang_family_list()`](https://jasonahodgson.github.io/dplaceR/reference/dp_lang_family_list.md),
  counting how many coded societies belong to each – a quick way to see
  which families are well represented before filtering by one.
- Licence change: dplaceR is now licensed under GPL (\>= 3) (was MIT),
  to match the ‘tidypopgen’ package.
- dplaceR now asks to be cited in its own right, alongside D-PLACE: an
  `inst/CITATION` file (so `citation("dplaceR")` returns a proper
  reference, crediting Jason A. Hodgson as package author), a
  `CITATION.cff` file at the repository root (for GitHub’s native “Cite
  this repository” widget), and updated wording in
  [`dp_citation()`](https://jasonahodgson.github.io/dplaceR/reference/dp_citation.md),
  the package startup message, the package-level help page
  ([`?dplaceR`](https://jasonahodgson.github.io/dplaceR/reference/dplaceR-package.md)),
  and the README all now ask users to cite the dplaceR package itself in
  addition to D-PLACE and the source dataset(s).
- [`dp_search_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_search_variables.md)
  gains a `type` argument (`"Categorical"`, `"Ordinal"`, and/or
  `"Continuous"`, passed straight to
  [`dp_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variables.md)),
  so you can search by keyword and restrict to a variable type in one
  call instead of going through `dp_variables(search = ..., type = ...)`
  yourself.
- [`dp_topics()`](https://jasonahodgson.github.io/dplaceR/reference/dp_topics.md),
  [`dp_topic_list()`](https://jasonahodgson.github.io/dplaceR/reference/dp_topic_list.md),
  and
  [`dp_topic_table()`](https://jasonahodgson.github.io/dplaceR/reference/dp_topic_table.md)
  gain a `type` argument, restricting topic browsing/counting to
  variables of the given type(s) – applied before variables are split
  into topics, so it selects which variables (and hence which
  variable/topic pairs) contribute to the result.
  ([`dp_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variables.md),
  [`get_society_data()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_data.md),
  [`get_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_cult_distance.md),
  and
  [`get_pairwise_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cult_distance.md)
  already supported filtering by `type`.)
- Bug fix:
  [`get_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_cult_distance.md)
  and
  [`get_pairwise_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cult_distance.md)
  no longer treat D-PLACE’s own “missing data” sentinel code (a
  dedicated code per variable, e.g. `"B017-NA"`, always with `ord = 99`)
  as a real observed state. Roughly a quarter of recorded categorical
  observations and 40% of recorded ordinal observations in the bundled
  snapshot use this sentinel rather than a genuine value, and because
  it’s a real (non-`NA`) `code_id`, it previously flowed straight
  through as if it were one: two societies both explicitly coded
  “missing” on a variable would register as *matching* on it, and for
  ordinal variables its `ord = 99` would pollute
  `.cult_dist_var_range()`’s range and any `type_aware = TRUE` scaled
  comparison against it. Such observations are now dropped before
  comparison – including in `modal = TRUE`’s modal-vote calculation, and
  when `culture` is a single society ID – leaving the society/variable
  combination with no recorded state, exactly as if D-PLACE had never
  recorded anything for it. This does not affect
  [`dp_variable_data()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variable_data.md)/[`get_society_data()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_data.md),
  which already surface the sentinel transparently via
  `code_label = "Missing data"` rather than silently treating it as
  data.
- [`get_cultural_FST()`](https://jasonahodgson.github.io/dplaceR/reference/get_cultural_FST.md)
  and
  [`get_pairwise_cultural_FST()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cultural_FST.md)
  compute cultural differentiation between GROUPS of societies (not
  individual societies – Fst/Qst need a within-group variance term,
  which a single society doesn’t have), analogous to population-genetic
  Fst: Nei’s Gst for categorical variables (and, by default, ordinal
  ones, using their coded states rather than `ord`), and a
  variance-ratio Qst for continuous variables (and ordinal variables
  with `type_aware = TRUE`, using `ord` as a quantity). `group` assigns
  each society to a group – one of D-PLACE’s/Glottolog’s own built-in
  groupings (`"region"`, `"lang_family"`, `"lang_family_id"`) or a
  custom vector.
  [`get_cultural_FST()`](https://jasonahodgson.github.io/dplaceR/reference/get_cultural_FST.md)
  computes one value per variable across all supplied groups at once;
  [`get_pairwise_cultural_FST()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cultural_FST.md)
  computes it separately for every pair of groups, mirroring how
  [`get_pairwise_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cult_distance.md)
  relates to
  [`get_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_cult_distance.md).
  Both return a `by_variable` table plus an `overall` summary combining
  Gst results and Qst results separately (via summed components, the
  standard multi-locus combining method, not an average of per-variable
  ratios) – Gst and Qst are never blended into a single number, since
  they’re different statistics on different scales. D-PLACE’s
  missing-data sentinel codes are excluded exactly as in
  [`get_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_cult_distance.md).
- Performance:
  [`get_pairwise_cultural_FST()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cultural_FST.md)
  now precomputes each variable’s per-group summary statistics once,
  rather than rescanning raw data for every pair of groups – the number
  of pairs grows quadratically with the number of groups
  (e.g. `group = "lang_family"` across the whole bundled dataset has
  ~200 groups and so ~20,000 pairs), which made the original approach
  impractically slow. A realistic query at that scale (every lang_family
  pair, ~250 variables) now completes in under two minutes instead of
  not finishing at all.
- Bug fix / feature: every function taking `soc_id` and/or `var_id`
  ([`dp_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_societies.md),
  [`dp_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variables.md),
  [`dp_values()`](https://jasonahodgson.github.io/dplaceR/reference/dp_values.md),
  [`dp_variable_data()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variable_data.md),
  [`dp_codes()`](https://jasonahodgson.github.io/dplaceR/reference/dp_codes.md),
  [`dp_topics()`](https://jasonahodgson.github.io/dplaceR/reference/dp_topics.md),
  [`get_society()`](https://jasonahodgson.github.io/dplaceR/reference/get_society.md),
  [`get_related_societies()`](https://jasonahodgson.github.io/dplaceR/reference/get_related_societies.md),
  [`get_society_country()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_country.md),
  [`get_society_data()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_data.md),
  [`get_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_geo_distance.md),
  [`get_pairwise_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_geo_distance.md),
  [`get_language_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_language_distance.md),
  [`get_pairwise_language_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_language_distance.md),
  [`get_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_cult_distance.md),
  [`get_pairwise_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cult_distance.md),
  [`get_cultural_FST()`](https://jasonahodgson.github.io/dplaceR/reference/get_cultural_FST.md),
  and
  [`get_pairwise_cultural_FST()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cultural_FST.md))
  now accepts a data frame/tibble with a `soc_id`/`var_id` column in
  place of a plain character vector, using that column automatically –
  so passing an earlier result straight through
  (e.g. `var_id = dp_variables(category = contains("Marriage"))`,
  without remembering to index `$var_id`) now works as expected instead
  of silently matching nothing (the previous fix in this release only
  made that case error clearly; it now works). A data frame/tibble
  missing the expected column still errors clearly, naming the fix.
- [`get_lang_clade()`](https://jasonahodgson.github.io/dplaceR/reference/get_lang_clade.md)
  finds societies belonging to a language grouping finer than
  `lang_family`/`lang_family_id` (which only track the top-level
  Glottolog family – e.g. Bantu languages are all classified under
  “Atlantic-Congo”, alongside hundreds of unrelated languages, with no
  bundled column identifying Bantu specifically). Give it two or more
  societies/Glottocodes known to belong to the group you want (e.g. Zulu
  and Ganda for Bantu), and it returns every society whose language
  falls in the smallest clade containing all of them – their most recent
  common ancestor in the relevant bundled tree
  ([`dp_trees()`](https://jasonahodgson.github.io/dplaceR/reference/dp_trees.md)/[`dp_tree()`](https://jasonahodgson.github.io/dplaceR/reference/dp_tree.md)).
  Warns if the identified clade spans the seeds’ entire top-level family
  tree, a sign the seeds may not tightly bracket the intended group.
- [`plot_distance_tree()`](https://jasonahodgson.github.io/dplaceR/reference/plot_distance_tree.md)
  builds and plots a distance-based tree (via
  [`ape::nj()`](https://rdrr.io/pkg/ape/man/nj.html), or
  `method = "upgma"`) from any of this package’s pairwise
  distance/differentiation tables –
  [`get_pairwise_geo_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_geo_distance.md),
  [`get_pairwise_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cult_distance.md),
  [`get_pairwise_language_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_language_distance.md)
  (`soc_id_1`/`soc_id_2`-keyed), or
  [`get_pairwise_cultural_FST()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cultural_FST.md)‘s
  `overall`/`by_variable` tibbles (`group_1`/`group_2`-keyed) – or any
  data frame following the same one-row-per-unique-pair convention.
  `root` controls how the tree is rooted: `"none"` (left exactly as
  `method` produces it – genuinely unrooted for `"nj"`), `"midpoint"`
  (via the new ’phangorn’ Suggests dependency), or `"outgroup"` (one or
  more specified tips, via
  [`ape::root()`](https://rdrr.io/pkg/ape/man/root.html)). Missing
  (`NA`) pairwise distances – e.g. from societies with no land route, or
  languages on different trees – are handled via `on_missing`: `"drop"`
  (the default) repeatedly excludes whichever node has the most
  remaining missing distances until none are left, with a warning naming
  what was dropped; `"error"` stops immediately instead.
  `tip_label = "name"` relabels tips with each society’s name (instead
  of its `soc_id`) for `soc_id`-keyed input, via
  [`dp_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_societies.md),
  disambiguating with the `soc_id` in parentheses if any names collide.
  Returns the plotted `"phylo"` object invisibly, for further
  inspection, re-plotting, or saving (e.g.
  `ape::write.tree(tree, "tree.nwk")`).
- [`get_variable_coverage()`](https://jasonahodgson.github.io/dplaceR/reference/get_variable_coverage.md)
  reports, for a chosen subset of societies, how many of them have a
  genuinely coded observation for each D-PLACE variable – one row per
  variable with `n_coded`/`n_total`/`pct_coded`, sorted by decreasing
  coverage, so which variables are well populated for your specific
  societies (versus mostly empty) is visible at a glance before choosing
  which to pass to
  [`get_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_cult_distance.md)/[`get_pairwise_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cult_distance.md)/
  [`get_cultural_FST()`](https://jasonahodgson.github.io/dplaceR/reference/get_cultural_FST.md).
  Takes the same `var_id`/`category`/`type`/`search` filters as
  [`dp_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variables.md)
  to narrow which variables to report on, but – unlike those
  distance/Fst functions – defaults to reporting on every variable when
  none are given, since browsing coverage is the point. `min_pct`
  filters to variables at or above a given coverage threshold. As in
  [`get_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_cult_distance.md)
  and friends, D-PLACE’s dedicated “no data” sentinel code
  (e.g. `"B017-NA"`) is not counted as a real observation.
- [`plot_variable_map()`](https://jasonahodgson.github.io/dplaceR/reference/plot_variable_map.md)
  plots a single D-PLACE variable on a world map, one point per society,
  coloured by each society’s coded value (e.g. community marriage
  organization, `"B035"`, across a chosen set of societies) – the
  variable-aware companion to
  [`dp_map_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_map_societies.md)
  (which colours by any column you already have). Handles the details
  specific to D-PLACE’s coded data: a society’s more than one recorded
  observation is collapsed to one (as in
  [`get_society_data()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_data.md)‘s
  `format = "wide"`), D-PLACE’s missing-data sentinel code doesn’t count
  as a real observation (as in
  [`get_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_cult_distance.md)
  and friends – this excludes it from an `"Ordinal"` variable’s
  colour-scale *levels* too, not just from the plotted data, so it can
  never appear as a (nonsensical) highest-ranked category), and an
  `"Ordinal"` variable’s colour scale is ordered by the codes’ rank
  (`ord`) rather than alphabetically. `drop_na` (default `TRUE`)
  controls whether societies with no usable value for the variable are
  dropped or kept and shown as `NA`; either way, how many and why is
  reported via a warning. Returns a `ggplot` object, exactly like
  [`dp_map_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_map_societies.md).
- [`dp_map_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_map_societies.md)
  (and, through it,
  [`plot_variable_map()`](https://jasonahodgson.github.io/dplaceR/reference/plot_variable_map.md))
  now defaults to cropping the map to a padded bounding box around the
  plotted societies, rather than always showing the whole world – a
  handful of societies all in, say, Madagascar now produces a map of
  Madagascar and its surroundings, not a world map with a tiny cluster
  of points on it. Controlled by the new `zoom` argument (default
  `TRUE`); set `zoom = FALSE` to always show the whole world, as before.
  This uses a simple min/max longitude/latitude box, so it isn’t
  meaningful for a selection of societies that straddles the
  antimeridian (longitude +/-180) – pass `zoom = FALSE` and crop
  manually in that case.
- [`plot_society_time()`](https://jasonahodgson.github.io/dplaceR/reference/plot_society_time.md)
  plots societies through time, one point per society at its D-PLACE
  `main_focal_year` (the ethnographic year its coded data mainly
  reflects), with points jittered vertically by default
  (`jitter`/`jitter_seed`, reproducibly) so societies sharing a focal
  year don’t overplot – the time-axis counterpart to
  [`dp_map_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_map_societies.md),
  colouring by any column you already have via `color`.
  [`plot_variable_time()`](https://jasonahodgson.github.io/dplaceR/reference/plot_variable_time.md)
  is its variable-aware companion, the time-axis counterpart to
  [`plot_variable_map()`](https://jasonahodgson.github.io/dplaceR/reference/plot_variable_map.md):
  given a subset of societies and a single D-PLACE variable, plots each
  at its focal year coloured by its coded value for that variable,
  handling the same D-PLACE-specific details (collapsing duplicate
  observations, excluding the missing-data sentinel, ordering an
  `"Ordinal"` variable’s colour scale by rank rather than
  alphabetically). Both return a `ggplot` object, exactly like
  [`dp_map_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_map_societies.md)/[`plot_variable_map()`](https://jasonahodgson.github.io/dplaceR/reference/plot_variable_map.md).
- Breaking change: dplaceR no longer defines its own
  [`contains()`](https://tidyselect.r-lib.org/reference/starts_with.html).
  It shared a name with the tidyselect helper that dplyr and tidyr
  re-export, so whichever package was attached last won: with dplyr
  attached after dplaceR, `dp_societies(region = contains("Africa"))`
  failed with a tidyselect error that never mentioned dplaceR, and with
  dplaceR attached last, `dplyr::select(df, contains("x"))` broke
  instead. dplaceR now uses tidyselect’s own selection helpers, and
  re-exports
  [`contains()`](https://tidyselect.r-lib.org/reference/starts_with.html),
  [`starts_with()`](https://tidyselect.r-lib.org/reference/starts_with.html),
  [`ends_with()`](https://tidyselect.r-lib.org/reference/starts_with.html),
  and
  [`matches()`](https://tidyselect.r-lib.org/reference/starts_with.html)
  so they work with only dplaceR attached. Because these are the very
  same objects dplyr and tidyr export, attaching those packages in any
  order now causes no masking and no conflict. See the new
  [`?partial_matching`](https://jasonahodgson.github.io/dplaceR/reference/partial_matching.md)
  help page. What changes for existing code:
  - [`contains()`](https://tidyselect.r-lib.org/reference/starts_with.html)
    now matches literal text, not a regular expression, and has no
    `fixed` argument. Use
    [`matches()`](https://tidyselect.r-lib.org/reference/starts_with.html)
    for a regular expression – e.g. `contains("^CARNEIRO")` becomes
    `starts_with("CARNEIRO")` or `matches("^CARNEIRO")`.
    `ignore.case = TRUE` remains the default.
  - [`starts_with()`](https://tidyselect.r-lib.org/reference/starts_with.html)
    and
    [`ends_with()`](https://tidyselect.r-lib.org/reference/starts_with.html)
    are newly available, and several helpers can be combined with
    [`c()`](https://rdrr.io/r/base/c.html) (matched as OR).
  - A helper must be written directly in the call (or passed straight
    through a wrapper function’s argument); `x <- contains("Africa")` on
    its own is an error, as it is for
    [`dplyr::select()`](https://dplyr.tidyverse.org/reference/select.html).
    Only the helper functions are supported, not the rest of
    tidyselect’s selection syntax (`!`, `&`, `where()`, `all_of()`).
  - An integer vector passed by mistake to a text filter (e.g.
    `soc_id = 1:3`) is now an error, as any non-character value is.
    ‘tidyselect’ is a new (lightweight) dependency; everything it needs
    was already installed alongside ‘tibble’.
- New `dataset` argument for filtering by source dataset, since each
  D-PLACE society belongs to exactly one dataset and is coded only for
  that dataset’s own variables (plus the environmental datasets’).
  Previously the only way to restrict variables to one dataset was to
  filter `dplace_variables` on `contribution_id` by hand, and a search
  such as `category = contains("Marriage")` for Ethnographic Atlas
  societies silently selected hundreds of Standard Cross-Cultural Sample
  and Western North American Indians variables that are all empty for
  them. `dataset` takes a short dataset name (`"ea"`, `"sccs"`, …;
  case-insensitive), a full contribution ID (`"dplace-dataset-ea"`), or
  a selection helper matched against the short names, and – unlike the
  other text filters – an unrecognised name is an error listing the
  valid ones rather than a silent zero-row result. Available on:
  - [`dp_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variables.md),
    [`dp_search_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_search_variables.md),
    [`dp_topics()`](https://jasonahodgson.github.io/dplaceR/reference/dp_topics.md),
    [`dp_topic_list()`](https://jasonahodgson.github.io/dplaceR/reference/dp_topic_list.md),
    [`dp_topic_table()`](https://jasonahodgson.github.io/dplaceR/reference/dp_topic_table.md)
    (which variables);
  - [`get_society_data()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_data.md),
    [`get_variable_coverage()`](https://jasonahodgson.github.io/dplaceR/reference/get_variable_coverage.md),
    [`get_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_cult_distance.md),
    [`get_pairwise_cult_distance()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cult_distance.md),
    [`get_cultural_FST()`](https://jasonahodgson.github.io/dplaceR/reference/get_cultural_FST.md),
    [`get_pairwise_cultural_FST()`](https://jasonahodgson.github.io/dplaceR/reference/get_pairwise_cultural_FST.md),
    as a fifth variable-selection criterion alongside
    `var_id`/`category`/`type`/`search` (and sufficient on its own where
    one of them is required);
  - [`dp_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_societies.md)
    and
    [`get_society()`](https://jasonahodgson.github.io/dplaceR/reference/get_society.md)
    (which societies).
    [`get_society()`](https://jasonahodgson.github.io/dplaceR/reference/get_society.md)’s
    existing `contribution_id` argument is unchanged. In the six
    functions in the second group, `dataset` was added directly after
    `search`, so any existing call passing a later argument (e.g.
    `modal`, `missing`, `format`, `min_pct`) *by position* needs that
    argument named.
- [`dp_datasets()`](https://jasonahodgson.github.io/dplaceR/reference/dp_datasets.md)
  describes and summarises the source datasets: one row per dataset with
  its short name (as accepted by `dataset`), title, whether it is
  `"cultural"` (contributes its own societies) or `"environmental"`
  (contributes variables only), how many societies and variables it
  contributes (by variable type), how many societies its variables are
  actually coded for and which dataset(s) those societies belong to, how
  many of its societies are cross-linked to another dataset by `xd_id`,
  the range of its societies’ focal years, and its description, citation
  and DOI. `dp_datasets("ea")` (or any other form `dataset` accepts)
  returns just the row(s) asked for.
- Breaking change: D-PLACE’s missing-data code is now treated as missing
  (`NA`) consistently, everywhere. Every categorical and ordinal
  variable has a dedicated “no data” code (`code_id` ending `-NA`), used
  for roughly a quarter of all recorded categorical observations and 40%
  of ordinal ones. The functions that compute something (coverage,
  distances, Fst, plots) already excluded it, but the functions that
  return values –
  [`dp_values()`](https://jasonahodgson.github.io/dplaceR/reference/dp_values.md),
  [`dp_variable_data()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variable_data.md),
  [`get_society_data()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_data.md)
  – returned it as if it were an ordinary state, so every table needed
  cleaning by hand before use, and a table could disagree with
  [`get_variable_coverage()`](https://jasonahodgson.github.io/dplaceR/reference/get_variable_coverage.md)
  about how much data there was. The rule, now documented in one place
  at
  [`?missing_data`](https://jasonahodgson.github.io/dplaceR/reference/missing_data.md):
  - [`dp_values()`](https://jasonahodgson.github.io/dplaceR/reference/dp_values.md),
    [`dp_variable_data()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variable_data.md)
    and
    [`get_society_data()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_data.md)
    gain `missing_as_na = TRUE`. An observation recorded with the
    missing-data code keeps its row but has `NA` for `value`, `code_id`,
    `code_label` and `code_ord`; in
    [`get_society_data()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_data.md)’s
    wide format the cell is `NA`. Pass `missing_as_na = FALSE` for
    D-PLACE’s codes exactly as recorded (the previous behaviour).
  - The code is identified by its `code_id`, not its label. Most are
    labelled `"Missing data"`, but some are `"missing data"` and a few
    say something else (`"Missing for at least 1 activity"`,
    `"No sex ratio calculated"`), so cleaning by comparing labels to
    `"Missing data"` missed some.
  - [`dp_codes()`](https://jasonahodgson.github.io/dplaceR/reference/dp_codes.md)
    still lists the code, and gains a logical `is_missing` column
    flagging it.
  - In the wide format, missing-data observations are now set aside
    before duplicate observations are collapsed to the most recent, so
    one can never displace a genuine observation.
  - The computing functions behave exactly as before; internally they
    all now share one definition of the missing-data code
    (`R/utils-missing.R`). Codes that merely mention incomplete
    information (e.g. the Standard Cross-Cultural Sample’s
    `"Men, no data on women"`) are substantive states and are
    deliberately left alone.
- Breaking change: ordinal variables are now returned in a form that
  keeps their order.
  - In `get_society_data(format = "wide")`, an ordinal variable’s column
    is an ordered factor (previously character, which sorted
    alphabetically – `"16-25%"` before `"6-15%"`). Its levels are all of
    the states in D-PLACE’s codebook for the variable, from lowest to
    highest, so the scale is the same whichever societies are selected,
    and the missing-data code is never a level. `ordinal = "character"`
    restores plain text labels.
    [`?get_society_data`](https://jasonahodgson.github.io/dplaceR/reference/get_society_data.md)
    has a short section on modelling with ordered factors
    ([`as.integer()`](https://rdrr.io/r/base/integer.html) for ranks;
    polynomial contrasts in [`lm()`](https://rdrr.io/r/stats/lm.html)).
  - Long-format tables –
    [`get_society_data()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_data.md)
    (the default format) and
    [`dp_variable_data()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variable_data.md)
    – gain a `code_ord` column, the state’s position on its variable’s
    scale, since a single column holding several variables’ states can’t
    be a factor.
  - Two variables D-PLACE types as ordinal (`SCCS1756`, `SCCS1862`) have
    no coded states at all, only uncoded numbers; they are returned as
    numeric columns in the wide format, where they were previously all
    `NA`. (Eight more have a single coded state, and so a one-level
    factor: D-PLACE’s codebook lists only the states it actually uses.)
    Categorical columns are unchanged (character).
- Filters that match nothing now say so. Previously
  `dp_societies(region = "Africa")` (there is no region called exactly
  “Africa”), a misspelt language family,
  `dp_variables(type = "continuous")` (the type is `"Continuous"`), or
  `dp_variable_data("EA999")` all returned zero rows without comment.
  Now:
  - A value that matches nothing in an exact-match filter raises a
    warning naming the argument and value, with a suggestion where there
    is an obvious one: the same text in a different letter case, the
    values that contain it (with the
    [`contains()`](https://tidyselect.r-lib.org/reference/starts_with.html)
    call that would match them), or a near miss. With several values,
    only the unmatched ones are reported and the rest still filter.
    Applies to every text filter of
    [`dp_societies()`](https://jasonahodgson.github.io/dplaceR/reference/dp_societies.md),
    [`get_society()`](https://jasonahodgson.github.io/dplaceR/reference/get_society.md),
    [`dp_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variables.md)
    and
    [`dp_topics()`](https://jasonahodgson.github.io/dplaceR/reference/dp_topics.md),
    to `category` in the functions that pass it to
    [`dp_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variables.md),
    and to unknown `var_id`/`soc_id` in
    [`dp_values()`](https://jasonahodgson.github.io/dplaceR/reference/dp_values.md)
    and
    [`dp_variable_data()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variable_data.md).
  - A selection helper that matches nothing warns likewise.
  - An invalid `type` warns and lists the valid values.
  - When each filter matches something but no row satisfies them all (or
    a `name`/`search`/coordinate/year filter matches nothing), one
    warning names the filters involved. The result is still zero rows,
    not an error, and an empty result is reported once, not once per
    cause. The warnings have class `"dplaceR_no_match"`, so they can be
    silenced on their own where an empty result is expected. Functions
    that already reported unknown IDs in their own words (the distance,
    Fst, coverage and plotting functions) are unchanged and do not
    repeat the warning. (`dataset` already raised an error for an
    unknown name.)
- [`get_society_meta()`](https://jasonahodgson.github.io/dplaceR/reference/get_society_meta.md)
  can now append `lang_family`, `lang_family_id` and `xd_id`, the three
  columns of `dplace_societies` it could not previously add – so it now
  covers every society column. Language family is the one most often
  wanted alongside a distance or data table (e.g. to flag whether each
  pair of societies in a pairwise table belongs to the same family:
  `lang_family_1 == lang_family_2`), and previously had to be joined by
  hand. A metadata argument that is not `TRUE` or `FALSE` is now a clear
  error naming the argument.
- Fixed
  [`get_variable_coverage()`](https://jasonahodgson.github.io/dplaceR/reference/get_variable_coverage.md)
  mishandling a data frame/tibble passed as `var_id` (e.g. a
  [`dp_variables()`](https://jasonahodgson.github.io/dplaceR/reference/dp_variables.md)
  result). Unlike the other functions it never extracted the `var_id`
  column, so although the right rows came back, they were preceded by a
  very long, misleading “Variable ID(s) not found, dropped” warning
  listing the entire contents of the tibble. It now uses the column
  automatically, like `soc_id` and like every other function with a
  `var_id` argument.
