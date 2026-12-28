# Character strings useful across analysis scripts, including:
  # file paths on local UNH computer system
  # model name character strings
  # scenario name character strings

########################################################################################
# File paths to WBM output on local system

# Historical simulation
path.hist = '/net/nfs/rapid/data/WBM_TrANS/NSLCT/version6/NSLCT_historical_1980_2019_v6'

# CMIP5 and CMIP6 ensemble results
path.futr = '/net/nfs/saco/raid2/data/WBM_TrANS/NSLCT/version6.2'

########################################################################################
# CMIP5 ensemble model names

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
# CMIP6 ensemble model names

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
# File path to river network files

path.rivnet = '/net/nfs/swift/raid2/data/MERIT/MERIT_Hydro_IHU/15min/MSD_LIVE/'
