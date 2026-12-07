# Run from repository root: Rscript R/generate_synthetic_data.R
# Simulation parameters are illustrative and independent of original registry observations.
source('R/schema.R')
set.seed(71263)
N <- 500L
ids <- sprintf('SYN%04d',seq_len(N))
S <- function(x,p=NULL,n=N) sample(x,n,replace=TRUE,prob=p)
YN <- function(p=.5) S(c('Yes','No','Unknown',NA_character_),c(p*.85,(1-p)*.85,.07,.08))
miss <- function(x,p=.15) {x[runif(length(x))<p] <- NA; x}
start <- as.POSIXct('2031-01-01 00:00',tz=TZ)+60*sample(0:(60*24*60-1),N,replace=TRUE)
site <- S(sprintf('Fictional Hospital %s',LETTERS[1:4]))
p <- data.frame(record_id=ids,redcap_event_name='procedure_arm_1',redcap_repeat_instance=NA_integer_,
                synthetic_site=site,age=miss(sample(18:95,N,TRUE),.07),
                sex.factor=S(c('Male','Female','Unknown',NA),c(.45,.45,.05,.05)),
                race.factor=S(c(ETHNICITY,NA)),stringsAsFactors=FALSE,check.names=FALSE)
for (j in seq_along(COMORB[-length(COMORB)])) p[[COMORB[j]]] <- YN(c(.22,.30,.12,.12,.24,.04)[j])
p$car_defibrillator.factor <- S(c(ICD,'No','Unknown',NA),c(.03,.02,.8,.07,.08))
# Reserve selected location categories for rare- and zero-frequency test cases.
p$area.factor <- S(c(AREAS[c(1:4,6:11,14:16)],NA))
p$illness_cat.factor <- S(c(ILLNESS[1:4], 'Unknown', NA))
p$cpc_before.factor <- S(c('CPC 1','CPC 2','CPC 3','CPC 4','Unknown',NA),c(.55,.19,.08,.03,.07,.08))
p$d_t_event <- fmt_time(start)
p$hr_2 <- miss(sample(45:150,N,TRUE),.20)
p$sbp <- miss(sample(65:180,N,TRUE),.28)
p$rr <- miss(sample(8:35,N,TRUE),.25)
p$oxygen_saturation <- miss(sample(75:100,N,TRUE),.22)
p$temperature <- miss(round(runif(N,35,40),1),.35)
p$conscious_level <- miss(S(c('Alert','Voice','Pain','Unresponsive')),.30)
p$resuscitation_team_called <- S(c(1L,2L,3L,NA_integer_),c(.06,.15,.70,.09))
p$initial_rhythm.factor <- S(c(RHYTHMS,NA),c(.12,.08,.10,.24,.23,.08,.03,.06,.06))
p$aed_used.factor <- YN(.65); p$adrenaline_given.factor <- YN(.78); p$chest_compression.factor <- YN(.93)
# First recorded airway device: mutually exclusive choices when documented.
airway <- S(c(0L,3L,4L,5L,6L,NA_integer_),c(.15,.35,.13,.22,.05,.10))
for (k in 3:6) p[[paste0('airway_interventions___',k)]] <- as.integer(airway==k)
#generate post-ROSC care categories independently of clinical registry findings
p$ecg_interpretation.factor <- S(c(ECG[c(1,2,4,5)],NA),c(.18,.30,.12,.15,.25))
reperfusion_draw <- S(c('PCI','None','Unknown',NA_character_),c(.2*.85,(1-.2)*.85,.07,.08))
reperfusion_draw[which(reperfusion_draw == 'PCI' & seq_len(N) %% 3 == 0)] <- 'Thrombolysis'
p$reperfusion_attempted.factor <- reperfusion_draw
p$synthetic_cause_of_arrest.factor <- S(c(ARREST_CAUSES,NA))
# Simulate lower documentation completeness for discharge outcomes than for ROSC.
rosc <- YN(.40)
discharge <- rep(NA_character_,N)
obs <- sample(seq_len(N),size=100)
discharge[obs] <- ifelse(rosc[obs] %in% 'Yes',S(c('Yes','No','Unknown'),c(.5,.4,.1),length(obs)),
                        S(c('No','Unknown'),c(.9,.1),length(obs)))
