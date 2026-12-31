### Annual, global spatial aggregation of WBM output variable, with output saved as long-format csv
# assumes the variable unit is mm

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
                            paste0(var, "_mean_mm"),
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
