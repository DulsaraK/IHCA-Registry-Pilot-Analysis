# Run after generation, from repository root: Rscript R/validate_synthetic_data.R
source('R/schema.R')
d <- read_registry()
m <- read.csv('data/synthetic_validation_manifest.csv',stringsAsFactors=FALSE)
p <- d[d$redcap_event_name=='procedure_arm_1',,drop=FALSE]
f_raw <- d[d$redcap_event_name=='followup_arm_1',,drop=FALSE]
f <- latest_followup(d)
h <- d[d$redcap_event_name=='hospital_details_arm_1',,drop=FALSE]
p <- p[order(p$record_id),,drop=FALSE]
# Explicit row-preserving join: unmatched follow-up fields become NA.
f_aligned <- f[match(p$record_id,f$record_id),,drop=FALSE]
start <- parse_time(p$d_t_event); stop <- parse_time(f_aligned$cpr_date_time_2)
mins <- as.numeric(difftime(stop,start,units='mins'))
stop_death <- !is.na(stop) & !is.na(parse_time(f_aligned$synthetic_death_time)) & stop==parse_time(f_aligned$synthetic_death_time)
stop_discharge <- !is.na(stop) & !is.na(parse_time(f_aligned$synthetic_discharge_time)) & stop==parse_time(f_aligned$synthetic_discharge_time)
valid <- !is.na(mins) & mins>0 & mins<=480
checks <- data.frame(test=character(),pass=logical(),stringsAsFactors=FALSE)
check <- function(label,condition) {
  result <- isTRUE(condition)
  checks <<- rbind(checks,data.frame(test=label,pass=result,stringsAsFactors=FALSE))
  cat(if(result) 'PASS' else 'FAIL',label,'\n')
}
check('500 unique procedure records, four hospitals',nrow(p)==500 && !anyDuplicated(p$record_id) && nrow(h)==4)
check('only synthetic IDs and sites',all(grepl('^SYN[0-9]{4}$',p$record_id)) && all(grepl('^Fictional Hospital [A-D]$',d$synthetic_site)))
check('all manifest records exist in procedure cohort',all(m$record_id %in% p$record_id))
check('no orphan follow-ups, 20 missing, 16 obsolete instances',all(f$record_id %in% p$record_id) && nrow(p)-nrow(f)==20 && nrow(f_raw)-nrow(f)==16)
check('no follow-up for case 1',is.na(f_aligned$record_id[1]))
check('latest conflicting repeat selected, obsolete entry not used',f_aligned$redcap_repeat_instance[2]==2 && as.character(f_aligned$rosc_achieved.factor[2])=='Yes' && mins[2]==30 && any(f_raw$record_id=='SYN0002' & f_raw$redcap_repeat_instance==1 & f_raw$cpr_date_time_2=='2031-01-06 20:00'))
check('durations match engineered values (cases 3–8)',identical(as.numeric(mins[3:8]),c(0,-15,600,6000,600,30)))
check('death/discharge equality, including plausible short death and short discharge',isTRUE(stop_discharge[6]) && all(stop_death[7:8]) && isTRUE(stop_discharge[72]) && mins[72]==30)
check('missing start/stop vs invalid start/stop',is.na(f_aligned$cpr_date_time_2[9]) && is.na(p$d_t_event[10]) && !is.na(p$d_t_event[11]) && is.na(start[11]) && !is.na(f_aligned$cpr_date_time_2[12]) && is.na(stop[12]))
check('12-hour shifts, midnight and duration boundaries',identical(as.numeric(mins[13:18]),c(745,-695,25,480,481,1)))
check('duration inclusion/exclusion follows >0 and <=480',all(valid[c(2,8,15,16,18,72)]) && !any(valid[c(1,3:7,9:14,17)]))
check('boundary times cover both daytime classification windows',identical(format(start[19:26],'%H:%M',tz=TZ),c('05:59','06:00','07:59','08:00','17:59','18:00','19:59','20:00')))
check('weekday and weekend engineered',all(format(start[19:26],'%u',tz=TZ)==rep(c('1','6'),4)))
# Comorbidity burden: preserve raw unknown vs missing and identify device-positive values.
co <- as.matrix(p[COMORB]); documented <- !is.na(co) & co!='Unknown'
positive <- matrix(co %in% c('Yes',ICD),nrow=nrow(co),dimnames=dimnames(co))
check('all missing, all Unknown, partially documented',all(is.na(co[27,])) && all(co[28,]=='Unknown') && sum(documented[29,])==4)
check('internal/external device positive despite no Yes-coded conditions',all(rowSums(positive)[30:31]==1) && all(rowSums(co[30:31,]=='Yes',na.rm=TRUE)==0))
check('0, 1, 2, 3 known positive conditions',identical(as.integer(rowSums(positive)[32:35]),0:3))
check('all six vitals, one of each absent, all six absent',sum(!is.na(p[36,VITALS]))==6 && all(rowSums(is.na(p[37:42,VITALS]))==1) && all(diag(as.matrix(is.na(p[37:42,VITALS])))) && all(is.na(p[43,VITALS])))
check('age boundaries and missing age',identical(as.numeric(p$age[44:49]),c(18,40,41,64,65,NA_real_)))
cat_cols <- c('sex.factor','race.factor','illness_cat.factor','cpc_before.factor','area.factor')
check('explicit Unknown vs missing preserved',all(as.matrix(p[44,cat_cols])=='Unknown') && all(is.na(p[45,cat_cols])))
check('team activation codes 1,2,3 and missing',all(c(1,2,3) %in% p$resuscitation_team_called) && is.na(p$resuscitation_team_called[45]))
check('rare and zero location levels',sum(p$area.factor==AREAS[5],na.rm=TRUE)==1 && !any(p$area.factor %in% AREAS[12:13]))
check('every rhythm and missing category present',identical(as.character(p$initial_rhythm.factor[51:59]),c(RHYTHMS,NA_character_)))
check('ROSC Yes without documented CPR deliberately present',as.character(f_aligned$rosc_achieved.factor[54])=='Yes' && as.character(p$chest_compression.factor[54])=='No')
air <- as.matrix(p[paste0('airway_interventions___',3:6)])
check('all four airway choices, unknown checkbox set and explicit all zero',all(air[60:63,]==diag(4)) && all(is.na(air[64,])) && all(air[65,]==0))
check('both outcome groups have blank and Unknown CPC',identical(as.character(f_aligned$discharge.factor[66:69]),c('Yes','Yes','No','No')) && identical(as.character(f_aligned$cpc_score.factor[66:69]),c(NA,'Unknown',NA,'Unknown')))
check('survival documentation much less complete than ROSC',sum(known(f_aligned$discharge.factor))<sum(known(f_aligned$rosc_achieved.factor)) && as.character(f_aligned$rosc_achieved.factor[71])=='Yes' && is.na(f_aligned$discharge.factor[71]))
check('all known illness groups, positive conditions and survivor CPC values',identical(as.character(p$illness_cat.factor[73:76]),ILLNESS[1:4]) && all(rowSums(positive)[73:76]==3) && identical(as.character(f_aligned$cpc_score.factor[73:76]),CPC[1:4]))
check('all named death causes deliberately represented in deaths',all(as.character(f_aligned$discharge.factor[77:81])=='No') && identical(as.character(f_aligned$cause_of_death.factor[77:81]),DEATH_CAUSES[1:5]))
check('all baseline CPC levels',identical(as.character(p$cpc_before.factor[82:85]),paste('CPC',1:4)))
check('arrest cause and death cause distinct',as.character(p$synthetic_cause_of_arrest.factor[8])==ARREST_CAUSES[2] && as.character(f_aligned$cause_of_death.factor[8])==DEATH_CAUSES[1])
check('known ROSC, blank survival and post-ROSC data',as.character(f_aligned$rosc_achieved.factor[86])=='Yes' && is.na(f_aligned$discharge.factor[86]) && known(p$ecg_interpretation.factor[86]))
check('unknown and missing ROSC among CPR recipients',all(p$chest_compression.factor[87:88]=='Yes') && identical(as.character(f_aligned$rosc_achieved.factor[87:88]),c('Unknown',NA_character_)))
check('undocumented process status in eligible rhythm groups',as.character(p$initial_rhythm.factor[89])==RHYTHMS[3] && as.character(p$aed_used.factor[89])=='Unknown' && as.character(p$initial_rhythm.factor[90])==RHYTHMS[5] && is.na(p$adrenaline_given.factor[90]))
# Clinical-process denominator checks: the same eligible records must govern numerator and denominator.
rosc_known <- known(f_aligned$rosc_achieved.factor)
cpr_eligible <- p$chest_compression.factor %in% 'Yes' & rosc_known
shock_eligible <- p$initial_rhythm.factor %in% RHYTHMS[1:2] & rosc_known
check('CPR-restricted numerator cannot include no-CPR ROSC',!cpr_eligible[54] && sum(cpr_eligible & f_aligned$rosc_achieved.factor %in% 'Yes')<=sum(cpr_eligible))
check('documented VF/pVT ROSC denominator excludes AED-only shockable category',shock_eligible[51] && shock_eligible[52] && !shock_eligible[53])
check('ROSC subgroup denominator not zero',sum(cpr_eligible)>0 && sum(shock_eligible)>0)
#illness and post-ROSC care categories
check('all seven illness categories represented', all(ILLNESS[1:7] %in% p$illness_cat.factor))
check('three documented positive conditions in each additional illness group',
      all(vapply(ILLNESS[5:7], function(g) {
        rows <- which(p$illness_cat.factor == g)
        sum(colSums(positive[rows,,drop=FALSE]) > 0) >= 3
      }, logical(1))))
