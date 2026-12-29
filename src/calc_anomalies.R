# Calculate anomalies

calc_anomalies = function(ensemble.dat,    # long format tibble
                          base.years,      # sequence of years
                          model,
                          scenario,
                          var,             # column name to use for calculations
                          out.dir,
                          baseline.model    = model,    # assumes the model and baseline model are the same. Change to "Historical" otherwise
                          baseline.scenario = scenario) # assumes the scenario and baseline scenario are the same. 
                                                        # change to 'Historical' for comparison to historical simulation
  {
  
  # Subset to specified model and scenario
  scenario.dat = ensemble.dat %>%
    filter(
      .data$Model    == .env$model,
      .data$Scenario == .env$scenario
    )
  
  # Subset to baseline model, scenario, and years
  baseline.dat = ensemble.dat %>%
    filter(
      .data$Model    ==   .env$baseline.model,
      .data$Scenario ==   .env$baseline.scenario,
      .data$Year     %in% .env$base.years
    )
  
  # Check that baseline data exist
  if (nrow(baseline.dat) == 0) {
    stop(
      "No baseline data found for model: ", baseline.model,
      ", scenario: ", baseline.scenario,
      ", years: ", min(base.years), "-", max(base.years)
    )
  }
  
  # Calculate baseline average
  baseline.avg = mean(baseline.dat[[var]], na.rm = TRUE)
  
  if (!is.finite(baseline.avg)) {
    stop("Baseline mean is not finite.")
  }
  
  # Calculate anomalies
  anomalies.dat = scenario.dat %>%
    mutate(
      !!paste0(var, "_anom") := .data[[var]] - baseline.avg
    )
  
  # Save to file
  write.csv(
    anomalies.dat,
    file.path(
      out.dir,
      paste0(model, "_", 
             scenario, "_",
             var, 
             "_baseline_", 
             baseline.scenario, "_",
             base.years[1], "_", 
             base.years[length(base.years)],
             "_anomalies.csv")
    ),
    row.names = FALSE
  )

}

