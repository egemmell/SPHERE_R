# SPHERE (R)

**SPHERE** (Simulated Population Health Estimates from Road-transport
Exposures) is a person-level health impact assessment (HIA) pipeline for
traffic-related air pollution (PM2.5, NO2, BC) in the San Francisco Bay Area.
This repository, `breathe-hia`, is the R implementation; the Python
implementation is `BREATHE_PY_PROJECT`. The two use the same inputs, settings
and output layout.

The pipeline is scenario-agnostic: nothing project-specific is coded in the
scripts. A project's scenarios and pollutant sources come from its exposure
folders (recorded in the prep folder's `manifest.csv`), and what to analyse
(comparisons, sources, health outcome runs) is set in
`config/projects/<project>.R`.

## Setup

Open `breathe-hia.Rproj` in RStudio, or `cd` to this folder before running
`Rscript`. All scripts are run from the repository root, and every script
starts with `source("config.R")`, which also sources the functions in `R/`.

## Where the data live

`data/` and `results/` are not in git (see `.gitignore`); the folders are kept
with `.gitkeep`. Raw inputs go in `data/raw/` (listed under
[Raw inputs](#raw-inputs)); the scripts write to `data/processed/` and
`results/`. The cleaned outcome files and `all_baseline_outcomes.csv` have
fixed names and are overwritten by the last run; prep and results folders have
timestamps, so they never collide.

## Repository layout

```
breathe-hia/
├── config.R                    # shared settings: study area, geography, RRs, labels, paths
├── config/projects/
│   └── port_elec.R             # one file per project: scenarios, comparisons, sources, runs
├── R/                          # functions only, sourced by config.R
│   ├── geo.R                   # census geography, California county centroids / neighbours
│   └── outcomes.R              # check_outcome(), impute_nearest(), ci_from_se()
├── app/                        # Shiny app: shiny::runApp("app") (see app/README.md)
├── scripts/
│   ├── 00_geography/           # prepare_sfba_blocks.R (boundary GeoPackage, run once)
│   ├── 01_population/          # prepare_pop_0_17_SEER.R (ALRI denominator)
│   ├── 02_baseline_outcomes/   # 8 cleaning scripts + combine_baseline_outcomes.R
│   ├── 03_exposure/            # prepare_exposure_population.R
│   ├── 04_hia/                 # hia_person.R (baseline burden + scenario impact)
│   └── tools/                  # compare_hia_runs.R (compare two result sets),
│                               # check_chis_imputation.R, check_ihd_imputation.R
├── data/                       # NOT in git
│   ├── raw/
│   │   ├── baseline_health_outcomes/
│   │   ├── census_boundaries/tiger_line_shapefiles/2019/
│   │   ├── exposure_data/<project>/<scenario>/*_concentrations.parquet
│   │   ├── population_data/
│   │   └── simulated_population/
│   └── processed/
└── results/                    # NOT in git
```

## Run order

| Step | Script | Writes |
|---|---|---|
| 0 | `scripts/00_geography/prepare_sfba_blocks.R` (once) | `tl_2019_06_sfbablock10.gpkg` |
| 1 | `scripts/01_population/prepare_pop_0_17_SEER.R` | `data/raw/population_data/pop_0_17_sex_race_county_2019.csv` |
| 2 | `scripts/02_baseline_outcomes/clean_*.R` (any order, after step 1) | one file per outcome in `data/processed/` (below) |
| 3 | `scripts/02_baseline_outcomes/combine_baseline_outcomes.R` | `data/processed/all_baseline_outcomes.csv` |
| 4 | `Rscript scripts/03_exposure/prepare_exposure_population.R port_elec` | `data/processed/port_elec/prep_<timestamp>/` |
| 5 | `Rscript scripts/04_hia/hia_person.R port_elec [prep folder]` | `results/port_elec/hia_<geo>_<timestamp>/` |

Steps 0–3 are shared by all projects; steps 4–5 are run per project. Step 5
uses the newest complete `prep_*` folder unless one is named, e.g.
`Rscript scripts/04_hia/hia_person.R port_elec prep_20261130_124700`.

The first time the IHD or CHIS script needs California county centroids (for
nearest-county imputation), they are built from the California tract file
downloaded in step 0 and saved as
`data/raw/census_boundaries/ca_county_centroids_2019.csv`.

### Baseline outcome cleaning scripts (step 2)

| Script | Outcome | Geography | Writes (`data/processed/`) |
|---|---|---|---|
| `clean_ac_mortality_tract_USALEEP.R` | All-cause mortality | tract | `ac_mortality_ct_tract_2020_USALEEP.csv` |
| `clean_ac_mortality_county_IHME.R` | All-cause mortality | county | `ac_mortality_county_2019_IHME.csv` |
| `clean_lcan_mortality_county_IHME.R` | Lung cancer mortality | county + state | `lcan_mortality_county_2019_IHME.csv` |
| `clean_ihd_mortality_CDC.R` | Ischemic heart disease mortality | county + state | `ihd_mortality_county_state_2019_CDC.csv` |
| `clean_asthma_prevalence_CHIS.R` | Current asthma prevalence, children and adults | county + state | `child_current_asthma_state_county_2021_2022_CHIS.csv`, `adult_current_asthma_state_county_2021_2022_CHIS.csv` |
| `clean_adult_asthma_prevalence_CDCPlaces.R` | Current asthma prevalence, adults | tract + county | `adult_current_asthma_ctract_county_2019_CDCPlaces.csv` |
| `clean_alri_county_HCAI.R` | Acute lower respiratory infection, children | county | `alri_county_2019_HCAI.csv` |
| `clean_asthma_incidence_GBD.R` | Asthma incidence, children and adults | state | `asthma_incidence_2019_IHMEGBD.csv` |

Each script checks its output with `check_outcome()` (`R/outcomes.R`) before
writing; `combine_baseline_outcomes.R` checks every file again and the
combined data.

## Where settings live

| Setting | Where |
|---|---|
| Analysis geography (`analysis_geo`: tract, block group or block) | `config.R` |
| Relative risks (`rr_table`), which RR each pollutant uses (`rr_keys`) | `config.R` |
| Counterfactual concentrations for burden analyses (`counterfactuals`) | `config.R` |
| Minimum age per outcome for adult-derived RRs (`outcome_min_age`) | `config.R` |
| Pollutant and outcome labels (`pollutant_labels`, `outcome_labels`) | `config.R` |
| Neighbours used for imputation (`impute_k_neighbours`) | `config.R` |
| Scenarios, pollutant column names, source and scenario labels | `config/projects/<project>.R` |
| Comparisons to run (`comparisons`) and sources (`hia_sources`) | `config/projects/<project>.R` |
| Health outcome runs (`run_specs`) | `config/projects/<project>.R` |
| Monte Carlo draws (`n_sim`), seed, imputed-rate draw sharing | `hia_person.R` (top) |
| Age bands of each baseline-rate source (`age_lookups`) | `hia_person.R` |

Settings left out of a project file use `project_defaults` in `config.R`;
`load_project()` stops if a project file has a setting not in
`project_defaults`. To check a project's resolved settings:

```r
source("config.R"); str(load_project("port_elec"))
```

### Health outcome runs

Each entry in `run_specs` is one health outcome definition:

| Field | Meaning |
|---|---|
| `run_id` | unique ID; it also seeds the Monte Carlo draws, so renaming a run changes its results slightly |
| `otcm_nm` | outcome, as in `all_baseline_outcomes.csv` and `rr_table` |
| `rate_source` | baseline-rate data source (`source` in `all_baseline_outcomes.csv`) |
| `geolevl` | geography of the baseline rates: tract, county or state |
| `age_lookup_key` | age bands of the rate source (`age_lookups` in `hia_person.R`) |
| `strata` | empty for age only, or `sex_grp` and/or `race_grp` |
| `q_flags` | baseline-rate cells used: 0 reliable, 1 imputed, 2 unstable |
| `label` | description written to the outputs |

Runs whose outcome has no relative risk in `rr_table` are skipped with a
warning. To switch a run off, comment out all lines of its entry


## How the HIA works (step 5)

Every analysis is a comparison, reference → test, for one pollutant source:

- **Baseline burden:** reference `counterfactual`, test = a source/scenario. The
  result is the number of cases attributable to the test concentrations above the 
  counterfactual (how many cases are contributed by a given source under a given scenario). 
- **Scenario impact:** reference and test are both scenarios. The result is
  the change in attributable cases, test − reference; negative means fewer
  cases under the test (a benefit).

For each person, the attributable fraction `1 − exp(−β × Δx)` is calculated
from their own exposure change and multiplied by the baseline rate of their
population cell (analysis geography × age band × any strata).

- **Minimum age:** for outcomes in `outcome_min_age` (mortality outcomes whose
  RRs are derived from adult-only studies), below the minimum age are excluded. 
  A rate band that spans the minimum is applied only to people at or above it.
- **Missing rates:** people whose cell has no usable rate (its `q_flag` is not
  in the run's `q_flags`) are excluded and counted in the outputs.
- **Race fallback:** in race-stratified runs, people with no matching race
  category ("Other", or missing) get the Total (all races) rate.
- **Uncertainty:** Monte Carlo draws of the relative risk and of the baseline
  rates (lognormal, from their 95% CIs) give medians and 95% uncertainty
  intervals. Draws are seeded from `seed` and `run_id`, so a run gives the same
  results each time.

## Outputs

`results/<project>/hia_<analysis_geo>_<timestamp>/`:

| File | Contents |
|---|---|
| `<reference>_vs_<test>/<source>/by_geo.csv` | results by analysis geography |
| `.../by_tract.csv`, `.../by_county.csv` | the same, summed to tracts (block-group and block runs) and counties |
| `.../totals.csv` | study-area totals, with exact 95% uncertainty intervals |
| `.../cells_long.csv` | population cells: analysed residents (`P`) by age band and strata (not for block runs) |
| `totals_all.csv` | every comparison × source × run × pollutant in one table |
| `hia_config.rds` | the settings used for the run |

Results columns: `P` (analysed residents), `y_central` with `y_lower` /
`y_upper` (attributable cases, or the change in them), `rate_per_100k`,
`pct_of_cases` (burden) or `pct_change_attrib` and `prob_decrease` (impact).

Every row also records the settings that produced it: the comparison and
source, `run_id`, `run_label`, `otcm_nm`, `rate_source` and `geolevl` (the
baseline rates), `strata_used`, `pollutant`, `rr_key` (the `rr_table` row
used), `counterfactual` (burden only), `q_flags`, `min_age` (NA = no age
restriction), `n_sim` and `analysis_geo`.

## Comparing two result sets

`scripts/tools/compare_hia_runs.R` compares any two HIA result folders, for
example two methods or two versions of the inputs, including outputs from the
legacy scripts. Set `run_a` and `run_b` at the top of the script. It writes
setting, config and relative-risk differences, totals and geography
comparisons and plots to `results/<project>/sensitivity/<A>_vs_<B>_<timestamp>/`.

`check_chis_imputation.R` and `check_ihd_imputation.R` test the
nearest-county imputation (leave-one-out and SFBA totals).

## Interactive app

`app/` is a Shiny app for exploring the inputs and results:

- **Health outcomes at baseline:** map and table of the combined baseline
  rates (step 3), by outcome, source, age, sex and race.
- **Results map:** attributable burden, or the change between two scenarios,
  from `hia_person.R` (step 5), for any project, comparison, source, outcome
  run and pollutant.

From the repo root:

```r
shiny::runApp("app")
```

Each map has a title stating the outcome, pollutant, source, scenario(s) and
strata shown. Scenario and source names come from `scenario_labels` and
`source_labels` in each project file; pollutant and outcome names from
`pollutant_labels` and `outcome_labels` in `config.R`. See
[`app/README.md`](app/README.md) for the tabs, settings and how to add one.

## Raw inputs

Not in git. Place these in `data/raw/` (names as set at the top of each script):

**Baseline health outcomes** (`data/raw/baseline_health_outcomes/`)
- `BenMAP_Ready_USALEEP_AllCauseRates_2020.csv`: USALEEP all-cause, tract
- `IHME_USA_COD_COUNTY_RACE_ETHN_2000_2019_MX_2019_ALL_BOTH_Y2023M06D12.CSV`: IHME all-cause, county
- `IHME_USA_LUNG_CANCER_COUNTY_RACE_ETHNICITY_2000_2019_MX_2019_{BOTH,FEMALE,MALE}_Y2025M06D15.csv`: IHME lung cancer
- CDC WONDER IHD exports (Underlying Cause of Death 1999–2020, 2019, ICD-10
  I20–I25, Ten-Year Age Groups, Show Suppressed and Show Zero Values on).
  County files must cover **all California counties** (States: California, no
  county selection), so suppressed counties can be imputed from their nearest
  neighbours; the script stops otherwise.

  | File | Group By ("Age" = Ten-Year Age Groups) |
  |---|---|
  | `ihd_mortality_state_2019_CDC_age.csv` | State; Age |
  | `ihd_mortality_state_2019_CDC_age_sex.csv` | State; Age; Sex |
  | `ihd_mortality_state_2019_CDC_age_hisp.csv` | State; Age; Hispanic Origin |
  | `ihd_mortality_state_2019_CDC_age_sex_hisp.csv` | State; Age; Sex; Hispanic Origin |
  | `ihd_mortality_state_2019_CDC_age_race_hisp.csv` | State; Age; Race; Hispanic Origin |
  | `ihd_mortality_state_2019_CDC_age_sex_race.csv` | State; Age; Sex; Race; Hispanic Origin |
  | `ihd_mortality_county_2019_CDC_age.csv` | County; Age |
  | `ihd_mortality_county_2019_CDC_age_sex.csv` | County; Age; Sex |
  | `ihd_mortality_county_2019_CDC_age_hisp.csv` | County; Age; Hispanic Origin |
  | `ihd_mortality_county_2019_CDC_age_sex_hisp.csv` | County; Age; Sex; Hispanic Origin |
  | `ihd_mortality_county_2019_CDC_age_sex_race_hisp.csv` | County; Age; Sex; Race; Hispanic Origin, plus the both-sexes rows (County; Age; Race; Hispanic Origin) |

  Files without Sex give both-sexes rates. The county race file was too large
  to export in one piece: it was exported for Female, Male and both sexes
  separately and the three combined into one file. A separate county
  `..._age_race_hisp.csv` is not used, since its rows are already in that file
  (listing both stops the script with a duplicate-strata error). The files are
  listed, with the race groups each supplies, in `files` at the top of
  `clean_ihd_mortality_CDC.R`.

- `ALRI_2019_CS3044.csv`: HCAI custom request CS3044 (restricted)
- `IHME_GBD_2019_asthma.csv`: GBD asthma incidence (Incidence, Rate, California)
- CHIS current asthma prevalence (CA Health and Human Services Open Data
  Portal): file name set as `chis_raw_file` in the CHIS script. If missing,
  the script downloads it once (CKAN API) and saves it there.
- CDC PLACES 2021 release, current asthma (adults): tract file in the "GIS
  Friendly Format" and county file "Local Data for Better Health"; file names
  set as `places_raw_files` in the PLACES script. If missing, the script
  downloads them once (Socrata API) and saves them there.

**Population** (`data/raw/population_data/`, `data/raw/simulated_population/`)
- `ca.1990_2024.singleages.through89.90plus.txt`: SEER county population, single ages
- `sfbay-tr_capacity_1_5-20230608_activitysim_data_persons.csv`: ActivitySim persons

**Exposure** (`data/raw/exposure_data/<project>/<scenario>/`)
- IMPACTS `<source>_concentrations.parquet` files, one folder per scenario
  (`baseline`, `BF-06EP`, ...)

**Census boundaries** (`data/raw/census_boundaries/tiger_line_shapefiles/2019/`)
- Nothing to add by hand. `prepare_sfba_blocks.R` downloads the TIGER/Line 2019
  California block, block-group and tract files (once; the zips are kept in
  this folder; counties are built from tracts) and writes `tl_2019_06_sfbablock10.gpkg`
  with the layers `blocks`, `block_groups`, `tracts`, `counties` and their
  water-erased `*_map` versions. Alternatively set `geo_source <- "tigris"` in
  `config.R` to skip this script and download boundaries on first use.

## Adding a project

1. Put its exposure files in `data/raw/exposure_data/<project>/<scenario>/`.
2. Copy `config/projects/port_elec.R` to `config/projects/<project>.R` and set
   its scenarios, comparisons, sources, runs and labels (`scenario_labels`,
   `source_labels`, used by the app and in plots).
3. Run steps 4 and 5 with `<project>` as the argument.

## Conventions

- **Geography:** 2010-census definitions throughout (TIGER/Line 2019). Persons
  are assigned to land blocks; block groups and tracts are GEOID prefixes.
  Baseline rates keep their own geography (tract, county or state) and are
  attached by GEOID prefix. Tract-level rates may include water-only tracts
  (codes 99xxxx); no one lives there, so they are never used.
- **Units:** baseline rates are per person (or per person-year); `mx_name` is
  one of `mx_names` in `config.R` ("deaths per person-year", "cases per
  person-year", "prevalence"). Aggregate age rows ("All ages",
  "Age-standardized") are removed in the cleaning scripts.
- **Race/ethnicity:** IHME categories, labels in `race_labels` (`config.R`):
  Hispanic (any race) plus non-Hispanic White, Black, American Indian /
  Alaskan Native and Asian / Pacific Islander. Persons with no matching
  category ("Other") get the Total rate in race-stratified runs.
- **`q_flag`:** 0 reliable; 1 includes imputed (suppressed) values, see
  [Suppressed rates](#suppressed-rates); 2 unstable (fewer than 20 deaths or
  visits, or flagged unstable by CHIS), observed rate kept; 3 no estimate.
  Each run in `run_specs` lists the `q_flag` values it uses.

## Suppressed rates

Only suppressed values are imputed; estimates flagged as unstable are kept as
published.

| Source | Suppression | Imputed value | Uncertainty |
|---|---|---|---|
| CDC WONDER IHD | counts of 1–9 | pooled rate (total deaths / total population) of the 3 nearest California counties by centroid distance with an observed count in the same age × sex × race × Hispanic origin stratum; else the California rate, same stratum; else (and for suppressed state cells) the 1–9 midpoint. The imputed count (rate × population) is limited to 1–9 | variance (SE of the pooled rate × population)², with the pooled rate's Poisson SE = √(total deaths) / total population; uniform 1–9 variance for the midpoint |
| CHIS asthma prevalence | relative SE ≥ 0.5 | mean of the 3 nearest counties' published estimates (reliable or unstable), same age group; else the California estimate; with neither, `q_flag` 3 | relative SE 0.5 (the suppression threshold) |
| HCAI ALRI | counts of 1–10 ("<11") | 5.36, the mean of a Poisson(5.5) count limited to 1–10 (5.5 = midpoint of 1–10) | variance 4.49 (of that distribution) |
| IHME (all-cause, lung cancer) | small groups left blank | none: `q_flag` 3 (race-stratified runs fall back to the Total rate) | — |