post_rosc <- which(f_aligned$rosc_achieved.factor %in% 'Yes')
check('all four ECG categories and unknown/missing represented among ROSC cases',
      all(ECG %in% p$ecg_interpretation.factor[post_rosc]) && anyNA(p$ecg_interpretation.factor[post_rosc]))
check('all three reperfusion categories and unknown/missing represented among ROSC cases',
      all(REPERFUSION %in% p$reperfusion_attempted.factor[post_rosc]) && anyNA(p$reperfusion_attempted.factor[post_rosc]))
# Export synthetic timestamp flags and duration-rule results; flags do not establish clinical validity.
raw_start <- p$d_t_event; raw_stop <- f_aligned$cpr_date_time_2
reason <- ifelse(is.na(f_aligned$record_id),'No follow-up',ifelse(is.na(raw_start),'Missing start',ifelse(is.na(start),'Invalid start',ifelse(is.na(raw_stop),'Missing stop',ifelse(is.na(stop),'Invalid stop',ifelse(mins<=0,'Non-positive duration',ifelse(mins>480,'Above 480 minutes','Within duration rule')))))))
audit <- data.frame(record_id=p$record_id,start=raw_start,stop=raw_stop,duration_minutes=mins,
                    stop_equals_death=stop_death,stop_equals_discharge=stop_discharge,
                    over_24_hours=!is.na(mins)&mins>1440,passes_duration_rule=valid,reason=reason)
write.csv(audit,'data/synthetic_duration_audit.csv',row.names=FALSE,na='')
write.csv(checks,'data/synthetic_validation_results.csv',row.names=FALSE)
cat(sum(checks$pass),'of',nrow(checks),'checks passed.\n')
if(!all(checks$pass)) stop('Validation failed; inspect synthetic_validation_results.csv.')
