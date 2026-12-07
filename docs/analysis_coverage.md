# Analytical workflow and synthetic scenario design

## Purpose

The primary objective of the pilot study was to assess the feasibility of establishing an in-hospital cardiac arrest (IHCA) registry in Sri Lanka. Clinical characteristics, resuscitation processes and outcomes were summarised to assess the completeness and consistency of registry documentation and the feasibility of generating clinically relevant indicators, rather than to assess hospital performance. This document describes the analytical approach and the synthetic scenarios used to demonstrate it. Each row identifies the inputs required for an analysis and the corresponding fictional records available for testing. The original patient data and numerical results are not reproduced.

## Analytical workflow

| Analysis | Required inputs and analytical branches | Synthetic design and test records |
|---|---|---|
| Setup and event separation | Hospital detail, procedure and follow-up arms; distinct record IDs; labelled data | Four fictional hospital sites; one procedure per SYN ID; repeated follow-up; event-specific columns. Factor levels are defined in the demonstration schema. |
| Baseline characteristics | Mean (SD) age; cuts 18–40, 41–64, >=65; missing age; sex and ethnicity; six yes/no condition or device fields and separate internal/external cardioverter categories | SYN0044–0049 age boundaries and missing; 0044/0045 Unknown versus NA; 0027–0035 all condition fields and device positives. Ethnicity uses fictional category labels. |
| Comorbidity burden pie and bar charts | Count zero, one, two, >=3 positive conditions; all missing group; both graphs use the same burden distribution | SYN0027 all NA, 0028 all Unknown, 0029 partial missing, 0030–0031 ICD positive, 0032–0035 count 0–3. Both charts illustrate the distribution of comorbidity burden. |
| Arrest location | Preserve factor levels with zero observations; rare <1% formatting; unknown + NA | SYN0050 is the only Delivery Suite case (1/500); two categories absent; SYN0044/0045 unknown/missing. |
| Illness category | Overall counts; Not recorded; exclude unknown/NA from subgroup analysis | SYN0044/0045 missing and Unknown; SYN0073–0076 medical/surgical strata; SYN0091–0099 Obstetric, Trauma and Other strata.  |
| Illness × top three comorbidities | Pivot seven conditions, count Yes and both ICD positives, select top three per known illness | SYN0030/0031 positive ICD; SYN0073–0076 and SYN0091/0094/0097 three positives in each of seven illness strata. |
| Baseline CPC | CPC 1–4 and Not recorded; blank + Unknown | SYN0082–0085; SYN0044/0045. |
| Arrest time | Parse date/time; day 06:00–17:59; night otherwise; missing | SYN0010/0011 absent/invalid datetime; SYN0019–0026 fixed boundary hours and weekday/weekend. |
| Weekday vs weekend | Derive day of week, missing category | SYN0019–0026 Monday and Saturday; missing start and invalid start. |
| Vital documentation | HR, SBP, RR, SpO2, temperature, consciousness; individual nonmissing count; all-six complete vs incomplete | SYN0036 complete; SYN0037–0042 one different field missing each; SYN0043 all absent. |
| Resuscitation team | Raw 1 Unknown, 2 No, 3 Yes and NA | SYN0044/0045/0046 and Yes in the standard test records. |
| Initial rhythm | VF, pulseless VT, AED shockable, asystole, PEA, bradycardia, Other and unknown/missing; grouped vs detailed counts | SYN0051–0059 cover all rhythm categories, including Other. |
| Follow-up cleaning | Latest repeat instance by ID; missing follow-up | SYN0001 absent; SYN0002 conflicting earlier and latest entries. Additional missing/repeat cases and shuffled input test independence from row order. |
| Key process measures and dynamic narrative | AED shockable-specific measure, adrenaline in asystole/PEA, intubation checkboxes 5/6, BMV 3, advanced airway 4/5/6; ROSC with CPR; ROSC in VF/pVT | SYN0051–0059 rhythm/ROSC/CPR; SYN0060–0065 checkbox patterns, all missing vs all zero; SYN0054 ROSC Yes with CPR No; SYN0087/0088 unknown/blank ROSC with CPR Yes; SYN0089/0090 unknown AED/missing adrenaline. |
| Duration calculation | Start from procedure, stop from follow-up, parse times, join and subtract | Synthetic timestamps in both arms. SYN0002 old 600-minute entry vs latest 30 tests deduplication before duration calculation. |
| Duration audit | Identical start/stop, <=0, >480, >24 hours, suspected 12-hour errors, possible death/discharge copied into stop field | SYN0003 zero, 0004 negative, 0005 >480, 0006 >24 and stop=discharge, 0007 long stop=death, 0008 plausible short stop=death, 0009/0010 missing, 0011/0012 invalid, 0013/0014 ±12h, 0015 valid midnight, 0016/0017 480/481, 0018 1 minute, 0072 short stop=discharge. Separate synthetic comparison fields support equality checks. |
| Clean duration summary | Retain >0 and <=480; stratify ROSC Yes/No/Unknown or missing; N, median, Q1, Q3, min, max | Boundary test records plus SYN0056/0057/0058/0059 valid duration with unknown/missing ROSC; validation writes a full-cohort audit with reason and threshold flag. |
| Primary cause of cardiac arrest | Separate arrest-cause and death-cause concepts; zero/rare categories and missingness | Independent synthetic_cause_of_arrest.factor, distinct from cause_of_death.factor (SYN0008). Cause of cardiac arrest was analysed separately from cause of death. |
| Cause of death | Restrict discharge No; five named categories, Unknown/NA | SYN0077–0081 all named causes; 0068/0069 Unknown/NA; only known non-survivors eligible. |
| ECG and coronary intervention | Select ROSC Yes IDs and procedure records; unknown/missing ECG and reperfusion | SYN0066/0067 complementary Unknown/NA; 0073–0076 STEMI, ischemic changes (not STEMI), New LBBB and Other; PCI, None, Thrombolysis and NA reperfusion; 0086 ROSC known with survival missing. |
| Survivor clinical profile | Join discharge Yes to procedure; positive/unknown conditions; combine ICD; rhythm; daytime 06:00–17:59 in the demonstration (08:00–19:59 in the original survivor analysis); CPC | SYN0030/0031 internal/external ICD in survivors; 0019–0026 survivors at temporal boundaries; 0066/0067 survivor CPC missing/Unknown; 0073–0076 documented CPC. |
| CPC by survival | Survival Yes/No; exclude unknown outcome; recode CPC missing/Unknown; multiple neurological categories | SYN0066–0069 missing/Unknown CPC in both groups; 0070 outcome Unknown; 0073–0076 survivor CPC categories; 0077–0081 Brain Death in non-survivors. |
| Survival table | Survivor, Non-survivor, Status Not Recorded; very incomplete outcome capture | SYN0066–0071 and 0086; deliberately many unrecorded outcomes across cohort; independently chosen synthetic missingness. Full-cohort completeness includes cases without follow-up. |

