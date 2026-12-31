### Calculate global, annual aggregation of WBM output variable 'total_mass' 

## This code performs two types of global aggregations:
# 1. Area-weighted average of mm water depth (sections 1 - 3)
#    Anomalies on area-weighted average mm water depth (sections 4 - 6)

# 2. Global sum of water volume (sections 7 - 9)
#    Anomalies global sum of water volume (sections 10 - 12)

# All results are saved as long-format tables, csv files in 'results/global'

### Notes:
# Greenland and Iceland are masked out of all calculations
# Simulations analyzed: Historical, CMIP5 ensemble, CMIP6 ensemble
# Ensemble summary stats report mean, min, and max values per year grouped by scenario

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

files <- files[!grepl("Ensemble", files)] # exclude previous iterations of writing the Ensemble file

# load files into a single combined tibble
combined = read_csv(files)

# save
write_csv(combined, 
          paste(out.dir,
                '/Ensemble_total_mass_annual_ave_mm.csv',
                sep=""),
          quote = 'none')
          

########################################################################################
## 3. Calculate ensemble statistics for each scenario and year, save to file

# load data
ens.tm = read_csv(paste0(out.dir, '/Ensemble_total_mass_annual_ave_mm.csv'))

# remove historical (do not need ensemble stats for just one simulation)
ens.tm = ens.tm |> filter(Model != "Historical")

ens.tm.summary = ens.tm %>%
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


########################################################################################
########################################################################################
## 4. Calculate ANOMALIES from a set of baselines

# Define baseline periods
grace.baseline = 2004:2009  # Original GRACE mission dates, enables comparison to other published papers
era5.baseline  = 1980:1989  # Earliest dates in historical WBM simulation using ERA5 climate driver
cmip.baseline  = 2016:2025  # Earliest dates in CMIP climate driver WBM simulations

baseline.list = list(
  GRACE = grace.baseline,
  ERA5  = era5.baseline,
  CMIP  = cmip.baseline
)


for(b in names(baseline.list)){
  
  base.years = baseline.list[[b]]
  
  # Define baseline model and scenario
  if(b == "CMIP"){
    
    # Compare each model/scenario to itself
    baseline.model = NULL
    baseline.scenario = NULL
    
  } else {
    
    # Compare to historical baseline
    baseline.model = "Historical"
    baseline.scenario = "Historical"
    
  }
  
  # CMIP5
  for(m in mods5){
    for(s in scens5){
      
      # Select baseline model/scenario
      if(b == "CMIP"){
        bm = m
        bs = s
      } else {
        bm = baseline.model
        bs = baseline.scenario
      }
      
      calc_anomalies(ensemble.dat = combined,
                     base.years   = base.years,
                     model    = m,
                     scenario = s,
                     var      = 'total_mass_mean_mm',
                     out.dir = 'results/global',
                     baseline.model    = bm,
                     baseline.scenario = bs)
      print(paste("Baseline:", b,
                  "Model:", m,
                  "Scenario:", s))
    }
  }
  
  # CMIP6
  for(m in mods6){
    for(s in scens6){
      
      # first, check the m/s combo exists
      if(any(combined$Model == m & combined$Scenario == s, na.rm = TRUE)){
        
        # Select baseline model/scenario
        if(b == "CMIP"){
          bm = m
          bs = s
        } else {
          bm = baseline.model
          bs = baseline.scenario
        }
        
        calc_anomalies(ensemble.dat = combined,
                       base.years   = base.years,
                       model    = m,
                       scenario = s,
                       var      = 'total_mass_mean_mm',
                       out.dir = 'results/global',
                       baseline.model    = bm,
                       baseline.scenario = bs)
        print(paste("Baseline:", b,
                    "Model:", m,
                    "Scenario:", s))
      }
      
    }
  }
  
}

########################################################################################
## 5. Combine each model/scenario anomaly file into a single long-format tibble for each baseline (easier for plotting)

