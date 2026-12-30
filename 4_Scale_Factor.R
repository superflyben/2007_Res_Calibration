# Script to compute the scale factor for a deployment from its fluid samples
#
# Conductivity depends partly on electrode surface area, which differs between
# sensors. Pairing a fluid sample of known chloride with what the sensor read at
# the time gives the factor that puts the sensor onto a calibration surface
# (Larson et al. 2007, GCA, Eq. 2):
#
#   f = C_surface(sensor temperature, sample chloride) / C_sensor
#
# A deployment's factor is the mean over its samples. This is a port of
# scalefactor.m and findconc.m, which did the same job in Matlab.
#
# f only means something for the surface it was computed from, so both functions
# take the surface as an argument and scale_factor() records its name.

# Housekeeping ------------------------------------------------------------

library(interp)
library(tidyverse)

if (!exists("cal07_no_dup")) source("1_Read_Calibration_Data.R")
if (!exists("fit_2000")) source("2_Read_2000_Calibration_Data.R")
if (!exists("conductivity_2016")) source("2b_Read_2016_Calibration_Data.R")

# Surfaces ----------------------------------------------------------------

# A surface is a name, a function giving conductivity at paired temperatures and
# salts, and the salt range it covers. Conductivity is NA outside the data.
surfaces <- list(
    `2007 bench` = list(
        name = "2007 bench",
        conductivity = function(T, S) {
            interp(x = cal07_no_dup$Temperature_C, y = cal07_no_dup$NaCl_mmol_kg,
                   z = cal07_no_dup$C, xo = T, yo = S, output = "points")$z
        },
        salt_range = range(cal07_no_dup$NaCl_mmol_kg)),
    `2000 JdF` = list(
        name = "2000 JdF",
        conductivity = function(T, S) {
            map2_dbl(T, S, function(t, s) fit_2000(t, s)[1, 1])
        },
        salt_range = range(cal00$NaCl_mmol_kg)),
    `2016 bench` = list(
        name = "2016 bench",
        conductivity = conductivity_2016,
        salt_range = range(cal16$NaCl_mmol_kg))
)

# Functions ---------------------------------------------------------------

# Salt from temperature and (already scaled) conductivity: slice the surface at
# that temperature and read the curve backwards.
salt_from_conductivity <- function(T, C, cal) {
    S <- seq(cal$salt_range[1], cal$salt_range[2], length.out = 100)
    map2_dbl(T, C, function(t, c) {
        curve <- cal$conductivity(rep(t, length(S)), S)
        ok <- is.finite(curve)
        if (sum(ok) < 2 || !is.finite(c)) return(NA_real_)
        approx(curve[ok], S[ok], xout = c)$y
    })
}

# One row per sample, with its own f, the deployment mean, and the chloride the
# scaled sensor reading converts back to. All NA when any of the samples is outside
# the surface: a mean over the rest would be a different quantity.
scale_factor <- function(samples, cal) {
    samples %>%
        filter(!str_starts(coalesce(comment, ""), "EXCLUDED")) %>%
        mutate(surface = cal$name,
               f = cal$conductivity(sensor_temperature_C, chloride_mmol_kg) /
                   sensor_conductivity) %>%
        group_by(deployment) %>%
        mutate(n = n(), f_mean = mean(f), f_range = max(f) - min(f)) %>%
        ungroup() %>%
        mutate(chloride_calc = salt_from_conductivity(
            sensor_temperature_C, sensor_conductivity * f_mean, cal))
}

# Apply to the published samples ------------------------------------------

field_samples <- read_csv("data/field_samples.csv", col_types = "ccdddcc")
scale_factors <- map_dfr(surfaces, function(s) scale_factor(field_samples, s))

message("\nScale factor by deployment and calibration surface:")
scale_factors %>%
    distinct(deployment, surface, n, f_mean) %>%
    pivot_wider(names_from = surface, values_from = f_mean) %>%
    mutate(across(where(is.double), function(x) round(x, 4))) %>%
    as.data.frame() %>%
    print(row.names = FALSE)
