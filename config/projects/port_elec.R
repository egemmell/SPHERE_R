# config/projects/port_elec.R
# Project settings for prepare_exposure_population.R and hia_person.R.
# The last expression must be a list. Anything left out uses the defaults in config.R.

list(
  # ---- Prep --------------------------------------------------------------
  scenarios      = NULL,         # NULL = every scenario folder (baseline, BF-06EP, ...)
  grid_scenario  = "baseline",
  pollutant_cols = c(PM25 = "TotalPM25", NO2 = "NO2", BC = "BC"),
  source_labels  = c(PortRelated = "Port", NonPort = "Non-port",
                     Unknown_gateway = "Unknown gateway"),
  scenario_labels = c(baseline  = "2018 baseline",   # used for plots and mapping,
                      "BF-1EP"  = "2050 baseline",   # never in file names
                      "HF-1EP"  = "High fuel price",
                      "BF-06EP" = "Low electricity price"),

  # ---- HIA ---------------------------------------------------------------
  # One row per comparison. reference = "counterfactual" gives a baseline burden
  # analysis of the test scenario; otherwise delta = test - reference.
  comparisons = data.frame(
    reference = c("counterfactual", "baseline", "BF-1EP", "BF-1EP"),
    test      = c("baseline",       "BF-1EP",   "HF-1EP", "BF-06EP")
  ),
  hia_sources = c("PortRelated", "NonPort", "Passenger"),  # NULL = every source in the manifest

  # Health outcome runs: one list() per run. Every run that the cleaned outcome
  # files support is listed; the ones in use are not commented out. To add or
  # drop a run, comment or uncomment all lines of its list() (RStudio:
  # select them, then Ctrl/Cmd + Shift + C). Every entry ends with a comma; the
  # NULL at the end keeps that valid whichever runs are commented out.
  #
  #   run_id          unique ID. It also seeds the Monte Carlo draws (with the
  #                   RR key), so renaming a run changes its results slightly.
  #   otcm_nm         outcome, as in all_baseline_outcomes.csv and rr_table (config.R)
  #   rate_source     baseline-rate data source (`source` in all_baseline_outcomes.csv)
  #   geolevl         geography of the baseline rates: "tract", "county" or "state"
  #   age_lookup_key  age bands of the rate source (age_lookups in hia_person.R)
  #   strata          character(0) = age only; or "sex_grp" and/or "race_grp"
  #   q_flags         baseline-rate cells used: 0 reliable, 1 imputed, 2 unstable
  #   label           description in outputs
  run_specs = list(
    # ---- All-cause mortality (RRs: PM2.5, NO2, BC)
    # USALEEP tract rates by age; both sexes, all races (USALEEP has no sex or race detail).
    list(run_id = "run_01", otcm_nm = "All-cause mortality", rate_source = "USALEEP",
         geolevl = "tract", age_lookup_key = "USALEEP", strata = character(0), q_flags = 0L,
         label = "All-cause mortality | USALEEP | tract | age"),
    # IHME county rates by 5-year age; both sexes, all races.
    list(run_id = "run_02", otcm_nm = "All-cause mortality", rate_source = "IHME",
         geolevl = "county", age_lookup_key = "IHME", strata = character(0), q_flags = 0L,
         label = "All-cause mortality | IHME | county | age"),
    # IHME county rates by age x race/ethnicity (IHME has no sex detail for all-cause). Persons of
    # other races, or with no rate for their group, get the Total rate.
    # list(run_id = "run_02_race", otcm_nm = "All-cause mortality", rate_source = "IHME",
    #      geolevl = "county", age_lookup_key = "IHME", strata = "race_grp", q_flags = 0L,
    #      label = "All-cause mortality | IHME | county | age + race"),

    # ---- Ischemic heart disease mortality (RRs: PM2.5, NO2, BC). CDC WONDER; suppressed cells
    # imputed (q_flag 1)
    # County rates by age; incl. imputed + unstable cells.
    list(run_id = "run_14s", otcm_nm = "Ischemic heart disease mortality", rate_source = "CDC Wonder",
         geolevl = "county", age_lookup_key = "CDC Wonder", strata = character(0), q_flags = 0:2,
         label = "IHD | CDC Wonder | county | age | incl. imputed + unstable"),
    # County rates by age x sex; incl. imputed + unstable cells. Stratified cells are small, so
    # more of them are imputed or unstable.
    # list(run_id = "run_14s_sex", otcm_nm = "Ischemic heart disease mortality", rate_source = "CDC Wonder",
    #      geolevl = "county", age_lookup_key = "CDC Wonder", strata = "sex_grp", q_flags = 0:2,
    #      label = "IHD | CDC Wonder | county | age + sex | incl. imputed + unstable"),
    # County rates by age x race; incl. imputed + unstable cells. Stratified cells are small, so
    # more of them are imputed or unstable. Persons of other races, or with no rate for their
    # group, get the Total rate.
    # list(run_id = "run_14s_race", otcm_nm = "Ischemic heart disease mortality", rate_source = "CDC Wonder",
    #      geolevl = "county", age_lookup_key = "CDC Wonder", strata = "race_grp", q_flags = 0:2,
    #      label = "IHD | CDC Wonder | county | age + race | incl. imputed + unstable"),
    # County rates by age x sex x race; incl. imputed + unstable cells. Stratified cells are
    # small, so more of them are imputed or unstable. Persons of other races, or with no rate for
    # their group, get the Total rate.
    # list(run_id = "run_14s_sexrace", otcm_nm = "Ischemic heart disease mortality", rate_source = "CDC Wonder",
    #      geolevl = "county", age_lookup_key = "CDC Wonder", strata = c("sex_grp", "race_grp"), q_flags = 0:2,
    #      label = "IHD | CDC Wonder | county | age + sex + race | incl. imputed + unstable"),
    # California rates by age, applied to all SFBA residents; incl. imputed + unstable cells.
    # list(run_id = "run_14s_st", otcm_nm = "Ischemic heart disease mortality", rate_source = "CDC Wonder",
    #      geolevl = "state", age_lookup_key = "CDC Wonder", strata = character(0), q_flags = 0:2,
    #      label = "IHD | CDC Wonder | state | age | incl. imputed + unstable"),
    # California rates by age x sex, applied to all SFBA residents; incl. imputed + unstable
    # cells. Stratified cells are small, so more of them are imputed or unstable.
    # list(run_id = "run_14s_st_sex", otcm_nm = "Ischemic heart disease mortality", rate_source = "CDC Wonder",
    #      geolevl = "state", age_lookup_key = "CDC Wonder", strata = "sex_grp", q_flags = 0:2,
    #      label = "IHD | CDC Wonder | state | age + sex | incl. imputed + unstable"),
    # California rates by age x race, applied to all SFBA residents; incl. imputed + unstable
    # cells. Stratified cells are small, so more of them are imputed or unstable. Persons of other
    # races, or with no rate for their group, get the Total rate.
    # list(run_id = "run_14s_st_race", otcm_nm = "Ischemic heart disease mortality", rate_source = "CDC Wonder",
    #      geolevl = "state", age_lookup_key = "CDC Wonder", strata = "race_grp", q_flags = 0:2,
    #      label = "IHD | CDC Wonder | state | age + race | incl. imputed + unstable"),
    # California rates by age x sex x race, applied to all SFBA residents; incl. imputed +
    # unstable cells. Stratified cells are small, so more of them are imputed or unstable. Persons
    # of other races, or with no rate for their group, get the Total rate.
    # list(run_id = "run_14s_st_sexrace", otcm_nm = "Ischemic heart disease mortality", rate_source = "CDC Wonder",
    #      geolevl = "state", age_lookup_key = "CDC Wonder", strata = c("sex_grp", "race_grp"), q_flags = 0:2,
    #      label = "IHD | CDC Wonder | state | age + sex + race | incl. imputed + unstable"),

    # ---- Lung cancer mortality (RRs: PM2.5, NO2, BC). IHME
    # County rates by age.
    list(run_id = "run_18", otcm_nm = "Lung cancer mortality", rate_source = "IHME",
         geolevl = "county", age_lookup_key = "IHME", strata = character(0), q_flags = 0L,
         label = "Lung cancer | IHME | county | age"),
    # County rates by age x sex.
    # list(run_id = "run_18_sex", otcm_nm = "Lung cancer mortality", rate_source = "IHME",
    #      geolevl = "county", age_lookup_key = "IHME", strata = "sex_grp", q_flags = 0L,
    #      label = "Lung cancer | IHME | county | age + sex"),
    # County rates by age x race. IHME has no AIAN rates for Marin and Napa counties. Persons of
    # other races, or with no rate for their group, get the Total rate.
    # list(run_id = "run_18_race", otcm_nm = "Lung cancer mortality", rate_source = "IHME",
    #      geolevl = "county", age_lookup_key = "IHME", strata = "race_grp", q_flags = 0L,
    #      label = "Lung cancer | IHME | county | age + race"),
    # County rates by age x sex x race. IHME has no AIAN rates for Marin and Napa counties.
    # Persons of other races, or with no rate for their group, get the Total rate.
    # list(run_id = "run_18_sexrace", otcm_nm = "Lung cancer mortality", rate_source = "IHME",
    #      geolevl = "county", age_lookup_key = "IHME", strata = c("sex_grp", "race_grp"), q_flags = 0L,
    #      label = "Lung cancer | IHME | county | age + sex + race"),
    # California rates by age, applied to all SFBA residents.
    # list(run_id = "run_18_st", otcm_nm = "Lung cancer mortality", rate_source = "IHME",
    #      geolevl = "state", age_lookup_key = "IHME", strata = character(0), q_flags = 0L,
    #      label = "Lung cancer | IHME | state | age"),
    # California rates by age x sex, applied to all SFBA residents.
    # list(run_id = "run_18_st_sex", otcm_nm = "Lung cancer mortality", rate_source = "IHME",
    #      geolevl = "state", age_lookup_key = "IHME", strata = "sex_grp", q_flags = 0L,
    #      label = "Lung cancer | IHME | state | age + sex"),
    # California rates by age x race, applied to all SFBA residents. Persons of other races, or
    # with no rate for their group, get the Total rate.
    # list(run_id = "run_18_st_race", otcm_nm = "Lung cancer mortality", rate_source = "IHME",
    #      geolevl = "state", age_lookup_key = "IHME", strata = "race_grp", q_flags = 0L,
    #      label = "Lung cancer | IHME | state | age + race"),
    # California rates by age x sex x race, applied to all SFBA residents. Persons of other races,
    # or with no rate for their group, get the Total rate.
    # list(run_id = "run_18_st_sexrace", otcm_nm = "Lung cancer mortality", rate_source = "IHME",
    #      geolevl = "state", age_lookup_key = "IHME", strata = c("sex_grp", "race_grp"), q_flags = 0L,
    #      label = "Lung cancer | IHME | state | age + sex + race"),

    # ---- Current asthma prevalence, children (RRs: NO2, BC). CHIS 2021-2022, both sexes, all
    # races
    # County prevalence, ages 0-17 as one group; incl. imputed + unstable estimates.
    list(run_id = "run_11s2", otcm_nm = "Current asthma prevalence (children)", rate_source = "CHIS",
         geolevl = "county", age_lookup_key = "CHIS_child_aggregate", strata = character(0), q_flags = 0:2,
         label = "Child asthma | CHIS | county | 0-17 | incl. imputed + unstable"),
    # County prevalence for ages 0-4 and 5-17 separately; incl. imputed + unstable (more cells
    # suppressed than 0-17).
    # list(run_id = "run_11s2_gran", otcm_nm = "Current asthma prevalence (children)", rate_source = "CHIS",
    #      geolevl = "county", age_lookup_key = "CHIS_child_granular", strata = character(0), q_flags = 0:2,
    #      label = "Child asthma | CHIS | county | 0-4, 5-17 | incl. imputed + unstable"),
    # California prevalence, ages 0-17, applied to all SFBA children.
    # list(run_id = "run_11s2_st", otcm_nm = "Current asthma prevalence (children)", rate_source = "CHIS",
    #      geolevl = "state", age_lookup_key = "CHIS_child_aggregate", strata = character(0), q_flags = 0:2,
    #      label = "Child asthma | CHIS | state | 0-17"),
    # California prevalence for ages 0-4 and 5-17, applied to all SFBA children.
    # list(run_id = "run_11s2_st_gran", otcm_nm = "Current asthma prevalence (children)", rate_source = "CHIS",
    #      geolevl = "state", age_lookup_key = "CHIS_child_granular", strata = character(0), q_flags = 0:2,
    #      label = "Child asthma | CHIS | state | 0-4, 5-17"),

    # ---- Acute lower respiratory infection, children (RRs: NO2, BC). HCAI ED visits +
    # hospitalizations, ages 0-17
    # County rates by age (one age group, 0-17).
    list(run_id = "run_22", otcm_nm = "Acute lower respiratory infection (children)", rate_source = "HCAi",
         geolevl = "county", age_lookup_key = "HCAi", strata = character(0), q_flags = 0L,
         label = "ALRI | HCAi | county | 0-17"),
    # County rates by age x sex (one age group, 0-17). Reliable cells only (q_flag 0); stratified
    # cells are more often suppressed (<11) or small.
    # list(run_id = "run_22_sex", otcm_nm = "Acute lower respiratory infection (children)", rate_source = "HCAi",
    #      geolevl = "county", age_lookup_key = "HCAi", strata = "sex_grp", q_flags = 0L,
    #      label = "ALRI | HCAi | county | 0-17 | sex"),
    # County rates by age x race (one age group, 0-17). Reliable cells only (q_flag 0); stratified
    # cells are more often suppressed (<11) or small. HCAI has no AIAN group. Persons of other
    # races, or with no rate for their group, get the Total rate.
    # list(run_id = "run_22_race", otcm_nm = "Acute lower respiratory infection (children)", rate_source = "HCAi",
    #      geolevl = "county", age_lookup_key = "HCAi", strata = "race_grp", q_flags = 0L,
    #      label = "ALRI | HCAi | county | 0-17 | race"),
    # County rates by age x sex x race (one age group, 0-17). Reliable cells only (q_flag 0);
    # stratified cells are more often suppressed (<11) or small. HCAI has no AIAN group. Persons
    # of other races, or with no rate for their group, get the Total rate.
    # list(run_id = "run_22_sexrace", otcm_nm = "Acute lower respiratory infection (children)", rate_source = "HCAi",
    #      geolevl = "county", age_lookup_key = "HCAi", strata = c("sex_grp", "race_grp"), q_flags = 0L,
    #      label = "ALRI | HCAi | county | 0-17 | sex + race"),

    # ---- Asthma incidence (RRs: children PM2.5, NO2, BC; adults NO2). IHME GBD 2019, California,
    # all races
    # Children 0-17: California rates by GBD age band, both sexes.
    list(run_id = "run_24", otcm_nm = "Asthma incidence (children)", rate_source = "IHMEGBD",
         geolevl = "state", age_lookup_key = "IHMEGBDc", strata = character(0), q_flags = 0L,
         label = "Child asthma incidence | IHMEGBD | state | age"),
    # Children 0-17: California rates by age x sex.
    # list(run_id = "run_24_sex", otcm_nm = "Asthma incidence (children)", rate_source = "IHMEGBD",
    #      geolevl = "state", age_lookup_key = "IHMEGBDc", strata = "sex_grp", q_flags = 0L,
    #      label = "Child asthma incidence | IHMEGBD | state | age + sex"),
    # Adults 18+: California rates by GBD age band, both sexes.
    list(run_id = "run_25", otcm_nm = "Asthma incidence (adults)", rate_source = "IHMEGBD",
         geolevl = "state", age_lookup_key = "IHMEGBDa", strata = character(0), q_flags = 0L,
         label = "Adult asthma incidence | IHMEGBD | state | age"),
    # Adults 18+: California rates by age x sex.
    # list(run_id = "run_25_sex", otcm_nm = "Asthma incidence (adults)", rate_source = "IHMEGBD",
    #      geolevl = "state", age_lookup_key = "IHMEGBDa", strata = "sex_grp", q_flags = 0L,
    #      label = "Adult asthma incidence | IHMEGBD | state | age + sex"),

    # ---- Current asthma prevalence, adults. NO RELATIVE RISK in rr_table yet: add one to config
    # before enabling these (otherwise they are skipped)
    # CHIS county prevalence, ages 18+ as one group; incl. imputed + unstable.
    # list(run_id = "run_adprev_chis", otcm_nm = "Current asthma prevalence (adults)", rate_source = "CHIS",
    #      geolevl = "county", age_lookup_key = "CHIS_adult_aggregate", strata = character(0), q_flags = 0:2,
    #      label = "Adult asthma | CHIS | county | 18+ | incl. imputed + unstable"),
    # CHIS county prevalence for ages 18-64 and 65+ separately; incl. imputed + unstable.
    # list(run_id = "run_adprev_chis_gran", otcm_nm = "Current asthma prevalence (adults)", rate_source = "CHIS",
    #      geolevl = "county", age_lookup_key = "CHIS_adult_granular", strata = character(0), q_flags = 0:2,
    #      label = "Adult asthma | CHIS | county | 18-64, 65+ | incl. imputed + unstable"),
    # CHIS California prevalence, ages 18+, applied to all SFBA adults.
    # list(run_id = "run_adprev_chis_st", otcm_nm = "Current asthma prevalence (adults)", rate_source = "CHIS",
    #      geolevl = "state", age_lookup_key = "CHIS_adult_aggregate", strata = character(0), q_flags = 0:2,
    #      label = "Adult asthma | CHIS | state | 18+"),
    # CDC PLACES model-based tract prevalence, ages 18+ (crude).
    # list(run_id = "run_adprev_places", otcm_nm = "Current asthma prevalence (adults)", rate_source = "CDC Places",
    #      geolevl = "tract", age_lookup_key = "CDC Places", strata = character(0), q_flags = 0L,
    #      label = "Adult asthma | CDC Places | tract | 18+"),
    # CDC PLACES county prevalence, ages 18+ (crude).
    # list(run_id = "run_adprev_places_cty", otcm_nm = "Current asthma prevalence (adults)", rate_source = "CDC Places",
    #      geolevl = "county", age_lookup_key = "CDC Places", strata = character(0), q_flags = 0L,
    #      label = "Adult asthma | CDC Places | county | 18+"),

    NULL   # keep: lets every run above end with a comma
  )
)

# To check individual project labels and defaults, from the console, source the main config and run:
# source("config.R")
# names(project_defaults)
# load_project("port_elec")$scenario_labels     # replace with project name
