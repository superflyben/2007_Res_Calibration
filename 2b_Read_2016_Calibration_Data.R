# Script to read in the 2016 calibration data and fit its surface
#
# A third calibration, on a different sensor. Unlike the other two it is a
# complete grid -- 9 temperatures by 6 salts, every combination measured -- so it
# needs no spline and no triangulation: the surface is straight lines between
# neighbouring readings, along temperature and then along salt.
#
# The data is used as measured. The 290 C readings sit above both 275 and 300 C
# at every salt; nothing is known that would justify changing or dropping them,
# and this fit passes through them exactly.

library(tidyverse)

cal16 <- read_csv("data/calibration_data.csv", col_types = "ddddccc") %>%
    filter(source == "2016 bench",
           !str_starts(coalesce(comment, ""), "EXCLUDED")) %>%
    rename(Temperature_C = temperature_C, C = conductivity) %>%
    arrange(NaCl_mmol_kg, Temperature_C)

T_16 <- sort(unique(cal16$Temperature_C))
S_16 <- sort(unique(cal16$NaCl_mmol_kg))
stopifnot(nrow(cal16) == length(T_16) * length(S_16))   # a complete grid

# z16[i, j] = conductivity at T_16[i], S_16[j]
z16 <- matrix(cal16$C, nrow = length(T_16), ncol = length(S_16))

# Conductivity at paired temperatures and salts; NA outside the measured range
conductivity_2016 <- function(T, S) {
    map2_dbl(T, S, function(t, s) {
        at_T <- apply(z16, 2, function(column) approx(T_16, column, xout = t)$y)
        if (anyNA(at_T)) NA_real_ else approx(S_16, at_T, xout = s)$y
    })
}

message(sprintf("2016 bench: %d points, T %.0f-%.0f C, S %.0f-%.0f mmol/kg",
                nrow(cal16), min(T_16), max(T_16), min(S_16), max(S_16)))
