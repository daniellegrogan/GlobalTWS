# Convert water mass in Gigatons (Gt) to Sea Level Equivalent (mm)

gt_to_sle <- function(gt, 
                      ocean_area_km2 = 3.618e8){
  
  # Calculate sea level equivalent in meters 
  sle_m  = (gt * 1e9) / (ocean_area_km2 * 1e6)
  
  # convert meters to millimeters
  sle_mm = sle_m * 1000
  
  return(sle_mm)
}
