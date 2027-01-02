# General setup useful across most analysis scripts, including:
  # file paths on local UNH computer system
  # model name character strings
  # scenario name character strings
  # file paths to data other than model output
  # 

########################################################################################
### Load libraries
library(terra)   # geospatial data handling library
library(RCurl)   # enables loading R code from github 

########################################################################################
## Load functions from WBMr github repo

## Function to load multiple WBM raster files into a single multi-layer raster
# wbm_load()
wbm_load.script = getURL("https://raw.githubusercontent.com/daniellegrogan/WBMr/master/wbm_load.R", ssl.verifypeer=F)
eval(parse(text=wbm_load.script))

## Function for spatial aggregation of WBM raster to vector polygon. 
# spatial_aggregation()
spatial_aggregation.script = getURL("https://raw.githubusercontent.com/daniellegrogan/WBMr/master/spatial_aggregation.R", ssl.verifypeer=F)
eval(parse(text=spatial_aggregation.script))

########################################################################################
### File paths to WBM output on local system

# Historical simulation
path.hist = '/net/nfs/rapid/data/WBM_TrANS/NSLCT/version6/NSLCT_historical_1980_2019_v6'

# CMIP5 and CMIP6 ensemble results
#path.futr = '/net/nfs/saco/raid2/data/WBM_TrANS/NSLCT/version6.2'
path.futr = '/net/nfs/rapid/data2/WBM_TrANS/NSLCT/version6.2'

# file name convention
dir.prefix = 'NSLCT_'
dir.suffix = '_2016_2099_v6.2'

########################################################################################
### CMIP5 ensemble model names

mods5 = c('CanESM2',
          'CCSM4',
          'CNRM-CM5',
          'CSIRO-Mk3-6-0',
          'GFDL-CM3',
          'GFDL-ESM2M',
          'GISS-E2-R',
          'IPSL-CM5A-LR',
          'MPI-ESM-LR',
          'NorESM1-M')

# CMIP5 scenario names
scens5 = c('rcp26',
           'rcp45',
           'rcp85')

########################################################################################
### CMIP6 ensemble model names

mods6 = c('BCC-CSM2-MR',
         'CESM2',
         'CESM2-WACCM',
         'EC-Earth3',
         'EC-Earth3-Veg',
         'FGOALS-f3-L',
         'GFDL-ESM4',
         'INM-CM4-8',
         'INM-CM5-0',
         'MPI-ESM1-2-HR',
         'MRI-ESM2-0',
         'NorESM2-MM')

scens6 = c('ssp119',  # Not all models use this scenario
           'ssp126',
           'ssp245',
           'ssp370',
           'ssp585')

########################################################################################
### Example full file path construction:

# wbm.path = paste(path.futr, '/', dir.prefix, mods5[1], '_', scens5[1], dir.suffix, '/', sep="")
# > "/net/nfs/saco/raid2/data/WBM_TrANS/NSLCT/version6.2/NSLCT_CanESM2_rcp26_2016_2099_v6.2/"

########################################################################################
### File path to river network files
path.rivnet = '/net/nfs/swift/raid2/data/MERIT/MERIT_Hydro_IHU/15min/MSD_LIVE/'

# River basin IDs
basin.id = rast(paste0(path.rivnet, "MERIT_plus_15min_v1_IDs.asc"))

# Convert basins to shapefiles (ONLY DO THIS ONCE)
# generates 33,173 unique basin polygons

# basin.id.shp = as.polygons(basin.id, 
#                            aggregate=TRUE,
#                            na.rm=TRUE)
# writeVector(basin.id.shp, "data/basin_id/basin_id.shp", overwrite = TRUE)

# Table connecting basin ID values to Sea Basins
# basin_dat = read_delim(paste0(path.rivnet, 'MERIT_plus_15min_v1_IDs.csv'))
# 
# # Select Sea Basin attributes
# sea_dat = basin_dat %>%
#   select(ID, SeaCode, SeaName) %>%
#   distinct(ID, .keep_all = TRUE)
# 
# # Join Sea Basin attributes to vector
# basin_id = merge(
#   basin_id,
#   sea_dat,
#   by.x = "MERIT_plus",
#   by.y = "ID",
#   all.x = TRUE,
#   sort = FALSE
# )
# 
# # Check results
# names(basin_id)
# table(basin_id$SeaName, useNA = "ifany") # produces a summary: number of basins associated with each sea basin
# 
# # Check number of unmatched basins
# sum(is.na(basin_id$SeaName))       # should be 0
# 
# # Save updated vector
# writeVector(
#   basin_id,
#   'data/basin_id/basin_id_with_seabasin.shp',
#   overwrite = TRUE
# )


########################################################################################
### File path to global map shapefiles

# use this shapefile to remove Greenland
path.shp = '/net/home/eos/dgrogan/git_repos/glacier_fate/data/IPCC-WGI-reference-regions/IPCC-WGI-reference-regions-v4.shp'
reg.shp = vect(path.shp)
greenland.mask = reg.shp[reg.shp$Name == 'Greenland/Iceland',]

path.country.shp = '/net/nfs/squam/raid/userdata/dgrogan/data/map_data/FAOCountryBoundaries2012/Adm012a.shp'


########################################################################################
### Plot standards

# Official IPCC AR6 SSP-RCP Palette
ipcc_ssp_colors <- c(
  "ssp119" = "#00a9cf",
  "ssp126" = "#003466",
  "ssp245" = "#f69320",
  "ssp370" = "#df0000",
  "ssp585" = "#980002"
)

# Official IPCC AR5 RCP Color Palette
ipcc_ar5_rcp <- c(
  "rcp26" = "#0000FF", # Bright Blue
  "rcp45" = "#79BCFF", # Sky Blue
  "rcp60" = "#FF822D", # Orange
  "rcp85" = "#FF0000"  # Bright Red
)

# Combine palettes
ipcc_colors <- c("Historical" = "#000000",
                 ipcc_ar5_rcp, 
                 ipcc_ssp_colors)