## Design of data-quality scenarios

The synthetic scenarios reflect three distinct aspects of the analytical workflow:

- **Registry data-quality assessment:** missing and repeated follow-up records, zero and negative durations, durations above 480 minutes and 24 hours, suspected 12-hour entry discrepancies, potential copying of death or discharge times into CPR stop fields, explicit unknown categories and incomplete vital-sign or outcome documentation.
- **Timestamp comparisons:** separate synthetic death and discharge timestamps permit explicit equality checks against CPR stop times. These comparisons extend the original duration audit and distinguish plausible coincidences from records requiring further review.
- **Boundary and consistency tests:** valid midnight crossings, 480- and 481-minute durations, one-minute durations, both historical day/night definitions, individually missing vital signs, conflicting repeats, device-only comorbidity burden, all-zero versus all-missing airway indicators, ROSC with CPR recorded as No and short timestamp coincidences. These are deliberately constructed tests, not claims about the occurrence or frequency of these exact scenarios in the original registry.

## Statistical methods and data processing

The following procedures were used to examine the completeness and consistency of registry data and the ability to generate clinical indicators.

1. **Data import and schema.** The synthetic registry was imported using `read_registry()` from `R/schema.R`. Factor levels follow the synthetic schema rather than the official REDCap codebook.
2. **Record linkage.** The latest follow-up instance was selected before linking procedure and outcome data, including the duration analysis. Raw repeat instances were retained for auditing, and unmatched procedure records were included in assessments of documentation completeness.
3. **Timestamp assessment.** Timestamps were parsed using an explicit timezone. Missing or invalid date-time values were distinguished from negative, zero and excessive durations. Durations greater than zero and no greater than 480 minutes were included, consistent with the pilot analytical criterion. Equality between CPR stop and death or discharge times was flagged separately and did not automatically invalidate an otherwise eligible duration. Suspected 12-hour discrepancies in clinical records require verification.
4. **Process measures and denominators.** Measure-specific eligible populations were defined, with consistent numerator and denominator criteria and separate reporting of undocumented status. AED-classified shockable rhythms were distinguished from VF/pulseless VT where required. All-zero and all-missing airway indicators were treated separately.
5. **Comorbidity burden.** Documented positive conditions, including internal and external cardioverter-defibrillator categories, were counted. Wholly undocumented conditions were reported separately. Zero documented positive conditions does not establish absence of disease.
6. **Time of arrest.** Daytime was defined as 06:00–17:59 in both the cohort and survivor summaries. Time of day was derived from parsed timestamps.
7. **Cause-specific summaries.** Cause of cardiac arrest and cause of death were analysed separately using distinct variables.
8. **Outcome definitions and reporting.** ROSC and survival to discharge were treated as distinct outcomes. The synthetic dataset does not contain an independently recorded 30-day survival endpoint. Narrative statistics and sample sizes were calculated directly from the synthetic data.
9. **Survival completeness.** Documentation was assessed across the full procedure cohort, including cases without follow-up. Unknown outcome status was not treated as death.
10. **Presentation.** Zero-frequency categories and other rhythms were accounted for in the relevant tables. All displayed results were derived from the synthetic dataset.

## Interpretation in the context of registry feasibility

Clinical indicators and outcome summaries were used to examine the registry's reporting capability and identify documentation gaps and data-quality issues. They were not intended to establish clinical effectiveness, rank hospitals or support conclusions about the standard of care. The synthetic results illustrate the analytical workflow only; they do not establish the feasibility of the actual registry.

## Validation

All 40 predefined synthetic data validation checks passed, including checks for illness, ECG and reperfusion categories. The R Markdown report was rendered successfully, and key statistical outputs were cross-checked against the synthetic records. These checks assess the synthetic inputs and analytical implementation, not the performance of the original registry or clinical care.
