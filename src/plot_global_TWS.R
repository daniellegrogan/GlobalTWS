# Plot global time series figures

########################################################################################
### Libraries and Source Files

library(ggplot2)
library(dplyr)
library(readr)
library(viridis)

########################################################################################
### Scenario colors and line types

# Color palettes are assigned in setup.R:
# ipcc_ar5_rcp, ipcc_ssp_colors, ipcc_colors

scenario_linetypes <- c(
  "Historical" = "solid",
  setNames(rep("22",    length(ipcc_ar5_rcp)),    names(ipcc_ar5_rcp)),
  setNames(rep("solid", length(ipcc_ssp_colors)), names(ipcc_ssp_colors))
)

########################################################################################
### Function to plot global annual time series

plot_global_annual = function(dat,       # long-format tibble
                              var,       # column name of variable to plot
                              y_label,   # character string
                              out_file,
                              anomaly = FALSE) {
  
  # Main plot
  p = ggplot(
    dat,
    aes(
      x = Year,
      y = .data[[var]],
      color = Scenario,
      fill = Scenario,
      linetype = Scenario,
      group = Scenario
    )
  ) +
    
    # Full ensemble range (min to max)
    stat_summary(
      fun.min = min,
      fun.max = max,
      geom = "ribbon",
      alpha = 0.1,
      color = NA
    ) +
    
    # Ensemble mean
    stat_summary(
      fun = mean,
      geom = "line",
      linewidth = 1
    ) +
    
    # Scenario colors
    scale_color_manual(
      name = "Scenario",
      values = ipcc_colors
    ) +
    
    # Matching ribbon colors
    scale_fill_manual(
      name = "Scenario",
      values = ipcc_colors
    ) +
    
    # Dashed AR5, solid AR6
    scale_linetype_manual(
      name = "Scenario",
      values = scenario_linetypes
    ) +
    
    theme_minimal() +
    
    labs(
      x = "Year",
      y = y_label
    ) +
    
    theme(
      legend.position = "right"
    )
  
  # Add zero reference line for anomaly plots
  if (anomaly) {
    p = p +
      geom_hline(
        yintercept = 0,
        color = "gray40",
        linewidth = 0.5,
        linetype = "dotted"
      )
  }
  
  # Save figure
  ggsave(
    filename = out_file,
    plot = p,
    width = 10,
    height = 8,
    units = "in"
  )
  
  return(p)
}

########################################################################################
### Load ensemble annual time series data

# Terrestrial water storage: area-weighted average mm depth
ens.tm.mm = read_csv("results/global/Ensemble_total_mass_annual_ave_mm.csv")

# Terrestrial water storage: Gt
ens.tm.gt = read_csv("results/global/Ensemble_total_mass_annual_Gt.csv")

# Terrestrial water storage anomaly (mm)
ens.tm.anom.mm.era5 = read_csv("results/global/Ensemble_total_mass_mean_mm_baseline_ERA5_1980_1989_anomalies.csv")

# Terrestrial water storage anomaly (Gt)
ens.tm.anom.gt.era5 = read_csv("results/global/Ensemble_total_mass_km3_baseline_ERA5_1980_1989_anomalies.csv")


########################################################################################
### Plot global annual time series

# 1. Terrestrial water storage (mm)

p.mm = plot_global_annual(
  dat = ens.tm.mm,
  var = "total_mass_mean_mm",
  y_label = "Terrestrial Water Storage (mm)",
  out_file = "figures/Global_annual_TWS_mm.png"
)


# 2. Terrestrial water storage (Gt)

p.gt = plot_global_annual(
  dat = ens.tm.gt,
  var = "total_mass_km3",
  y_label = "Terrestrial Water Storage (Gt)",
  out_file = "figures/Global_annual_TWS_Gt.png"
)


# 3. Terrestrial water storage anomaly (mm)

p.anom.mm = plot_global_annual(
  dat = ens.tm.anom.mm.era5,
  var = "total_mass_mean_mm_anom",
  y_label = "Terrestrial Water Storage Anomaly (mm)",
  out_file = "figures/Global_annual_TWS_anomaly_mm_baseline_1980_1989.png"
)


# 4. Terrestrial water storage anomaly (Gt)

p.anom.gt = plot_global_annual(
  dat = ens.tm.anom.gt.era5,
  var = "total_mass_km3_anom",
  y_label = "Terrestrial Water Storage Anomaly (Gt)",
  out_file = "figures/Global_annual_TWS_anomaly_Gt_baseline_1980_1989.png"
)


