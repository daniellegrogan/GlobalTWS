# Global aggregate Terrestrial Water Storage calculation

########################################################################################
### Libraries and setup
library(tibble)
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
  
  # Calculate global, area-weighted average, ignoring NA values
  area_weights = cellSize(dat[[1]], mask = FALSE)
  dat.mm = global(dat, fun = 'mean', weights = area_weights, na.rm = TRUE) 
  
  # Make a long tibble with historical TWS depth, year, model, and scenario
  dat.mm.long = tibble(years,
                       dat.mm$mean,
                       rep(mod.nm,  length(years)),
                       rep(scen.nm, length(years)))
  
  # assign column names
  colnames(dat.mm.long) = c("Year",
                            "TWS_annual_ave_mm",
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

########################################################################################
### Annual, global spatial aggregation of WBM output variable 'total_mass' [mm]


## 1. Calculate average mm depth for each model and scenario individually. Save each file

# Historical
calc_global_ave_mm(wbm.path = path.hist,
                   var = 'total_mass',
                   years = seq(1980, 2019),
                   mod.nm  = 'Historical',
                   scen.nm = 'Historical',
                   out.dir = out.dir)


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






# Historical
# hist.tm = wbm_load(path = file.path(path.hist, 'yearly', var), 
#                    varname = var)
# hist.tm.mm = global(hist.tm, fun = "mean", na.rm = TRUE) # average mm value, ignoring NA cells
# 
# # Make a long tibble with historical TWS depth, year, and 'historical' as model and scenario value
# Year = seq(1980, 2019)
# Model = 'Historical'
# Scenario = 'Historical'
# 
# hist.tm.mm.long = tibble(Year,
#                          hist.tm.mm$mean,
#                          rep(Model,    length(Year)),
#                          rep(Scenario, length(Year)))
# 
# # assign column names
# colnames(hist.tm.mm.long) = c("Year",
#                               "TWS_annual_ave_mm",
#                               "Model", 
#                               "Scenario")
# 
# # save to file
# write.csv(hist.tm.mm.long, 
#           file.path(out.dir, 'historical_TWS_annual_ave_mm.csv'), 
#           row.names=F, 
#           quote=F)
# 





