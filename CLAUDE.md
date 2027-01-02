# CLAUDE.md

Start with `PROJECT.md`. It is the specification: what is being built, the current step,
the decisions made, and what is deliberately left out.

## Working rules

- Work on the current step only. Get approval before starting the next one.
- Put new ideas in "Later" in `PROJECT.md`. Do not add them to the current step.
- Update the status table and decisions in `PROJECT.md` at the end of each session.
- Ask only what blocks the current step, and recommend an answer.
- Use the names in "Words we use" in page text, file names and code.
- BARS is the sensor package used in every deployment. Name a deployment by its vent and
  dates, never as "BARS".

## This repository is public

- Do not add manuscript drafts, peer reviews or correspondence.
- Do not add the Bio9 Prime sensor record until its paper is ready.
- Copy from the original archives, never move or edit them. Record the original path.

## Code

- R, with `interp`, `plotly` and `tidyverse`. Run scripts from the repository root.
- Until step 3 is done, `5_Build_App.R` rebuilds everything. An unchanged
  `app/Calibration_App.html` afterwards means the results did not change.
- Do not run two of these scripts at once: script 1 rewrites the same output file.
- Conductivity is 1/V, NaCl and chloride are mmol/kg, temperature is deg C.
- Each calculation exists once. Do not repeat one inside a page.
