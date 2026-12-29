# Plot Global time series figure: Annual average total_mass in mm

########################################################################################
### Libraries and Source Files

library(ggplot2)  # plotting library
library(viridis)  # colorblind friendly palettes 

########################################################################################

## Load ensemble annual time series data
ens.tm = read_csv("results/global/Ensemble_total_mass_annual_ave_mm.csv") 


### Plot

# Color palettes are assigned in setup.R. They include: ipcc_ar5_rcp, ipcc_ssp_colors

# Assign line types: dashed for CMIP5, solid for CMIP6
scenario_linetypes <- c(
  "Historical" = "solid",
  setNames(rep("22", length(ipcc_ar5_rcp)),    names(ipcc_ar5_rcp)), 
  setNames(rep("solid",  length(ipcc_ssp_colors)), names(ipcc_ssp_colors))
)

# Main plot call
p =
  ggplot(
    ens.tm,
    aes(
      x = Year,
      y = total_mass_mean_mm,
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
  
  # Dashed AR5, Solid AR6
  scale_linetype_manual(
    name = "Scenario",
    values = scenario_linetypes
  ) +
  
  theme_minimal() +
  
  labs(
    x = "Year",
    y = "Total Mass (mm)"
  ) +
  
  theme(
    legend.position = "right"
  )

# Save to file
ggsave(filename = "figures/Global_annual_total_mass_weighted_mean.png",
       plot = p,
       width = 10,
       height = 8,
       unit='in')