# Define baseline periods
baseline.list = list(
  GRACE = 2004:2009,
  ERA5  = 1980:1989,
  CMIP  = 2016:2025
)

# Loop through baselines
for(b in names(baseline.list)){
  
  base.years = baseline.list[[b]]
  
  # Define baseline model and scenario
  if(b == "CMIP"){
    baseline.model = NULL
    baseline.scenario = NULL
  } else {
    baseline.model = "Historical"
    baseline.scenario = "Historical"
  }
  
  # Define filename pattern
  if(b == "CMIP"){
    pattern = paste0(
      "_", min(base.years), "_",
      max(base.years), "_anomalies.csv$"
    )
  } else {
    pattern = paste0(
      "_baseline_Historical_",
      min(base.years), "_",
      max(base.years), "_anomalies.csv$"
    )
  }
  
  # List matching files
  files = list.files(
    path = out.dir,
    pattern = pattern,
    full.names = TRUE
  )
  files <- files[!grepl("Ensemble", files)] # exclude previous iterations of writing the Ensemble file
  
  # Skip if no files found
  if(length(files) == 0){
    warning("No files found for baseline: ", b)
    next
  }
  
  # Read and combine files into one tibble
  combined.anom = bind_rows(
    lapply(files, read_csv, show_col_types = FALSE)
  )
  
  # Add baseline year identifier
  combined.anom = combined.anom %>%
    mutate(Baseline.years = paste0(min(base.years), "-", max(base.years)))
  
  # Save combined file
  write_csv(
    combined.anom,
    file.path(
      out.dir,
      paste0(
        "Ensemble_total_mass_mean_mm_baseline_",
        b, "_",
        min(base.years), "_",
        max(base.years),
        "_anomalies.csv"
      )
    )
  )
  
  print(paste("Combined", length(files),
              "files for baseline:", b))
}

########################################################################################
## 6. Calculate ensemble stats for anomaly files

for(b in names(baseline.list)){
  
  base.years = baseline.list[[b]]
  
  # Load combined anomaly file
  infile = file.path(
    out.dir,
    paste0(
      "Ensemble_total_mass_mean_mm_baseline_",
      b, "_",
      min(base.years), "_",
      max(base.years),
      "_anomalies.csv"
    )
  )
  
  combined.anom = read_csv(infile, show_col_types = FALSE)
  
  # Calculate ensemble statistics for each scenario and year
  ens.anom.summary = combined.anom %>%
    group_by(Scenario, Year) %>%
    summarise(
      ensemble_mean_mm = mean(total_mass_mean_mm_anom, na.rm = TRUE),
      ensemble_min_mm = min(total_mass_mean_mm_anom, na.rm = TRUE),
      ensemble_max_mm = max(total_mass_mean_mm_anom, na.rm = TRUE),
      n_models = sum(!is.na(total_mass_mean_mm_anom)),
      .groups = "drop"
    ) %>%
    mutate(
      across(
        c(ensemble_mean_mm, ensemble_min_mm, ensemble_max_mm),
        ~ replace(.x, !is.finite(.x), NA_real_)
      ),
      Baseline.years = paste0(min(base.years), "-", max(base.years))
    ) %>%
    arrange(Scenario, Year)
  
  # Save summary statistics
  write_csv(
    ens.anom.summary,
    file.path(
      out.dir,
      paste0(
        "Ensemble_total_mass_anomaly_summary_",
        b, "_",
        min(base.years), "_",
        max(base.years),
        ".csv"
      )
    )
  )
  
  print(paste("Saved ensemble anomaly statistics for:", b))
}



###############################################################################################
###############################################################################################
# 7. Calculate total VOLUME (km3 = Gt) for each model and scenario individually. Save each file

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

########################################################################################
## 8. Combine each model/scenario volume file into a single long-format tibble

# Name of volume variable produced by calc_global_Gt()
volume.var = "total_mass_km3"

