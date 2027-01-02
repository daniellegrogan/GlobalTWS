## Calculate global precipitation, ET, and PET
# use area-weighted average annual mm

########################################################################################
### Libraries and setup
library(tibble)
library(dplyr)
library(readr)
source('src/setup.R')
source('src/calc_global_ave_mm.R')
source('src/calc_global_Gt.R')
source('src/calc_anomalies.R')

out.dir = 'results/global'

#########################################################################################
## 1. Calculate average global mm depth for each model and scenario individually. Save each file

var.list = c('precip', 'evapotrans', 'pet')

var.list = c('evapotrans', 'pet')

for(v in var.list){
  # Historical precipitation
  calc_global_ave_mm(wbm.path = path.hist,
                     var = v,
                     years = seq(1980, 2019),
                     mod.nm  = 'Historical',
                     scen.nm = 'Historical',
                     out.dir = out.dir)
  print('hist')
  
  # CMIP5
  for(m in mods5){
    for(s in scens5){
      
      pth = paste0(path.futr, 
                  '/', 
                  dir.prefix, 
                  m, 
                  '_', 
                  s, 
                  dir.suffix, 
                  '/', 
                  'yearly/',
                  v,
                  '/wbm_2016.nc')
      
      if(!file.exists(pth)){
        message("No yearly ", v, " in ", m, " ", s)
      }else{
        calc_global_ave_mm(wbm.path = paste(path.futr, 
                                            '/', 
                                            dir.prefix, 
                                            m, 
                                            '_', 
                                            s, 
                                            dir.suffix, 
                                            '/', 
                                            sep=""),
                           var = v,
                           years = seq(2016, 2099),
                           mod.nm  = m,
                           scen.nm = s,
                           out.dir = out.dir)
      }
      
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
      
      if(file.exists(file.path(wbm.path, 'yearly', v, 'wbm_2016.nc'))){
        
        calc_global_ave_mm(wbm.path = paste(path.futr, 
                                            '/', 
                                            dir.prefix, 
                                            m, 
                                            '_', 
                                            s, 
                                            dir.suffix, 
                                            '/', 
                                            sep=""),
                           var = v,
                           years = seq(2016, 2099),
                           mod.nm  = m,
                           scen.nm = s,
                           out.dir = out.dir)
      }
      print(s)
      
    }
    
    print(m)
  }
  
}

