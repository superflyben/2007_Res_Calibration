# Project specification

Read this first when coming back to the project. It says what we are building, what we
are leaving out, and how we know each part is done. If the code and this file disagree,
fix one of them before going on.

*Status: approved 2027-01-01*

## Purpose

One public home for the data and code from 26 years of work with BARS (Benthic and
Resistivity Sensors) at seafloor hydrothermal vents. It includes an app that shares:

1. the calibration data,
2. the field data for all available sensor deployments,
3. an easy way to convert temperature and conductivity into chloride concentration.

**Finished means:** someone can open the app, select 1 of the 3 calibration surfaces,
pick an example deployment or upload their own record, get a scale factor from fluid
samples collected before, during or after the deployment of the sensor that collected
the data to be converted, and download the record converted to chloride.

## Current step

| Step | Status |
|---|---|
| 1. Rename and move the repository | Done |
| 2. Write this specification | Done |
| 3. Reorganize the repository | **Next** |
| 4a. Calibration data page | Not started |
| 4b. Field data page | Not started |
| 4c. Convert page | Not started |
| 4d. Publish on Posit Connect Cloud | Not started |
| 5. Add the remaining data | Not started |
| 6. Short paper: 2007 surface and Bio9 Prime data | After the app is hosted |

**How we work:** one step at a time, each approved before the next starts. New ideas go
in "Later", not into the current step.

## Words we use

These names are used everywhere: page text, file names and code.

| Name | Meaning |
|---|---|
| **BARS** | The sensor package, in any version. Every deployment used one, so it never names a deployment |
| **Deployment** | One period with a sensor in one vent, named by vent and dates: "Grotto, June 2013 to September 2014" |
| **Lab points** | Conductivity measured in the lab at known temperature and salinity |
| **Calibration surface** | The fit through one set of lab points: 2000, 2007 or 2016 |
| **Sensor record** | Temperature and conductivity over time from one deployment |
| **Fluid sample** | Water collected at the vent, with its chloride concentration |
| **Scale factor** | The one number that puts a field sensor onto a surface |
| **Converted chloride** | The result |

Lab points, fluid samples and sensor records each keep one color and marker throughout.

## The app

Three pages and an About page. Lab data and field data meet only on the Convert page.

### Page 1. Calibration data: what was measured in the lab?

- Choose one surface. See it in 3D with its lab points.
- Points used in the fit but not measured directly look different from measured ones.
- A short note: date, temperature and salinity range, how it was fitted.
- Download the lab points.
- **Not here:** fluid samples, sensor records, scale factors, comparing surfaces.
- **Done when:** all three surfaces display, and each download matches
  `data/calibration_data.csv`.

### Page 2. Field data: what was measured at the vents?

- Choose a deployment. See temperature and conductivity over time, as two stacked plots.
- Fluid samples are marked at their collection time and listed in a table.
- Choose a close-up, where one exists.
- A short note: vent, dates, source, citation, link to the full record.
- Download the sensor record and the fluid samples.
- **Not here:** chloride from the sensor, surfaces, scale factors.
- **Done when:** both first deployments (Grotto 2000 and Grotto 2013-14) display from the
  same file format, with no code written for either one.

### Page 3. Convert: what was the chloride?

Four choices, in order, each visible on the page:

1. **Record:** a deployment, or an uploaded CSV.
2. **Surface:** 2000, 2007 or 2016. The page says how much of the record it covers.
3. **Scale factor:** mean of the samples (default), one sample, or your own number. For
   an uploaded record, type in each sample's chloride, sensor temperature and sensor
   conductivity.
4. **Result:** chloride over time with the fluid samples marked, and a shaded band
   showing the spread between samples. Download it.

- The download includes the surface and scale factor used.
- Readings outside the surface stay blank and are counted, never extrapolated.
- **Done when:** the checks below pass, and someone who has not seen the app can convert
  a record without help.

### About page

How the method works, how each surface was fitted, citations, and a link to this
repository.

## Data files

| File | One row is | Columns |
|---|---|---|
| `data/calibration_data.csv` | a lab point | as now |
| `data/field_samples.csv` | a fluid sample paired with a sensor reading | as now |
| `data/deployments.csv` | a deployment | deployment, vent, start, end, interval, source, citation, full_record_url |
| `data/records/<deployment>.csv` | a sensor reading | time (UTC), temperature_C, conductivity (1/V, no scale factor) |

- Uploads use the same columns as a record. `time` is optional.
- `<deployment>` is the vent and start month, such as `grotto_2013-06`. The old codes in
  `field_samples.csv` (`grotto1`, `mq2` and so on) change to this form in step 3, with
  the old code kept in the comment.
- Corrections specific to one instrument are made before a record gets here, by a script
  in `data-raw/`.
- Close-ups are extra record files named `<deployment>_<name>.csv`.
- Files too large for GitHub go in a public Dropbox folder, linked from
  `deployments.csv`.

### First two deployments