# List all individual volume files
# Adjust the pattern if calc_global_Gt() uses a different filename
files = list.files(
  path = out.dir,
  pattern = "total_mass_annual_total_km3\\.csv$",
  full.names = TRUE
)

# Check files exist
if(length(files) == 0){
  stop("No individual volume files found in ", out.dir)
}

# Read and combine into one tibble
combined.Gt = bind_rows(
  lapply(files, read_csv, show_col_types = FALSE)
)

# Check expected columns
required.cols = c("Model", "Scenario", "Year", volume.var)

if(!all(required.cols %in% names(combined.Gt))){
  stop(
    "Missing required columns. Available columns: ",
    paste(names(combined.Gt), collapse = ", ")
  )
}

# Save combined volume data
write_csv(
  combined.Gt,
  file.path(out.dir, "Ensemble_total_mass_annual_Gt.csv")
)


########################################################################################
## 9. Calculate ensemble volume statistics for each scenario and year

combined.Gt <- combined.Gt |> filter(Scenario != "Historical") # do not need to calculate stats on historical

ens.Gt.summary = combined.Gt |> 
  filter(Scenario != "Historical") %>%  # do not need to calculate stats on historical
  group_by(Scenario, Year) %>%
  summarise(
    ensemble_mean_Gt = mean(.data[[volume.var]], na.rm = TRUE),
    ensemble_min_Gt = min(.data[[volume.var]], na.rm = TRUE),
    ensemble_max_Gt = max(.data[[volume.var]], na.rm = TRUE),
    n_models = n_distinct(Model[!is.na(.data[[volume.var]])]),
    .groups = "drop"
  ) %>%
  mutate(
    across(
      c(ensemble_mean_Gt, ensemble_min_Gt, ensemble_max_Gt),
      ~ replace(.x, !is.finite(.x), NA_real_)
    )
  ) %>%
  arrange(Scenario, Year)

# Save ensemble summary
write_csv(
  ens.Gt.summary,
  file.path(
    out.dir,
    "Ensemble_total_mass_annual_Gt_summary_stats.csv"
  )
)

########################################################################################
## 10. Calculate VOLUME ANOMALIES from a set of baselines

# Define baseline periods
baseline.list = list(
  GRACE = 2004:2009,
  ERA5  = 1980:1989,
  CMIP  = 2016:2025
)

for(b in names(baseline.list)){
  
  base.years = baseline.list[[b]]
  
  # Historical baseline for GRACE and ERA5
  # Scenario-specific baseline for CMIP
  if(b == "CMIP"){
    baseline.model = NULL
    baseline.scenario = NULL
  } else {
    baseline.model = "Historical"
    baseline.scenario = "Historical"
  }
  
  # CMIP5
  for(m in mods5){
    for(s in scens5){
      
      # Check model/scenario exists
      if(any(combined.Gt$Model == m &
             combined.Gt$Scenario == s, na.rm = TRUE)){
        
        # Select baseline model/scenario
        if(b == "CMIP"){
          bm = m
          bs = s
        } else {
          bm = baseline.model
          bs = baseline.scenario
        }
        
        calc_anomalies(
          ensemble.dat = combined.Gt,
          base.years = base.years,
          model = m,
          scenario = s,
          var = volume.var,
          out.dir = out.dir,
          baseline.model = bm,
          baseline.scenario = bs
        )
        
        print(paste(
          "Volume baseline:", b,
          "Model:", m,
          "Scenario:", s
        ))
      }
    }
  }
  
  # CMIP6
  for(m in mods6){
    for(s in scens6){
      
      # Check model/scenario exists
      if(any(combined.Gt$Model == m &
             combined.Gt$Scenario == s, na.rm = TRUE)){
        
        # Select baseline model/scenario
        if(b == "CMIP"){
          bm = m
          bs = s
        } else {
          bm = baseline.model
          bs = baseline.scenario
        }
        
        calc_anomalies(
          ensemble.dat = combined.Gt,
          base.years = base.years,
          model = m,
          scenario = s,
          var = volume.var,
          out.dir = out.dir,
          baseline.model = bm,
          baseline.scenario = bs
        )
        
        print(paste(
          "Volume baseline:", b,
          "Model:", m,
          "Scenario:", s
        ))
      }
    }
  }
}


