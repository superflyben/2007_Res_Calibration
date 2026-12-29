# 2000 Juan de Fuca calibration data

Five isohalines from the bench calibration (9-10 December 2002) used for the 2000
Juan de Fuca deployments, 20 points total. Fourteen are measurements. The other six
(272 and 634 mmol/kg at 104, 200 and 299 deg C) were interpolated from surrounding
data, as stated in the caption of Fig. 4 in the paper cited below.

The same points are in `../calibration_data.csv`, which is the table to use. These
files are the originals, kept for reference; `matlab/Build_2000_Surface.m` reads them.

Columns are unlabelled in the original files:

1. NaCl concentration, **mol/kg** (note: mol, not mmol -- multiply by 1000 to match
   the 2007 data)
2. Temperature, deg C
3. Conductivity, 1/V

Pressure is 220 bar, except the 382 deg C block which was run at 300 bar.

Source: the calibration behind

> Larson, B. I., Olson, E. J. and Lilley, M. D. (2007), "In situ measurement of
> dissolved chloride in high temperature hydrothermal fluids", *Geochimica et
> Cosmochimica Acta*. doi:10.1016/j.gca.2007.02.013

Copied verbatim from `Udub/Modeling/3rdTSfit/`, where they are consumed by
`TSfit3.m` via `readlarson.m`. `TSfit3.m` builds its surface by spline-interpolating
each isohaline along temperature (`interpmmlarson.m`, 10000 points) and then gridding
with `gridfit` at 200x200.
This project uses the same spline step, then straight lines between isohalines; see
`2_Read_2000_Calibration_Data.R`.