**Grotto, June 2013 to September 2014** (`grotto_2013-06`)**.** Recorded by Ocean Networks Canada (ONC)
every 20 seconds, 2.0 million rows. Published in Xu, Larson, Bemis and Lilley (2017),
G-cubed 18, 75-92, doi:10.1002/2016GC006537.
- Include hourly medians of the whole record. Medians, because averaging conductivity
  across a spike and then converting gives a wrong chloride.
- Close-ups at 20 seconds: 9-12 October 2013 (tides, as in the paper's Figure 4b) and
  the late March 2014 chloride spikes.
- Link to ONC for the full record.
- Temperatures already carry ONC's correction. Apply no other.

**Grotto, June 2000** (`grotto_2000-06`, formerly `grotto1`)**.** 7,045 readings over 10 days. Same hydrothermal mound, different sensor.
Published in Larson, Olson and Lilley (2007), doi:10.1016/j.gca.2007.02.013.
- The surviving file has conductivity already multiplied by 0.7723. Divide it back out.
- Too hot (358-360 C) for the 2016 surface, so it also tests that message.

## Repository layout

```
app.R          starts the app
R/             calculations, plus one file per page
data/          the files above
data-raw/      scripts that make them from the original archives
tests/         the checks below
archive/       old R scripts, MATLAB, static page, sensor comparison
```

MATLAB scripts are copied into `archive/matlab/`, never moved, with a README giving each
one's original path and purpose. All calculations live once, in `R/`.

## Checks

- The three surfaces give the same values after the reorganization as before it.
- Lab points convert back to their own salinity.
- Readings outside a surface return blank.
- Scale factors match:

  | Deployment | 2007 | 2000 | 2016 |
  |---|---|---|---|
  | Grotto 2013-14, 2013 sample | 1.3506 | 3.4988 | 1.2711 |
  | Grotto 2013-14, 2014 sample | 1.1190 | 2.8246 | 1.0491 |
  | Grotto 2013-14, mean | 1.2348 | 3.1617 | 1.1601 |
  | Grotto June 2000, mean | 0.3084 | 0.7738 | outside |

- Grotto 2013-14 on the 2007 surface matches the published chloride: RMS within 5 mmol/kg, largest
  difference within 10. A trial on 994 readings gave 3.0 and 8.0.
- Grotto June 2000 on the 2000 surface matches its published chloride. Limit to be set when it is
  first run.

## Known limits

- **Coverage.** 2007: 202-395.5 C, 100-1500 mmol/kg. 2000: 104-382 C, 54-634. 2016:
  100-350 C, 100-1000. A few spikes in the Grotto
  2013-14 record go past the 2000 and 2016 limits.
- **A scale factor belongs to one surface and one fit.** Grotto 2013-14 gives 1.280 on the
  original MATLAB surface and 1.235 on the R fit of the same lab points.
- **The two Grotto 2013-14 samples disagree by about 19%,** most likely from sensor drift. That
  moves absolute chloride by roughly 10% either way. The 2014 chloride was calculated
  from sodium, not measured.
- **Surface choice changes variability.** Over 9-12 October 2013 the chloride range is
  1.40 mmol/kg on 2007, 1.25 on 2016 and 1.05 on 2000.

## Later

- A fourth page comparing the calibration surfaces.
- A scale factor that changes over time, to account for sensor drift.
- The other 2000 deployments (step 5), then Bio9 Prime once its paper is ready. Bio9
  Prime uses the linear temperature correction `T * 0.9931 + 1.8955`.
- A permanent data archive with a DOI, since Dropbox links can break.

## Decisions

| Date | Decision | Why |
|---|---|---|
| 2027-01-01 | Three pages: Calibration data, Field data, Convert | Each answers one question, and data types stay separate |
| 2027-01-01 | The surface comparison is not in the first version | It is research, not sharing or converting data |
| 2027-01-01 | Deployments are named by vent and dates; BARS means only the sensor package | Every deployment used a version of BARS |
| 2027-01-01 | Repository renamed `bars_calibration` and moved out of Dropbox | It covers more than the 2007 calibration |
| 2027-01-01 | Grotto 2013-14 is the test record; Bio9 Prime waits for its paper | Grotto 2013-14 is public and published; Bio9 Prime is not yet published |
| 2027-01-01 | Include portions of the Grotto 2013-14 record and cite ONC for the rest | It is already public there and too large for the app |
| 2027-01-01 | Large files go in a public Dropbox folder | GitHub is not suited to them |
| 2027-01-01 | Posit Connect Cloud, free plan | It needs a public repository, which this is |
| 2026-12-29 | R Shiny rather than a static page | Calculations stay in R only |
| 2026-12-29 | One table for lab points, one for fluid samples | Simplest structure that works |
| 2026-09-14 | Each surface uses the fit its own data warrants | The lab runs were sampled differently |
| 2026-09-14 | Linear interpolation for the 2007 surface | Cubic overshoots on data this sparse |
