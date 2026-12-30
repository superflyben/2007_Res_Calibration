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
- **2016 bench**: 54 points on a different sensor, from a summary workbook. The
  exact date and the sensor's identity are not recorded there. No surface is fitted
  to it yet.

Conductivities from different calibrations are not directly comparable, because
sensors and electronics differ. That is what the scale factor corrects.

# Field samples

`field_samples.csv` pairs fluid samples from vents with what the sensor read at the
time. `4_Scale_Factor.R` uses it to compute each deployment's scale factor.

| Column | Meaning |
|---|---|
| `deployment` | vent and deployment number |
| `sample_time` | when the sample was taken, as precisely as is known |
| `chloride_mmol_kg` | chloride measured in the sample, corrected to zero Mg for the 2000 samples |
| `sensor_temperature_C` | calibrated sensor temperature |
| `sensor_conductivity` | 1/V, before any scale factor |
| `source` | where the values came from |
| `comment` | sample number and notes; EXCLUDED means not used for the factor |
