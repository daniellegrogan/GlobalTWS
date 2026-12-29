# Calculate global, annual aggregation of total_mass 
# area-weighted average of mm depth

########################################################################################
### Libraries and setup
library(tibble)
library(dplyr)
library(readr)
source('src/setup.R')

out.dir = 'results/global'


#########################################################################################################
### Annual, global spatial aggregation of WBM output variable, with output saved as long-format csv

calc_global_ave_mm = function(wbm.path,
                              var,
                              years,
                              mod.nm,
                              scen.nm,
                              out.dir){
  
  # Load model output
  dat = wbm_load(path = file.path(wbm.path, 'yearly', var), 
                 varname = var)
  
  dat = mask(dat, greenland.mask, inverse=TRUE) # greenland.mask is defined in setup.R
  
  # Calculate global, area-weighted average, ignoring NA values
  area_weights = cellSize(dat[[1]], mask = FALSE)
  dat.mm = global(dat, fun = 'mean', weights = area_weights, na.rm = TRUE) 
  
  # Make a long tibble with historical TWS depth, year, model, and scenario
  dat.mm.long = tibble(years,
                       dat.mm$weighted_mean,
                       rep(mod.nm,  length(years)),
                       rep(scen.nm, length(years)))
  
  # assign column names
  colnames(dat.mm.long) = c("Year",
                            "total_mass_mean_mm",
                            "Model", 
                            "Scenario")
  
  # save to file
  
  write.csv(dat.mm.long, 
            paste(out.dir, 
                  '/', 
                  mod.nm, 
                  '_', 
                  scen.nm, 
                  '_',
                  var, 
                  '_annual_ave_mm.csv', 
                  sep=""), 
            row.names=F, 
            quote=F)
  
}

#########################################################################################
## 1. Calculate average mm depth for each model and scenario individually. Save each file

# NOTE: This step (Historical, CMIP5 and CMIP6) took ~5 hours of processing time on Rapid

# Historical
calc_global_ave_mm(wbm.path = path.hist,
                   var = 'total_mass',
                   years = seq(1980, 2019),
                   mod.nm  = 'Historical',
                   scen.nm = 'Historical',
                   out.dir = out.dir)
print('hist')

# CMIP5
for(m in mods5){
  for(s in scens5){
    
    calc_global_ave_mm(wbm.path = paste(path.futr, 
                                        '/', 
                                        dir.prefix, 
                                        m, 
                                        '_', 
                                        s, 
                                        dir.suffix, 
                                        '/', 
                                        sep=""),
                       var = 'total_mass',
                       years = seq(2016, 2099),
                       mod.nm  = m,
                       scen.nm = s,
                       out.dir = out.dir)
    print(s)
  }
  print(m)
}


# CMIP6 
for(m in mods6){
  for(s in scens6){
    
    # first, check if the model/scenario combo exists
    wbm.path = paste(path.futr, 
                     '/', 
                     dir.prefix, 
                     m, 
                     '_', 
                     s, 
                     dir.suffix, 
                     '/', 
                     sep="")
    
    if(file.exists(file.path(wbm.path, 'yearly', 'total_mass', 'wbm_2016.nc'))){
      
      calc_global_ave_mm(wbm.path = paste(path.futr, 
                                          '/', 
                                          dir.prefix, 
                                          m, 
                                          '_', 
                                          s, 
                                          dir.suffix, 
                                          '/', 
                                          sep=""),
                         var = 'total_mass',
                         years = seq(2016, 2099),
                         mod.nm  = m,
                         scen.nm = s,
                         out.dir = out.dir)
    }
    print(s)
    
  }
  
  print(m)
}

#########################################################################################
## 2. Combine each model/scenario file into a single long-format tibble (easier for plotting)

# list all files with matching character string pattern
files = list.files(path =  out.dir, 
                   pattern = 'total_mass_annual_ave_mm.csv', 
                   full.names = TRUE)

# load files into a single combined tibble
combined = read_csv(files)

# save
write_csv(combined, 
          paste(out.dir,
                '/Ensemble_total_mass_annual_ave_mm.csv',
                sep=""),
          quote = 'none')
          



########################################################################################
## Calculate ensemble statistics for each scenario and year

ens.tm.summary <- ens.tm %>%
  group_by(Scenario, Year) %>%
  summarise(
    ensemble_mean_mm = mean(total_mass_mean_mm, na.rm = TRUE),
    ensemble_min_mm  = min(total_mass_mean_mm,  na.rm = TRUE),
    ensemble_max_mm  = max(total_mass_mean_mm,  na.rm = TRUE),
    n_models = sum(!is.na(total_mass_mean_mm)),
    .groups = "drop"
  ) %>%
  mutate(
    across(
      c(ensemble_min_mm, ensemble_max_mm),
      ~ replace(.x, is.infinite(.x), NA_real_)
    )
  ) %>%
  arrange(Scenario, Year)

# save to file
write_csv(
  ens.tm.summary,
  "results/global/Ensemble_total_mass_annual_summary_stats.csv"
)


#########################################################################################
# Calculate global water mass in Gt (1Gt water = 1km3 water)



