# Project brief

Read this first when coming back to the project. Update "Where things stand" and
"Next steps" at the end of each working session.

*Last updated: 2027-01-01*

## Goal

A small public app that shares three things:

1. the calibration data,
2. the field data for all available sensor deployments,
3. an easy way to convert in-situ temperature and conductivity from seafloor
   hydrothermal vents into chloride concentration.

It is a demonstration of the process with real data, not a paper. Simplify at every
opportunity.

**Finished means:** someone can open the app, select 1 of the 3 calibration surfaces,
pick an example deployment or upload their own record, get a scale factor from fluid
samples collected before, during or after the deployment of the sensor that collected
the data to be converted, and download the record converted to chloride.

**After the app is finished and hosted:** publish the 2007 calibration surface and the
Bio9 Prime field data in a short paper, limited to the calibration and the data.

## How the calibration works

1. **Calibration surface.** Laboratory measurements link temperature, salinity and
   conductivity. There are three: 2000 JdF, 2007 bench and 2016 bench.
2. **Scale factor.** Electrodes differ between sensors, so a fluid sample of known
   chloride gives one multiplier, *f*, that puts a sensor onto a surface:
   `f = C_surface(sensor temperature, sample chloride) / C_sensor`
   (Larson et al. 2007, GCA, Eq. 2). *f* is only valid for the surface it was
   computed from. Any constant electronics gain is absorbed into it.
3. **Conversion.** Multiply each conductivity by *f*, then read chloride off the
   surface at the measured temperature.

Units: NaCl and chloride in mmol/kg, temperature in deg C, pressure in kgf/cm2,
conductivity in 1/V.

## Where things stand

| Piece | Status |
|---|---|
| Calibration data in one table | Done |
| Surfaces fitted in R | Done, all three |
| Scale factors from fluid samples | Done |
| Static web page | Done: surfaces, comparison, scale factors, single-reading converter |
| Converting a whole sensor record | Not started |
| Test dataset: BARS at Grotto, 2013-14 | Chosen and located; archived result reproduced; file not prepared |
| Field data for the 2000 deployments | Processed records located for 10 deployments, 9 with a usable scale factor (not Puffer); not prepared |
| Bio9 Prime 2004 | Held until the paper; not part of the first release |
| Automated checks | Not started |
| Shiny app | Not started |

## Next steps

1. Prepare the BARS record and its two fluid samples as clean input files in `data/`,
   and document how they were made.
2. Move the calculations into one set of R functions, used by both the scripts and
   the app, and convert the BARS record with them on all three surfaces.
3. Add the automated checks listed below.
4. Build the Shiny app around those functions and publish it on Posit Connect Cloud.
5. Add the records from the 2000 deployments.
6. Write the short paper on the 2007 surface and Bio9 Prime, and add the Bio9 Prime
   record to the app.

## Test dataset: BARS at Grotto

Grotto mound, Main Endeavour Field, Juan de Fuca Ridge, recorded by Ocean Networks
Canada (ONC) from 18 June 2013 to 25 September 2014, every 20 seconds (2.0 million
rows). Published in Xu, Larson, Bemis and Lilley (2017), G-cubed 18, 75-92,
doi:10.1002/2016GC006537. It was presented at EGU in 2015.

- Temperatures run 319-341 C and already carry ONC's thermocouple-junction correction.
  Apply no further correction.
- Conductivity is 1 / (moderate-gain resistivity channel, "Rx1").
- The paper uses June 2013 to January 2014: hourly averages in Figure 4a and a 3-day
  tidal window, 9-12 October 2013, in Figure 4b. The full record comes from ONC.
- Convert to chloride first, then average. Averaging conductivity across a spike and
  then converting gives a wrong chloride.

| Sample | Chloride (mmol/kg) | Sensor T (C) | Sensor conductivity (1/V) | *f*, published method | *f*, 2007 | *f*, 2000 | *f*, 2016 |
|---|---|---|---|---|---|---|---|
| 18 June 2013, before deployment | 497.5 | 332.7 | 1.412 | 1.401 | 1.351 | 3.499 | 1.271 |
| 18 May 2014, during deployment | 435.6 | 335.6 | 1.514 | 1.160 | 1.119 | 2.825 | 1.049 |
| Mean | | | | 1.280 | 1.235 | 3.162 | 1.160 |

"Published method" is the MATLAB cubic surface; the others are the current R fits.
The 2014 chloride was calculated from sodium, not measured.

## Open questions

- **How to apply two samples that disagree:** the 2013 and 2014 factors differ by about
  19% of their mean. Sensor drift is the most likely reason. Proposed: default to the
  mean, as published, show the spread as a band, and let people pick one sample or a
  factor interpolated in time between samples. Interpolating assumes steady drift.
