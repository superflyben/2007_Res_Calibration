# Script to read in the 2000 Juan de Fuca calibration data and its surface
#
# This is the second of the two calibrations being compared. It is an independent
# experiment on a different sensor: 5 isohalines (constant salt, varying
# temperature) against the 2007 run's 6 isotherms, 20 points against 34, and a
# much narrower salt range. See data/2000_JdF/SOURCE.md for provenance.
#
# The two surfaces are deliberately NOT built with the same algorithm. Each is
# fitted the way its own data warrants:
#
#   2007 -> R, interp::interp on the measured points (1_Read_Calibration_Data.R)
#   2000 -> R, spline along temperature then linear across salt (this script)
#
# The 2000 data has four measured temperatures per isohaline spanning a C(T)
# curve that plateaus near 300 C and falls away sharply above ~350 C. Forcing it
# through plain interpolation on the raw points does not just add noise, it adds
# a one-directional error: straight-lining the 300->382 gap underestimates C by
# 12-28% through the plateau (measured by removing the 2007 350 C point and
# reconstructing it the same way). The original fit handled this with a spline
# pre-pass along temperature, and that machinery is reused rather than replaced.
#
# The fit replaces an earlier one made in Matlab (matlab/Build_2000_Surface.m, kept
# for reference), which used the same spline but gridded with cubic griddata. The
# two agree to 1.1% at worst and 0.05% at the median on the grid of record, and
# the scale factor in script 3 is 0.3731 rather than 0.3732.

# Housekeeping ------------------------------------------------------------

library(tidyverse)

# Read in the measured points ---------------------------------------------

# Same table as the 2007 run, filtered by `source`.
cal00 <- read_csv("data/calibration_data.csv", col_types = "ddddccc") %>%
    filter(source == "2000 JdF",
           !str_starts(coalesce(comment, ""), "EXCLUDED")) %>%
    rename(Temperature_C = temperature_C, C = conductivity) %>%
    arrange(NaCl_mmol_kg, Temperature_C)

message(sprintf("2000 JdF: %d points, %d isohalines at %s mmol/kg",
                nrow(cal00),
                n_distinct(cal00$NaCl_mmol_kg),
                paste(sort(unique(cal00$NaCl_mmol_kg)), collapse = ", ")))
message(sprintf("  T %.1f-%.1f C, C %.3f-%.3f",
                min(cal00$Temperature_C), max(cal00$Temperature_C),
                min(cal00$C), max(cal00$C)))

# Fit the surface ---------------------------------------------------------

# Two steps, both on the points above:
#   1. within each isohaline, a cubic spline of conductivity against temperature
#   2. at each temperature, straight lines between neighbouring isohalines
# Neither step extrapolates: a node is NA if its temperature is outside an
# isohaline that it needs, or its salt is outside the measured range. That is what
# lets the comparison in script 3 be masked honestly.
isohalines <- split(cal00, cal00$NaCl_mmol_kg)
isohaline_salt <- as.numeric(names(isohalines))

# Returns z[i, j] = f(T_out[i], S_out[j])
fit_2000 <- function(T_out, S_out) {
    C_along_T <- sapply(isohalines, function(d) {
        C <- spline(d$Temperature_C, d$C, xout = T_out, method = "fmm")$y
        C[T_out < min(d$Temperature_C) | T_out > max(d$Temperature_C)] <- NA
        C
    })
    C_along_T <- matrix(C_along_T, nrow = length(T_out))   # a single T gives a vector
    z <- matrix(NA_real_, length(T_out), length(S_out))
    for (i in seq_along(T_out)) {
        ok <- is.finite(C_along_T[i, ])
        if (sum(ok) >= 2) {
            z[i, ] <- approx(isohaline_salt[ok], C_along_T[i, ok], xout = S_out)$y
        }
    }
    z
}

# On the grid of record, the same nodes as the 2007 surface
T_grid_00 <- seq(202, 395.5, length.out = 20)
S_grid_00 <- seq(100, 1500, length.out = 20)
z00 <- fit_2000(T_grid_00, S_grid_00)

n_finite <- sum(is.finite(z00))
message(sprintf("2000 surface on the grid of record: %d of %d nodes finite (%.0f%%)",
                n_finite, length(z00),
                100 * n_finite / length(z00)))

covered <- which(is.finite(z00), arr.ind = TRUE)
message(sprintf("  covering T %.1f-%.1f C, S %.0f-%.0f mmol/kg",
                min(T_grid_00[covered[, 1]]), max(T_grid_00[covered[, 1]]),
                min(S_grid_00[covered[, 2]]), max(S_grid_00[covered[, 2]])))

# The dense surface over the data's own range, for plotting the 2000 surface on
# its own rather than on the (much larger) grid of record.
T_nat_00 <- seq(min(cal00$Temperature_C), max(cal00$Temperature_C), length.out = 200)
S_nat_00 <- seq(min(cal00$NaCl_mmol_kg), max(cal00$NaCl_mmol_kg), length.out = 200)
z00_nat <- fit_2000(T_nat_00, S_nat_00)

# Caveat ------------------------------------------------------------------

# Pressure is not constant across this experiment: 220 bar except the 382 C
# block, which ran at 300 bar, where the 2007 run sat near 256 kgf/cm2
# throughout. The two calibrations are therefore not at matched pressure at the
# top of the temperature range.
