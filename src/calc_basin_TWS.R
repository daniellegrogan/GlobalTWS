# Aggregate WBM output variable 'total_mass' by Basin and Sea Basin

########################################################################################
### Libraries and setup
library(tibble)
library(dplyr)
library(readr)
source('src/setup.R')

########################################################################################
## 1. Load river basin data and prepare spatial data
basin_id = vect('data/basin_id/basin_id_with_seabasin.shp')  # vector file generated in setup.R

# raster file of basin ids
basin_raster = rast(paste0(path.rivnet, "MERIT_plus_15min_v1_IDs.asc"))

# Load model output as base files
dat = wbm_load(path = file.path(wbm.path, 'yearly', var), 
               varname = var,
               year =1980)

# Grid-cell area in km2
cell_area = cellSize(dat[[1]], unit = "km", mask = FALSE)

# Match coordinate reference systems
basin_id = project(basin_id, crs(dat))

# Dissolve individual basins into Sea Basins
sea_basins = terra::aggregate(
  basin_id,
  by = c("SeaCode", "SeaName")
)

################################################################################
## 2. Define function to calculate area-weighted mean and total volume
calc_basin_stats = function(dat,            # wbm output file [mm]
                            basin_raster,   # raster with Basin ID values. Faster than using a polygon
                            cell_area) {
  
  # Convert mm to km3
  volume = dat * cell_area * 1e-6
  
  # Total volume by basin
  volume_sum = terra::zonal(
    volume,
    basin_raster,
    fun = "sum",
    na.rm = TRUE
  )
  
  # Valid area for each time step
  valid_area = terra::ifel(
    is.na(dat),
    NA,
    cell_area
  )
  
  # Sum valid area by basin
  area_sum = terra::zonal(
    valid_area,
    basin_raster,
    fun = "sum",
    na.rm = TRUE
  )
  
  # Calculate area-weighted mean (mm)
  mean_mm = volume_sum
  value_col.vol  = setdiff(names(volume_sum), names(volume_sum)[1])
  value_col.area = setdiff(names(area_sum),   names(area_sum)[1])
  
  # divide volume by area to get depth (km3 / km2 * 1e6 = mm)
  mean_mm[value_col.vol] =
    volume_sum[value_col.vol] / area_sum[value_col.area] * 1e6
  
  # output tibble
  merged_df <- mean_mm |>
    left_join(volume_sum, by = "MERIT_plus_15min_v1_IDs") |>
    left_join(area_sum,   by = "MERIT_plus_15min_v1_IDs")
  
  colnames(merged_df) = c("MERIT_plus_15min_v1_IDs", "total_mass_mm", "volume_sum_km3", "area_sum_km2")
    
  return(merged_df)
}

################################################################################
## 3. Calculate statistics by individual basin

basin_stats = calc_basin_stats(
  dat = dat,
  basin_raster,
  cell_area = cell_area
)

################################################################################
## 4. Calculate statistics by Sea Basin

# Create basin-to-sea lookup table
basin_lookup = as.data.frame(basin_id) %>%
  select(MERIT_plus, SeaCode, SeaName) %>%
  distinct()

# Add Sea Basin identifiers
basin_and_sea_stats = basin_stats %>%
  left_join(
    basin_lookup,
    by = c("MERIT_plus_15min_v1_IDs" = "MERIT_plus")
  )


# NEED TO UPDATE BELOW CODE 

# 
# # Identify time-step columns
# value_cols = setdiff(
#   names(basin_stats$volume_km3),
#   "MERIT_plus"
# )
# 
# # Aggregate volume by Sea Basin
# sea_volume = basin_volume %>%
#   group_by(SeaCode, SeaName) %>%
#   summarise(
#     across(all_of(value_cols), ~sum(.x, na.rm = TRUE)),
#     .groups = "drop"
#   )
# 
# # Aggregate valid area by Sea Basin
# sea_area = basin_area %>%
#   group_by(SeaCode, SeaName) %>%
#   summarise(
#     across(all_of(value_cols), ~sum(.x, na.rm = TRUE)),
#     .groups = "drop"
#   )
# 
# # Calculate area-weighted mean by Sea Basin
# sea_mean_mm = sea_volume
# 
# sea_mean_mm[value_cols] =
#   sea_volume[value_cols] / sea_area[value_cols] * 1e6
# 
# 
# ################################################################################
# ## 5. Save outputs
# 
# write.csv(
#   basin_stats$mean_mm,
#   "results/basin/basin_total_mass_mm.csv",
#   row.names = FALSE
# )
# 
# write.csv(
#   basin_stats$volume_km3,
#   "results/basin/basin_total_mass_km3.csv",
#   row.names = FALSE
# )
# 
# write.csv(
#   sea_mean_mm,
#   "results/sea_basin/sea_total_mass_mm.csv",
#   row.names = FALSE
# )
# 
# write.csv(
#   sea_volume,
#   "results/sea_basin/sea_total_mass_km3.csv",
#   row.names = FALSE
# )
# 
# 
# 
