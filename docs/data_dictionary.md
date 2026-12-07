# Synthetic registry data dictionary

The primary objective of the pilot study was to assess the feasibility of establishing an in-hospital cardiac arrest (IHCA) registry in Sri Lanka. This dictionary defines the fields used in the synthetic registry dataset to demonstrate assessments of data capture, documentation completeness and reporting capability. The coding conventions are designed for the analytical demonstration and do not constitute the official REDCap codebook. Blank CSV fields are read as NA; the literal `Unknown` is a distinct observed category until recoding. Other factor levels are specified in `R/schema.R`. All date-times are fictional, in Asia/Colombo local time.

| Field | Event / meaning |
|---|---|
| `record_id` | Fictional SYN0001–SYN0500 patient ID; SITE01–SITE04 hospital-detail IDs. |
| `redcap_event_name` | hospital_details_arm_1, procedure_arm_1 or followup_arm_1. |
| `redcap_repeat_instance` | Follow-up sequence 1 or 2; blank on other arms. Highest instance is latest. |
| `synthetic_site` | Fictional hospital identifier; present on all event rows. |
| `age`, `sex.factor`, `race.factor` | Procedure: years, sex category, illustrative ethnicity category; blanks and Unknown where applicable. |
| `sepsis.factor`, `hypotension.factor`, `metastatic_hematological_mal.factor`, `hepatic_insufficiency.factor`, `renal_insufficiency.factor`, `vad.factor` | Procedure: Yes/No/Unknown/NA. |
| `car_defibrillator.factor` | Procedure: internal or external cardioverter defibrillator, No, Unknown or NA. |
| `area.factor`, `illness_cat.factor` | Procedure: arrest location categories; illness categories Medical-cardiac, Medical-noncardiac, Surgical-cardiac, Surgical-noncardiac, Obstetric, Trauma, Other (visitor/employee/unknown), Unknown/NA. Exact labels in schema. |
| `cpc_before.factor` | Procedure: CPC 1–4, Unknown or NA. |
| `d_t_event` | Procedure: arrest/start date-time string (YYYY-MM-DD HH:MM); deliberate blanks and malformed values. |
| `hr_2`, `sbp`, `rr`, `oxygen_saturation`, `temperature`, `conscious_level` | Procedure: HR beats/min, SBP mmHg, RR breaths/min, SpO2 %, temperature Celsius, illustrative consciousness categories. |
| `resuscitation_team_called` | Procedure: 1 Unknown, 2 No, 3 Yes, NA; coding follows the original analytical convention. |
| `initial_rhythm.factor` | Procedure: VF, pulseless VT, AED shockable, asystole, PEA, bradycardia, illustrative Other, Unknown, NA; exact labels in schema. |
| `aed_used.factor`, `adrenaline_given.factor`, `chest_compression.factor` | Procedure: Yes/No/Unknown/NA. |
| `airway_interventions___3` | Procedure: bag-mask ventilation indicator. |
| `airway_interventions___4` | Procedure: supraglottic airway indicator. |
| `airway_interventions___5` | Procedure: tracheal tube indicator. |
| `airway_interventions___6` | Procedure: surgical airway indicator. Four airway flags are 1 selected, 0 not selected, NA unknown; mutually exclusive first-device choices in this demonstration. |
| `ecg_interpretation.factor`, `reperfusion_attempted.factor` | Procedure: ECG STEMI, Ischemic changes (not STEMI), New LBBB, Other, Unknown/NA; coronary reperfusion None, PCI, Thrombolysis, Unknown/NA. These are synthetic categories, not an official coding dictionary. |
| `rosc_achieved.factor` | Follow-up: ROSC Yes/No/Unknown/NA. |
| `cpr_date_time_2` | Follow-up: recorded resuscitation stop date-time (same format as start), including simulated timestamp entry errors. |
| `discharge.factor` | Follow-up: survival to discharge Yes/No/Unknown/NA (not a distinct 30-day survival field). |
| `cause_of_death.factor` | Follow-up: five predefined cause-of-death categories, Unknown/NA. |
| `cpc_score.factor` | Follow-up: Normal, Moderate Disability, Severe Disability, Unconscious, Brain Death, Unknown/NA. |
| `synthetic_death_time`, `synthetic_discharge_time` | Follow-up: additional synthetic comparison timestamps for equality checks. |
| `synthetic_cause_of_arrest.factor` | Procedure: synthetic cause-of-arrest variable, distinct from cause of death. |

Other-arm fields are structurally inapplicable, not patient missingness. Hospital rows should not be counted in patient analyses. No patient-level or hospital-level values were taken from actual data.
