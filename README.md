# In-Hospital Cardiac Arrest (IHCA) Registry — Pilot Data Analysis

## Project overview

This project involved the statistical analysis of pilot data from a multicentre in-hospital cardiac arrest (IHCA) registry in Sri Lanka. The analysis aimed to characterise the registry cohort, describe resuscitation practices and clinical outcomes, and identify data quality issues to inform subsequent registry development.

## My contribution

As a statistical data analyst, I developed an R-based analytical and reporting workflow for longitudinal REDCap registry records, including data cleaning, linkage of procedure and follow-up records, descriptive statistical analysis, data visualisation, and automated reporting using R Markdown.

## Analytical workflow

| Component | Analysis |
| --- | --- |
| Data preparation | Separation of hospital and patient records, reconciliation of repeated follow-up entries, and linkage of procedure and follow-up records. |
| Cohort characterisation | Demographics, pre-existing comorbidities, illness categories, and baseline neurological status. |
| Cardiac arrest characteristics | Arrest location and timing, initial cardiac rhythm, and activation of the resuscitation team. |
| Resuscitation process measures | Defibrillation, adrenaline administration, airway interventions, and return of spontaneous circulation (ROSC), using measure-specific denominators. |
| Resuscitation duration | Derivation of duration from recorded timestamps, screening for implausible values, and descriptive summaries stratified by ROSC status. |
| Clinical outcomes | Survival to discharge, neurological status assessed using the Cerebral Performance Category (CPC) scale, and post-resuscitation care. |
| Data quality assessment | Evaluation of missing and unknown values, follow-up completeness, duplicate records, and timestamp inconsistencies. |

## Statistical methods

- Descriptive statistics, including means and standard deviations, medians and interquartile ranges, and frequencies and percentages.
- Stratified summaries of resuscitation processes and clinical outcomes.
- Measure-specific denominator definitions and explicit reporting of missing or unknown information.
- Data validation checks to identify records requiring clinical review.
- Automated generation of structured statistical tables and figures.

## Tools and technologies

- **R** — statistical analysis and data processing
- **REDCap** — source registry data structure
- **dplyr, tidyr, forcats, lubridate** — data transformation and cleaning
- **gtsummary, gt, kableExtra** — statistical tables
- **ggplot2** — data visualisation
- **R Markdown, knitr, bookdown** — automated statistical reporting

## Data confidentiality and repository status

The registry contains confidential clinical information. To protect patient privacy and comply with applicable data-sharing restrictions, no patient-level data, original analysis scripts, internal reports, or registry-specific results are included in this public repository.

This repository currently serves as a methodological overview of my analytical contribution. Any future release of code or synthetic example data will be subject to appropriate permissions and confidentiality review. The original analysis cannot be reproduced from the files currently provided here.

## Author

**Dulsara Kahapolage**  
Statistical Data Analyst — IHCA Registry Pilot
