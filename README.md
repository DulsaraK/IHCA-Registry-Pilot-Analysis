# In-Hospital Cardiac Arrest (IHCA) Registry Pilot — Sri Lanka

## Project overview

The primary objective of the pilot study was to assess the feasibility of establishing an in-hospital cardiac arrest (IHCA) registry in Sri Lanka. Data were collected and managed using REDCap (Research Electronic Data Capture), and statistical analysis was performed in R.

My role in the pilot involved developing an R-based workflow for descriptive statistical analysis and data quality assessment of event-based clinical registry data. The analysis covered record linkage, documentation completeness, clinical characteristics, resuscitation process measures, resuscitation duration and clinical outcomes. These analyses were conducted to assess whether clinically relevant indicators could be derived from the available registry data, identify gaps in documentation and inform improvements before wider registry implementation.

The pilot was not designed to evaluate the quality of hospital care or compare hospital performance. Incomplete outcome capture, data quality issues, limited site coverage and the absence of risk adjustment constrain such interpretations.

Drawing on my experience in the pilot study, I developed this synthetic-data demonstration to showcase the statistical programming, data quality assessment and reproducible reporting skills applied during the project. The workflow follows a REDCap-style event structure and incorporates internationally established IHCA clinical variables and reporting conventions.

This repository forms part of my personal research portfolio and does not constitute an official publication of the pilot study. To protect confidentiality, the original clinical dataset, report, data dictionary and numerical findings are not included. All synthetic identifiers, hospitals, dates, values, distributions and missingness rates are fictional and independent of actual registry observations. The synthetic results are intended for methodological demonstration rather than clinical inference.

## Interactive analysis report

[View the full statistical analysis report](https://dulsarak.github.io/IHCA-Registry-Pilot-Analysis/reports/IHCA_Synthetic_Report.html)

The report includes 21 statistical tables, two visualisations,
data quality assessments and expandable R code.

## Repository structure

|File|Purpose|
|-|-|
|`R/schema.R`|Demonstration schema, factor levels, date-time parsing and follow-up selection|
|`R/generate_synthetic_data.R`|Reproducible generation of the synthetic registry and scenario manifest|
|`R/validate_synthetic_data.R`|Validation of data structure, analytical branches and engineered data-quality scenarios|
|[`docs/analysis_coverage.md`](docs/analysis_coverage.md)|Analytical methods, synthetic test scenarios and methodological refinements|
|[`docs/data_dictionary.md`](docs/data_dictionary.md)|Synthetic variable definitions and coding conventions|
|`data/`|Generated synthetic dataset and validation outputs|
|`analysis/IHCA_Registry_Analysis.Rmd`|Full synthetic-data analysis adapted from the pilot workflow|
|`render_report.R`|Render the HTML report from the repository root|
|`docs/methodological_notes.md`|Definitions, denominators, and validation status|
|`figures/`|Synthetic analysis figures|
|[`reports/IHCA_Synthetic_Report.html`](reports/IHCA_Synthetic_Report.html)|Rendered HTML report (download and open in a browser)|

## Synthetic data design

The synthetic dataset was designed to reproduce the event-based structure of the original REDCap export, including hospital details, procedure and follow-up arms, and repeated follow-up instances. The dataset was generated using a fixed random seed and contains 500 fictional cardiac arrest cases across four fictional hospitals.

The first 99 case identifiers include targeted scenarios, while the remaining records provide background variation. Twenty cases lack follow-up records, and 16 additional repeat follow-up rows are included. These numbers are demonstration settings and are independent of the original registry data.

The targeted scenarios reflect the types of data-quality challenges encountered during the pilot study, including missing and explicitly unknown values, repeated follow-ups, incomplete clinical documentation, rhythm-specific process measures, implausible resuscitation durations and potential timestamp entry discrepancies.

These scenarios were incorporated to demonstrate the analytical procedures used to assess data completeness, consistency and the feasibility of deriving clinically relevant indicators from the registry.

## Reproduce the synthetic dataset

Generation and validation use base R. Set the working directory to the repository root and run the following commands in R or RStudio:

```r
source("R/generate_synthetic_data.R")
source("R/validate_synthetic_data.R")
```

Alternatively, run these commands in a terminal from the repository root:

```sh
Rscript R/generate_synthetic_data.R
Rscript R/validate_synthetic_data.R
```

The scripts produce the following files in `data/`:

* `synthetic_registry.csv`: event-based synthetic registry export.
* `synthetic_validation_manifest.csv`: targeted scenarios, synthetic record identifiers and expected handling.
* `synthetic_duration_audit.csv`: timestamp audit using the latest follow-up for each case.
* `synthetic_validation_results.csv`: results of the predefined validation checks.

## Analytical approach

The descriptive analyses were conducted to assess the availability, completeness and consistency of the fields required for routine registry reporting. Outcome-specific denominators and documentation gaps were examined to identify areas requiring improvement before wider implementation.

The original workflow included selection of the latest repeated follow-up, linkage of procedure and follow-up information, descriptive summaries and assessment of documentation completeness. Resuscitation duration was calculated from recorded start and stop times. The original analysis retained durations greater than zero and no greater than 480 minutes; the synthetic demonstration preserves this analytical rule rather than treating it as a universal clinical validity threshold.

The timestamp audit also identifies durations exceeding 24 hours and equality between CPR stop and death or discharge timestamps. These coincidences are review flags, not automatic exclusions: CPR cessation and death pronouncement may legitimately share a recorded time. The known 12-hour shifts in the synthetic scenarios are intentionally introduced entry errors; comparable discrepancies in clinical records require verification rather than automatic correction.

## Validation

The synthetic dataset was validated against 40 predefined checks covering record structure, linkage, categorical coding, missingness, timestamp discrepancies, clinical subgroup representation and analytical eligibility criteria. All 40 checks passed.

The R Markdown report was subsequently rendered using the validated synthetic dataset. Resuscitation process measures, outcome-specific denominators, duration calculations, exclusion criteria and outcome documentation summaries were cross-checked against the synthetic records.

The report contains 21 statistical tables, two visualisations, expandable R code and session information to support reproducibility.

## Render the analysis report

From the repository root, install the analysis dependencies if needed:

```r
install.packages(c("rmarkdown", "knitr", "dplyr", "gtsummary", "ggplot2", "tidyr",
                   "forcats", "tibble", "scales", "lubridate", "labelled", "gt", "glue"))
```

RStudio includes Pandoc; a separate Pandoc installation may be required outside RStudio. After generating the synthetic CSVs and passing the validation checks, run:

```r
source("render_report.R")
```

This produces `reports/IHCA_Synthetic_Report.html` and saves the synthetic figures in `figures/`. The report contains expandable R code and session information. The rendering script stops if an error occurs.

## Data confidentiality

The synthetic schema follows the conventions needed for the analytical demonstration; it is not a reproduction of the official REDCap data dictionary. Additional synthetic fields support separate arrest-cause and timestamp comparison checks. Publication of any registry-specific field names or labels remains subject to applicable data governance and permissions.

**Dulsara Kahapolage** | Statistical Data Analyst — IHCA Registry Pilot

