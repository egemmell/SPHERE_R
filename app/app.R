# =============================================================================
# BREATHE HIA explorer (Shiny)
#
# Run from the repo root:   shiny::runApp("app")
#
# Tabs are modules in app/R/ (Shiny sources that folder automatically):
#   mod_baseline.R   Health outcomes at baseline — map of the combined baseline outcomes
#   mod_results.R    Results map    — attributable burden, or the change
#                                     between two scenarios, from hia_person.R
# Planned:
#   mod_burden.R     Burden charts  — bar charts by outcome and scenario
#
# Shared code: setup.R (config.R, data, map layers), results_data.R (reading
# hia_person.R outputs), map_helpers.R (colour scales, drawing), labels.R
# (wording for scenarios, sources, pollutants, outcomes).
# =============================================================================

library(shiny)
# sf must be loaded before any map layer is used: shapes read back from the
# cache (data/processed/app_cache/) only join as sf objects once sf is loaded
suppressPackageStartupMessages(library(sf))

root <- find_repo_root()
load_config(root)

baseline <- load_baseline(root)
geo      <- make_geo_store(root)   # map layers, loaded on first use

outcome_choices <- sort(unique(baseline$otcm_nm))

# Keep the tabs in the top bar at any window width (by default they collapse
# into a menu button on narrow windows). bslib 0.9 moved this setting.
navbar_args <- if (utils::packageVersion("bslib") >= "0.9.0") {
  list(navbar_options = bslib::navbar_options(collapsible = FALSE))
} else {
  list(collapsible = FALSE)
}

# App styles, compiled into the Bootstrap theme so they are always applied:
#   - tabs in one row beside the title at any window width (Bootstrap stacks
#     them in a column when the navbar does not collapse)
#   - the title block above each map
app_css <- "
.navbar > .container-fluid { flex-wrap: nowrap !important; align-items: center; }
.navbar .navbar-collapse { display: flex !important; flex-basis: auto !important;
                           flex-grow: 1 !important; justify-content: flex-start !important; }
.navbar .navbar-nav, .navbar ul.nav { display: flex !important; flex-direction: row !important;
                                      flex-wrap: nowrap !important; align-items: center; gap: 1.5rem; }
.navbar .nav-link, .navbar-brand { white-space: nowrap; }
.map-title { font-size: 14px; line-height: 1.4; margin: 0 0 8px 2px; }
.map-title-sub { color: #555; font-size: 13px; }
"

ui <- do.call(bslib::page_navbar, c(navbar_args, list(
  title = "BREATHE HIA",
  id    = "main_tabs",
  theme = bslib::bs_add_rules(bslib::bs_theme(version = 5, bootswatch = "flatly"), app_css),
  bslib::nav_panel("Health outcomes at baseline", baseline_ui("baseline", outcome_choices)),
  bslib::nav_panel("Results map",    results_ui("results"))
  # , bslib::nav_panel("Burden charts", burden_ui("burden"))
)))

server <- function(input, output, session) {
  baseline_server("baseline", baseline, geo)
  results_server("results", root, geo, active = shiny::reactive(input$main_tabs == "Results map"))
}

shinyApp(ui, server)
