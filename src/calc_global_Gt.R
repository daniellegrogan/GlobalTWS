# Calculate global water mass in Gt (1Gt water = 1km3 water)

calc_global_Gt = function(wbm.path,
                          var,
                          years,
                          cell.area,
                          mod.nm,
                          scen.nm,
                          out.dir){
  
  # Load model output
  dat = wbm_load(path = file.path(wbm.path, 'yearly', var), 
                 varname = var)
  
  dat = mask(dat, greenland.mask, inverse=TRUE) # greenland.mask is defined in setup.R
  
  # Calculate grid cell water volume
  mm_to_km  = 10^-6
  km3.grid = dat * mm_to_km * cell.area
  
  # Sum each year's total water volume
  dat.km3 = terra::global(km3.grid, fun = sum, na.rm = TRUE) 
  
  
  # Make a long tibble with historical TWS depth, year, model, and scenario
  dat.km3.long = tibble(years,
                        dat.km3$sum,
                        rep(mod.nm,  length(years)),
                        rep(scen.nm, length(years)))
  
  # assign column names
  colnames(dat.km3.long) = c("Year",
                             "total_mass_km3",
                             "Model", 
                             "Scenario")
  
  # save to file
  
  write.csv(dat.km3.long, 
            paste(out.dir, 
                  '/', 
                  mod.nm, 
                  '_', 
                  scen.nm, 
                  '_',
                  var, 
                  '_annual_total_km3.csv', 
                  sep=""), 
            row.names=F, 
            quote=F)
  
}