- **How much of the BARS record to include:** proposed are hourly chloride for the whole
  record, plus the 20-second data for 9-12 October 2013, the late March 2014 chloride
  spikes, and the two periods paired with fluid samples.
- **Static page:** keep it or retire it once the Shiny app covers the same ground?

## Decisions

| Date | Decision | Why |
|---|---|---|
| 2027-01-01 | BARS at Grotto is the test dataset | First publicly available dataset put through the calibration. It is the real use case, it has two fluid samples, and nearly all of it falls inside all three surfaces |
| 2027-01-01 | Include only portions of the BARS record, citing ONC as the source of the full record | It is already public there, and 2 million rows are too many for the app |
| 2027-01-01 | Bio9 Prime waits until the app is hosted, then is published in a short paper with the 2007 surface | The field data are not yet published |
| 2027-01-01 | When Bio9 Prime is added, publish it already cleaned, with the linear temperature correction `T * 0.9931 + 1.8955` | Its fixes are specific to that instrument, and the archived result uses the linear correction |
| 2027-01-01 | Host on Posit Connect Cloud, free plan | The repository is already public, which that plan needs |
| 2027-01-01 | Keep project structure in this file, not in spec-kit | The project is small and has one developer. Reconsider if others join or several large features are planned |
| 2026-12-29 | Build the app in R Shiny, not as a static page | Keeps the calculations in R, with no second version in JavaScript |
| 2026-12-29 | One table for all calibrations, one for fluid samples | Simplest structure that works |
| 2026-12-29 | Fit all surfaces in R from the published table | Anyone can rebuild them without MATLAB |
| 2026-09-14 | Each surface uses the fit its own data warrants | The datasets are sampled differently, so one shared method would bias the comparison |
| 2026-09-14 | Linear interpolation for the 2007 surface | Cubic overshoots on data this sparse |

## Known limits

- **Surface coverage.** 2007 spans 202-395.5 C and 100-1500 mmol/kg; 2000 spans
  104-382 C and 54-634; 2016 spans 100-350 C and 100-1000. Readings outside a surface
  return nothing and are not extrapolated. BARS fits all three
  except for brief chloride spikes: of 2.0 million published values, 1,225 are above
  the 2000 limit of 634 and 223 above the 2016 limit of 1000. Bio9 Prime can only
  use 2007.
- **_f_ depends on the fit.** Each factor is right only with its own surface. BARS gives
  1.280 on the MATLAB cubic surface and 1.235 on the R linear fit of the same data.
- **Absolute values and variability are different questions.** For BARS the choice of *f*
  moves chloride by roughly 10% either way. Variability often matters more, and there
  the surface counts: over 9-12 October 2013 the chloride range (5th to 95th percentile
  of 15-minute means) is 1.40 mmol/kg on the 2007 surface, 1.25 on 2016 and 1.05 on
  2000. The effect depends on which part of the surface the data fall on.
- **Hottest part of the 2007 surface.** The 395.5 C points were corrected from a
  higher pressure, not measured directly. This matters for Bio9 Prime, not for BARS.
- **Comparing sensors.** One factor brings the 2000 surface onto the 2007 one to about
  7% RMS, with a small drift with salinity that is not explained.

## Automated checks to build

- Scale factors match known values: the BARS table above, and for example mq1 0.5256 on
  the 2007 surface and 1.3813 on the 2000 surface.
- Measured calibration points convert back to their own salinity.
- Readings outside a surface return `NA`.
- The converted BARS record matches the published one. In a trial on 994 points spread
  over the record, every point converted on all three surfaces. Differences from the
  published chloride, in mmol/kg:

  | Surface | Median | RMS | Largest |
  |---|---|---|---|
  | 2007 | -0.2 | 3.0 | 8.0 |
  | 2000 | -3.2 | 5.7 | 14.4 |
  | 2016 | -0.1 | 3.9 | 15.0 |

## Where to find things

| File | Purpose |
|---|---|
| `data/` | Calibration points and fluid samples; see `data/README.md` |
| `1_`, `2_`, `2b_Read_*.R` | Read each calibration and fit its surface |
| `3_Compare_Surfaces.R` | Compare the 2000 and 2007 surfaces |
| `4_Scale_Factor.R` | Scale factors, and conductivity to chloride |
| `5_Build_App.R`, `app/` | Build the static page |
| `matlab/` | Earlier MATLAB build of the 2000 surface, kept for reference |

To rebuild everything, run `5_Build_App.R` from the repository root.