########################################################################################
## 11. Combine individual VOLUME anomaly files for each baseline

for(b in names(baseline.list)){
  
  base.years = baseline.list[[b]]
  
  # Define filename pattern
  if(b == "CMIP"){
    
    # Match scenario-specific baseline files
    pattern = paste0(
      "^.*_", volume.var,
      "_baseline_.*_",
      min(base.years), "_",
      max(base.years),
      "_anomalies\\.csv$"
    )
    
  } else {
    
    # Match historical baseline files
    pattern = paste0(
      "^.*_", volume.var,
      "_baseline_Historical_",
      min(base.years), "_",
      max(base.years),
      "_anomalies\\.csv$"
    )
  }
  
  # List matching files
  files = list.files(
    path = out.dir,
    pattern = pattern,
    full.names = TRUE
  )
  
  if(length(files) == 0){
    warning("No volume anomaly files found for baseline: ", b)
    next
  }
  
  # Read and combine files
  combined.Gt.anom = bind_rows(
    lapply(files, read_csv, show_col_types = FALSE)
  )
  
  # Add baseline information
  combined.Gt.anom = combined.Gt.anom %>%
    mutate(
      Baseline = b,
      Baseline_Start = min(base.years),
      Baseline_End = max(base.years)
    )
  
  # Save combined anomaly file
  write_csv(
    combined.Gt.anom,
    file.path(
      out.dir,
      paste0(
        "Ensemble_", volume.var, "_baseline_",
        b, "_",
        min(base.years), "_",
        max(base.years),
        "_anomalies.csv"
      )
    )
  )
  
  print(paste(
    "Combined", length(files),
    "volume anomaly files for:", b
  ))
}


########################################################################################
## 12. Calculate ensemble statistics for VOLUME anomalies

for(b in names(baseline.list)){
  
  base.years = baseline.list[[b]]
  
  # Load combined anomaly file
  infile = file.path(
    out.dir,
    paste0(
      "Ensemble_", volume.var, "_baseline_",
      b, "_",
      min(base.years), "_",
      max(base.years),
      "_anomalies.csv"
    )
  )
  
  if(!file.exists(infile)){
    warning("Missing combined volume anomaly file: ", infile)
    next
  }
  
  combined.Gt.anom = read_csv(
    infile,
    show_col_types = FALSE
  )
  
  # Name of anomaly variable
  anom.var = paste0(volume.var, "_anom")
  
  # Calculate ensemble statistics
  ens.Gt.anom.summary = combined.Gt.anom %>%
    group_by(Scenario, Year) %>%
    summarise(
      ensemble_mean_Gt = mean(.data[[anom.var]], na.rm = TRUE),
      ensemble_min_Gt = min(.data[[anom.var]], na.rm = TRUE),
      ensemble_max_Gt = max(.data[[anom.var]], na.rm = TRUE),
      n_models = n_distinct(Model[!is.na(.data[[anom.var]])]),
      .groups = "drop"
    ) %>%
    mutate(
      across(
        c(ensemble_mean_Gt, ensemble_min_Gt, ensemble_max_Gt),
        ~ replace(.x, !is.finite(.x), NA_real_)
      ),
      Baseline = b
    ) %>%
    arrange(Scenario, Year)
  
  # Save ensemble anomaly statistics
  write_csv(
    ens.Gt.anom.summary,
    file.path(
      out.dir,
      paste0(
        "Ensemble_total_mass_Gt_anomaly_summary_",
        b, "_",
        min(base.years), "_",
        max(base.years),
        ".csv"
      )
    )
  )
  
  print(paste(
    "Saved volume anomaly ensemble statistics for:", b
  ))
}
