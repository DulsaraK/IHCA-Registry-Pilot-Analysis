# Methodological notes

The primary objective of the pilot study was to assess the feasibility of establishing an in-hospital cardiac arrest (IHCA) registry in Sri Lanka. The descriptive analyses of baseline characteristics, clinical processes, resuscitation duration, neurological outcomes and discharge status were used to examine data capture, documentation completeness and the ability to derive clinical indicators. The clinical summaries were used to assess whether relevant indicators could be derived from the available registry data and to identify gaps in documentation. The pilot was not designed to evaluate the quality of hospital care or compare hospital performance. Incomplete outcome capture, data-quality issues, limited site coverage and the absence of risk adjustment constrain such interpretations.

All data and results in the demonstration are synthetic. The operational definitions used in the analysis are presented below.

| Component | Operational definition |
|---|---|
| Analysis unit | One procedure record per fictional case. Hospital event rows are excluded. |
| Repeated follow-up | Highest repeat instance per record ID; superseded rows excluded from outcome joins. |
| Condition burden | Count documented positive values including internal/external defibrillator; wholly unknown/missing rows reported separately. Zero documented positives is not necessarily absence of disease. |
| Time of arrest | Local time, daytime 06:00–17:59; other valid times nighttime. Used consistently for survivor summaries. |
| AED defibrillation | AED-classified shockable rhythm with known AED status; not all shockable rhythms. |
| Adrenaline | Asystole or PEA with known adrenaline status. |
| Airway | Positive if any relevant checkbox is selected; negative if all relevant flags are documented as zero; otherwise undocumented. First recorded device, not all interventions. |
| CPR ROSC | Documented chest compressions and known ROSC status. |
| VF/pVT ROSC | VF or pulseless VT with known ROSC status; AED-only classified shockable rhythm excluded, consistent with the subgroup definition used in the pilot analysis. |
| Duration | Arrest/start timestamp to CPR stop, latest follow-up only; retain positive durations up to 480 minutes inclusive. Neither death nor discharge timestamp equality alone implies invalidity. |
| Cause-specific analysis | Cause of cardiac arrest recorded in the synthetic procedure event; death cause only among documented non-survivors. |
| Survival | Documented discharge status, not an independently measured 30-day endpoint. Missing follow-up is distinct from undocumented discharge status. |
| Illness category | Seven recorded clinical categories; unknown and missing illness categories excluded from stratified condition counts. |
| Post-ROSC care | Restricted to cases achieving ROSC; ECG and reperfusion intervention types reported separately, including undocumented values. |
| CPC | Descriptive distribution among documented survivors and non-survivors; unknown/missing CPC retained as a category. |

## Validation

All 40 predefined synthetic data validation checks passed, and the R Markdown report rendered successfully. The report includes additional checks for unique case linkage, process-measure denominators, agreement with the timestamp audit and full-cohort discharge counts. Key statistical outputs were cross-checked against the synthetic records. Validation of the synthetic workflow does not establish the feasibility of the actual clinical registry.
