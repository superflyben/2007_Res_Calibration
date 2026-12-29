# Calibration data

`calibration_data.csv` holds the laboratory calibrations of the resistivity
sensors, one row per point. Pick a calibration by its `source`.

| Column | Meaning |
|---|---|
| `temperature_C` | deg C |
| `pressure_kgf_cm2` | kgf/cm2; blank for interpolated points |
| `NaCl_mmol_kg` | NaCl concentration, mmol/kg |
| `conductivity` | 1/V, the reciprocal of the sensor voltage |
| `date_collected` | when the bench run was done |
| `source` | which calibration the row belongs to |
| `comment` | see below |

Two words at the start of a comment have a fixed meaning:

- **EXCLUDED**: a real reading that is published here but not used in the fit.
- **CALCULATED**: used in the fit, but derived from other readings, not measured.

The calibrations:

- **2000 JdF**: used for the 2000 Juan de Fuca deployments and published in
  Larson, Olson and Lilley (2007), doi:10.1016/j.gca.2007.02.013. The bench run
  itself was done on 9-10 December 2002.
- **2007 bench**: 19 April 2007, Physics '07 Sensor #1.

Conductivities from different calibrations are not directly comparable, because
sensors and electronics differ. That is what the scale factor corrects.