stop <- start+60*sample(2:55,N,TRUE)
f <- data.frame(record_id=ids,redcap_event_name='followup_arm_1',redcap_repeat_instance=1L,
                synthetic_site=site,rosc_achieved.factor=rosc,discharge.factor=discharge,
                cpr_date_time_2=fmt_time(stop),cause_of_death.factor=NA_character_,
                cpc_score.factor=NA_character_,synthetic_death_time=NA_character_,
                synthetic_discharge_time=NA_character_,stringsAsFactors=FALSE,check.names=FALSE)
for(i in seq_len(N)) {
  if (identical(f$discharge.factor[i],'Yes')) {
    f$cpc_score.factor[i] <- S(c(CPC[1:4],'Unknown',NA),n=1)
    f$synthetic_discharge_time[i] <- fmt_time(stop[i]+86400*sample(2:12,1))
  }
  if (identical(f$discharge.factor[i],'No')) {
    f$cause_of_death.factor[i] <- S(c(DEATH_CAUSES,NA),n=1)
    f$cpc_score.factor[i] <- S(c('Unconscious','Brain Death','Unknown',NA),n=1)
    f$synthetic_death_time[i] <- fmt_time(stop[i]+60*sample(0:240,1))
  }
  # Post-ROSC items are not applicable when ROSC is not documented as achieved.
  if (!identical(rosc[i],'Yes')) p[i,c('ecg_interpretation.factor','reperfusion_attempted.factor')] <- NA
}
# Initialise the first 90 cases with a common baseline before introducing test scenarios.
fixture <- 1:90
p$d_t_event[fixture] <- '2031-01-06 10:00'
p$age[fixture] <- 55L; p$sex.factor[fixture] <- 'Male'; p$race.factor[fixture] <- ETHNICITY[1]
for(nm in COMORB) p[[nm]][fixture] <- 'No'
p$illness_cat.factor[fixture] <- ILLNESS[1]; p$cpc_before.factor[fixture] <- 'CPC 1'
p$area.factor[fixture] <- AREAS[8]; p$initial_rhythm.factor[fixture] <- RHYTHMS[4]
p$resuscitation_team_called[fixture] <- 3L
p$hr_2[fixture] <- 80; p$sbp[fixture] <- 110; p$rr[fixture] <- 18
p$oxygen_saturation[fixture] <- 96; p$temperature[fixture] <- 37; p$conscious_level[fixture] <- 'Alert'
p$chest_compression.factor[fixture] <- 'Yes'; p$aed_used.factor[fixture] <- 'No'
p$adrenaline_given.factor[fixture] <- 'Yes'; p$ecg_interpretation.factor[fixture] <- NA
p$reperfusion_attempted.factor[fixture] <- NA; p$synthetic_cause_of_arrest.factor[fixture] <- ARREST_CAUSES[1]
for(k in 3:6) p[[paste0('airway_interventions___',k)]][fixture] <- as.integer(k==3)
f$cpr_date_time_2[fixture] <- '2031-01-06 10:30'; f$rosc_achieved.factor[fixture] <- 'No'
f$discharge.factor[fixture] <- NA; f$cpc_score.factor[fixture] <- NA
f$cause_of_death.factor[fixture] <- NA; f$synthetic_death_time[fixture] <- NA; f$synthetic_discharge_time[fixture] <- NA
manifest <- data.frame(record_id=character(),issue=character(),expected=character(),stringsAsFactors=FALSE)
mark <- function(i,issue,expected) {
  manifest <<- rbind(manifest,data.frame(record_id=ids[i],issue=issue,expected=expected,stringsAsFactors=FALSE))
}
# Linkage and repeat reconciliation
mark(1,'missing_followup','retain procedure; no documented follow-up')
f$rosc_achieved.factor[2] <- 'Yes'; f$discharge.factor[2] <- 'Yes'; f$cpc_score.factor[2] <- 'Normal'
f$synthetic_discharge_time[2] <- '2031-01-09 12:00'; p$ecg_interpretation.factor[2] <- ECG[1]; p$reperfusion_attempted.factor[2] <- 'PCI'
mark(2,'conflicting_repeat','select instance 2; ROSC Yes; duration 30 minutes; exclude superseded 600-minute entry')
# Duration audit: each boundary independently specified.
f$cpr_date_time_2[3] <- p$d_t_event[3]; mark(3,'zero_duration','exclude: duration 0')
f$cpr_date_time_2[4] <- '2031-01-06 09:45'; mark(4,'negative_duration','exclude: duration -15')
f$cpr_date_time_2[5] <- '2031-01-06 20:00'; mark(5,'over_480','exclude: duration 600')
f$cpr_date_time_2[6] <- f$synthetic_discharge_time[6] <- '2031-01-10 14:00'
f$discharge.factor[6] <- 'Yes'; f$rosc_achieved.factor[6] <- 'Yes'; f$cpc_score.factor[6] <- 'Moderate Disability'
mark(6,'stop_equals_discharge_over_24h','exclude: duration 6000; flag equality and over 24 hours')
f$cpr_date_time_2[7] <- f$synthetic_death_time[7] <- '2031-01-06 20:00'; f$discharge.factor[7] <- 'No'; f$cause_of_death.factor[7] <- DEATH_CAUSES[2]
mark(7,'stop_equals_death_long','exclude: duration 600; flag equality')
f$synthetic_death_time[8] <- f$cpr_date_time_2[8]; f$discharge.factor[8] <- 'No'; f$cause_of_death.factor[8] <- DEATH_CAUSES[1]
mark(8,'stop_equals_death_plausible','flag timestamp equality; retain 30-minute duration under the duration criterion')
f$cpr_date_time_2[9] <- NA; mark(9,'missing_stop','exclude: missing stop')
p$d_t_event[10] <- NA; mark(10,'missing_start','exclude: missing start')
p$d_t_event[11] <- 'not-a-datetime'; mark(11,'invalid_start','exclude: invalid start')
f$cpr_date_time_2[12] <- '2031-02-30 10:30'; mark(12,'invalid_stop','exclude: invalid stop')
f$cpr_date_time_2[13] <- '2031-01-06 22:25'; mark(13,'plus_12h','exclude: 745 minutes; simulated +12h error on true 25')
f$cpr_date_time_2[14] <- '2031-01-05 22:25'; mark(14,'minus_12h','exclude: -695 minutes; simulated -12h error on true 25')
p$d_t_event[15] <- '2031-01-06 23:50'; f$cpr_date_time_2[15] <- '2031-01-07 00:15'; mark(15,'valid_midnight','retain: duration 25')
f$cpr_date_time_2[16] <- '2031-01-06 18:00'; mark(16,'boundary_480','retain: duration 480 meets the upper duration limit')
f$cpr_date_time_2[17] <- '2031-01-06 18:01'; mark(17,'boundary_481','exclude: duration 481')
f$cpr_date_time_2[18] <- '2031-01-06 10:01'; mark(18,'boundary_1','retain: duration 1')
# Include boundary times for the two daytime classification windows used in the pilot analysis.
for(i in 19:26) {
  h <- c('05:59','06:00','07:59','08:00','17:59','18:00','19:59','20:00')[i-18]
  day <- if(i %% 2==0) '2031-01-04' else '2031-01-06' # Saturday / Monday
  p$d_t_event[i] <- paste(day,h); f$cpr_date_time_2[i] <- fmt_time(parse_time(p$d_t_event[i])+60*25)
  mark(i,'time_of_day_boundary',paste('valid 25 minutes;',day,h,'; assess both day/night definitions'))
  f$discharge.factor[i] <- 'Yes'; f$rosc_achieved.factor[i] <- 'Yes'; f$cpc_score.factor[i] <- 'Normal'
}
# Comorbidity missingness and positive devices.
p[27,COMORB] <- NA; mark(27,'all_comorb_blank','Not Recorded')
p[28,COMORB] <- 'Unknown'; mark(28,'all_comorb_unknown','no documented conditions; distinguish explicit Unknown from missing values')
p[29,COMORB[1:3]] <- NA; mark(29,'partial_comorb_no_positive','do not interpret incomplete ascertainment as confirmed zero')
p$car_defibrillator.factor[30] <- ICD[1]; mark(30,'internal_icd','positive device; include device-specific categories in the condition count')
p$car_defibrillator.factor[31] <- ICD[2]; mark(31,'external_icd','positive device; combine ICD categories in survivor profile')
for(i in 32:35) { k <- i-32; if(k>0) p[i,COMORB[seq_len(k)]] <- 'Yes'; mark(i,'comorb_burden',paste(k,'documented conditions')) }
f$discharge.factor[30:31] <- 'Yes'; f$rosc_achieved.factor[30:31] <- 'Yes'; f$cpc_score.factor[30:31] <- 'Normal'
# Documentation completeness (one omission for each vital, all absent, all present).
mark(36,'vitals_complete','all six present')
for(i in 37:42) { p[i,VITALS[i-36]] <- NA; mark(i,'one_vital_missing',paste(VITALS[i-36],'missing; incomplete')) }
p[43,VITALS] <- NA; mark(43,'all_vitals_missing','all six missing; incomplete')
# Age cutpoints, distinct missing/unknown categories, zero/rare area.
p$age[44:49] <- c(18,40,41,64,65,NA); for(i in 44:49) mark(i,'age_boundary',paste('age',p$age[i]))
p$sex.factor[44] <- 'Unknown'; p$sex.factor[45] <- NA; p$race.factor[44] <- 'Unknown'; p$race.factor[45] <- NA
p$illness_cat.factor[44] <- 'Unknown'; p$illness_cat.factor[45] <- NA
p$cpc_before.factor[44] <- 'Unknown'; p$cpc_before.factor[45] <- NA
p$area.factor[44] <- 'Unknown'; p$area.factor[45] <- NA
p$resuscitation_team_called[44:46] <- c(1L,NA,2L)
mark(44,'explicit_unknown','unknown demographic, illness, area, baseline CPC and team code 1')
mark(45,'blank_categories','NA in same fields; team code missing')
mark(46,'team_not_called','team code 2 (No)')
p$area.factor[50] <- AREAS[5]; mark(50,'rare_location','one Delivery Suite case (<1%); rehabilitation and same-day surgery zero')
# Process measures: rhythm categories, unknowns and eligibility differences.
p$initial_rhythm.factor[51:59] <- c(RHYTHMS,NA)
p$aed_used.factor[51:59] <- c('Yes','No','Yes','No','No','No','Unknown',NA,'No')
p$adrenaline_given.factor[51:59] <- c('No','No','No','Yes','Unknown',NA,'No','No','No')
f$rosc_achieved.factor[51:59] <- c('Yes','No','Yes','Yes','No','Unknown',NA,'Unknown',NA)
p$chest_compression.factor[54] <- 'No' # deliberately discordant; do not include in CPR-restricted numerator
p$chest_compression.factor[55] <- 'Unknown'; p$chest_compression.factor[56] <- NA
for(i in 51:59) mark(i,'rhythm_process',paste('rhythm',p$initial_rhythm.factor[i],'; respect specific eligibility and known outcome'))
mark(54,'rosc_without_documented_cpr','ROSC Yes, CPR No; flag and exclude from CPR-restricted numerator/denominator')
# Explicit airway flags (bag-mask, supraglottic, tracheal, surgical, unknown, no selected).
for(i in 60:65) for(k in 3:6) p[[paste0('airway_interventions___',k)]][i] <- if(i==64) NA_integer_ else as.integer(i<=63 && k==i-57)
for(i in 60:65) mark(i,'airway_checkbox',c('bag-mask','supraglottic','tracheal','surgical','all missing','all zero')[i-59])
# Explicit survival/CPC patterns; ROSC without outcome, blank and Unknown separate.
f$rosc_achieved.factor[66:70] <- c('Yes','Yes','No','No','Yes')
f$discharge.factor[66:70] <- c('Yes','Yes','No','No','Unknown')
f$cpc_score.factor[66:70] <- c(NA,'Unknown',NA,'Unknown',NA)
f$cause_of_death.factor[68:69] <- c('Unknown',NA)
p$ecg_interpretation.factor[66:67] <- c('Unknown',NA); p$reperfusion_attempted.factor[66:67] <- c(NA,'Unknown')
for(i in 66:70) mark(i,'outcome_documentation',paste('survival',f$discharge.factor[i],'; CPC',f$cpc_score.factor[i],'; missing/Unknown handled explicitly'))
# Include a dedicated case with documented ROSC and missing discharge status.
f$rosc_achieved.factor[71] <- 'Yes'; f$discharge.factor[71] <- NA; f$cpc_score.factor[71] <- NA; f$cause_of_death.factor[71] <- NA; f$synthetic_death_time[71] <- NA; f$synthetic_discharge_time[71] <- NA
mark(71,'rosc_without_survival','ROSC observed; discharge missing')
# Short duration with CPR stop equal to discharge: flag for review.
p$d_t_event[72] <- '2031-01-06 10:00'; f$cpr_date_time_2[72] <- f$synthetic_discharge_time[72] <- '2031-01-06 10:30'
f$rosc_achieved.factor[72] <- 'Yes'; f$discharge.factor[72] <- 'Yes'; f$cpc_score.factor[72] <- 'Normal'; f$cause_of_death.factor[72] <- NA; f$synthetic_death_time[72] <- NA
mark(72,'stop_equals_discharge_short','flag equality for review; duration 30 passes threshold only')
# Include a case with distinct arrest and death causes to test separate outcome definitions.
p$synthetic_cause_of_arrest.factor[8] <- ARREST_CAUSES[2]
mark(8,'cause_variables_distinct','suspected respiratory arrest; sudden cardiac death; separate concepts')
# Include each illness group and neurological/clinical category.
for(i in 73:76) {
  p$illness_cat.factor[i] <- ILLNESS[i-72]; p[i,COMORB[1:3]] <- 'Yes'
  f$rosc_achieved.factor[i] <- 'Yes'; f$discharge.factor[i] <- 'Yes'; f$cpc_score.factor[i] <- CPC[i-72]
  p$ecg_interpretation.factor[i] <- ECG[i-72]
  p$reperfusion_attempted.factor[i] <- c('PCI','None','Thrombolysis',NA)[i-72]
  mark(i,'illness_and_survivor_profile','known illness stratum, three positive conditions, known survivor CPC, post-ROSC care')
}
for(i in 77:81) {
  f$discharge.factor[i] <- 'No'; f$cause_of_death.factor[i] <- DEATH_CAUSES[i-76]; f$cpc_score.factor[i] <- 'Brain Death'
  mark(i,'death_cause_category',DEATH_CAUSES[i-76])
}
p$cpc_before.factor[82:85] <- paste('CPC',1:4)
for(i in 82:85) mark(i,'baseline_cpc_category',p$cpc_before.factor[i])
f$rosc_achieved.factor[86] <- 'Yes'; f$discharge.factor[86] <- NA
p$ecg_interpretation.factor[86] <- ECG[2]; p$reperfusion_attempted.factor[86] <- 'None'
mark(86,'rosc_known_no_survival','post-ROSC care eligible, survival unavailable')
p$chest_compression.factor[87] <- 'Yes'; f$rosc_achieved.factor[87] <- 'Unknown'
mark(87,'unknown_rosc_with_cpr','exclude from documented ROSC denominator; retain for missingness')
p$chest_compression.factor[88] <- 'Yes'; f$rosc_achieved.factor[88] <- NA
mark(88,'blank_rosc_with_cpr','exclude from documented ROSC denominator; retain for missingness')
p$initial_rhythm.factor[89] <- RHYTHMS[3]; p$aed_used.factor[89] <- 'Unknown'
mark(89,'aed_unknown','eligible rhythm, undocumented AED status')
p$initial_rhythm.factor[90] <- RHYTHMS[5]; p$adrenaline_given.factor[90] <- NA
mark(90,'adrenaline_blank','eligible rhythm, undocumented adrenaline status')
#additional illness groups for stratified analysis
for (i in 91:99) {
  p$illness_cat.factor[i] <- ILLNESS[5 + (i - 91L) %/% 3L]
  if ((i - 91L) %% 3L == 0L) p[i, COMORB[1:3]] <- 'Yes'
  mark(i, 'additional_illness_category', paste(p$illness_cat.factor[i], 'included in illness-stratified analysis'))
}
# Populate missing death or discharge timestamps for engineered cases with documented outcomes.
for(i in 1:90) {
  if(identical(f$discharge.factor[i],'Yes') && is.na(f$synthetic_discharge_time[i])) f$synthetic_discharge_time[i] <- fmt_time(parse_time(f$cpr_date_time_2[i])+3*86400)
  if(identical(f$discharge.factor[i],'No') && is.na(f$synthetic_death_time[i])) f$synthetic_death_time[i] <- fmt_time(parse_time(f$cpr_date_time_2[i])+120*60)
}
# Omit some random follow-up records, retaining every engineered case except SYN0001.
no_fu <- c(1L,sample(91:N,19))
# Add one conflicting prior instance and 15 additional repeated follow-up records.
old <- f[c(2L,sample(setdiff(91:N,no_fu),15)),,drop=FALSE]
old$rosc_achieved.factor[1] <- 'No'; old$discharge.factor[1] <- 'Unknown'; old$cpc_score.factor[1] <- NA
old$cpr_date_time_2[1] <- '2031-01-06 20:00'; old$synthetic_discharge_time[1] <- NA
f$redcap_repeat_instance[match(old$record_id,f$record_id)] <- 2L
f <- rbind(f[-no_fu,,drop=FALSE],old)
# Four fictional hospital-detail rows, deliberately not counted as patients.
h <- data.frame(record_id=sprintf('SITE%02d',1:4),redcap_event_name='hospital_details_arm_1',
                redcap_repeat_instance=NA_integer_,synthetic_site=sprintf('Fictional Hospital %s',LETTERS[1:4]),stringsAsFactors=FALSE)
# Align event-specific columns and retain missing values for inapplicable fields.
all_cols <- unique(c(names(h),names(p),names(f)))
align <- function(x) {for(nm in setdiff(all_cols,names(x))) x[[nm]] <- NA; x[all_cols]}
d <- rbind(align(h),align(p),align(f))
# Shuffle rows to test repeat selection independently of row order.
d <- d[sample(seq_len(nrow(d))),,drop=FALSE]
dir.create('data',showWarnings=FALSE)
write.csv(d,'data/synthetic_registry.csv',row.names=FALSE,na='')
write.csv(manifest,'data/synthetic_validation_manifest.csv',row.names=FALSE,na='')
cat('Generated',N,'fictional procedure cases,',nrow(f),'follow-up rows and',nrow(h),'hospital rows.\n')
