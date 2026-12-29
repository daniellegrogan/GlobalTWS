# Calculate global, annual aggregation of total_mass 
# area-weighted average of mm depth

########################################################################################
### Libraries and setup
library(tibble)
library(dplyr)
library(readr)
source('src/setup.R')
source('src/calc_global_ave_mm.R')
source('src/calc_global_Gt.R')

out.dir = 'results/global'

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
## 3. Calculate anomalies from a baseline

# baseline = average annual values from 2004 - 2009 
# This baseline is based on the original GRACE mission dates, and is commonly used in the lit
# enables comparison to other literature


########################################################################################
## 4. Calculate ensemble statistics for each scenario and year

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
# 4. Calculate total volume (km3 = Gt) for each model and scenario individually. Save each file

# first calculate grid cell area (only do this once)
wbm.base = wbm_load(path = file.path(path.hist, 'yearly/total_mass'), 
                    varname='total_mass', 
                    years=1980)
cell.area = cellSize(wbm.base, unit = 'km')

# Historical
calc_global_Gt(wbm.path = path.hist,
               var = 'total_mass',
               years = seq(1980, 2019),
               cell.area = cell.area,
               mod.nm  = 'Historical',
               scen.nm = 'Historical',
               out.dir = out.dir)
print('hist')

# CMIP5
for(m in mods5){
  for(s in scens5){
    
    calc_global_Gt(wbm.path = paste(path.futr, 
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
                   cell.area = cell.area,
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
      
      calc_global_Gt(wbm.path = paste(path.futr, 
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
                     cell.area = cell.area,
                     mod.nm  = m,
                     scen.nm = s,
                     out.dir = out.dir)
    }
    print(s)
    
  }
  
  print(m)
}

