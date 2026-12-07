# Schema for the synthetic registry export; not the original REDCap data dictionary.
# Intended for fully synthetic registry data only.
TZ <- 'Asia/Colombo'
YES_NO <- c('Yes','No','Unknown')
COMORB <- c('sepsis.factor','hypotension.factor','metastatic_hematological_mal.factor',
            'hepatic_insufficiency.factor','renal_insufficiency.factor','vad.factor',
            'car_defibrillator.factor')
ICD <- c('Internal cardioverter defibrillator','External cardioverter defibrillator')
VITALS <- c('hr_2','sbp','rr','oxygen_saturation','temperature','conscious_level')
RHYTHMS <- c('VF (Ventricular Fibrillation)','Pulseless VT (Pulseless Ventricular Tachycardia)',
             'Shockable (AED)','Asystole','PEA (Pulseless Electrical Activity)','Bradycardia',
             'Other','Unknown')
AREAS <- c('Ambulatory/Outpatient Area','Adult CCU (Coronary Care Unit)',
           'Adult ICU (Intensive Care Unit)','Cardiac Catheterization Laboratory',
           'Delivery Suite','Diagnostic/Intervention (Other than catheterization laboratory)',
           'Emergency Department (ED)','General Inpatient Area','High-Dependency Unit (HDU)',
           'Operating Room (OR)','Post-Anaesthesia Recovery Room (PACU)',
           'Rehabilitation, Skilled Nursing, or Mental Health Unit/Facility',
           'Same-Day Surgical Area','Telemetry Unit or Step-Down Unit','Other (State)','Unknown')
DEATH_CAUSES <- c('Sudden Cardiac Death','Refractory Hemodynamic Shock','Respiratory Failure',
                  'Neurological Withdrawal of Life-Sustaining Treatment',
                  'Comorbid Withdrawal of Life-Sustaining Treatment','Unknown')
# Clinical reporting categories; ethnicity categories are fictional.
ILLNESS <- c('Medical - cardiac','Medical - non-cardiac','Surgical - cardiac','Surgical - non-cardiac',
             'Obstetric','Trauma','Other (visitor/employee/unknown)','Unknown')
ETHNICITY <- c('Synthetic category A','Synthetic category B','Synthetic category C','Unknown')
ECG <- c('STEMI','Ischemic changes (not STEMI)','New LBBB','Other','Unknown')
REPERFUSION <- c('None','PCI','Thrombolysis','Unknown')
CPC <- c('Normal','Moderate Disability','Severe Disability','Unconscious','Brain Death','Unknown')
ARREST_CAUSES <- c('Suspected cardiac','Suspected respiratory','Other suspected cause','Unknown')
FACTOR_LEVELS <- c(setNames(rep(list(YES_NO),length(COMORB)-1),COMORB[-length(COMORB)]),
  list(car_defibrillator.factor=c(ICD,'No','Unknown'),sex.factor=c('Male','Female','Unknown'),
       race.factor=ETHNICITY, area.factor=AREAS, illness_cat.factor=ILLNESS,
       cpc_before.factor=c('CPC 1','CPC 2','CPC 3','CPC 4','Unknown'), initial_rhythm.factor=RHYTHMS,
       aed_used.factor=YES_NO, adrenaline_given.factor=YES_NO,chest_compression.factor=YES_NO,
       rosc_achieved.factor=YES_NO, discharge.factor=YES_NO, cause_of_death.factor=DEATH_CAUSES,
       cpc_score.factor=CPC,ecg_interpretation.factor=ECG,reperfusion_attempted.factor=REPERFUSION,
       synthetic_cause_of_arrest.factor=ARREST_CAUSES))
parse_time <- function(x) {
  x <- as.character(x)
  valid <- !is.na(x) & grepl('^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}$',x)
  out <- as.POSIXct(rep(NA_real_,length(x)),origin='1970-01-01',tz=TZ)
  out[valid] <- as.POSIXct(x[valid],format='%Y-%m-%d %H:%M',tz=TZ)
  mismatch <- valid & !is.na(out) & format(out,'%Y-%m-%d %H:%M',tz=TZ) != x
  out[which(mismatch)] <- NA
  out
}
fmt_time <- function(x) format(x,'%Y-%m-%d %H:%M',tz=TZ)
known <- function(x) !is.na(x) & !(as.character(x) %in% c('','Unknown'))
read_registry <- function(path='data/synthetic_registry.csv') {
  d <- read.csv(path,na.strings=c('','NA'),check.names=FALSE,stringsAsFactors=FALSE)
  for (nm in names(FACTOR_LEVELS)) {
    stopifnot(all(is.na(d[[nm]]) | d[[nm]] %in% FACTOR_LEVELS[[nm]]))
    d[[nm]] <- factor(d[[nm]],levels=FACTOR_LEVELS[[nm]])
  }
  d
}
latest_followup <- function(d) {
  f <- d[d$redcap_event_name=='followup_arm_1',,drop=FALSE]
  stopifnot(!anyNA(f$redcap_repeat_instance),!anyDuplicated(f[c('record_id','redcap_repeat_instance')]))
  f <- f[order(f$record_id,-f$redcap_repeat_instance),,drop=FALSE]
  f[!duplicated(f$record_id),,drop=FALSE]
}
