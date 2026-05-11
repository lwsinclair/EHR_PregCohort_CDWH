/* t006_women_demographics_sql — adapted from chase_0_prep_importmarchdata.sas
 *
 * Exercises the PROC SQL block that builds the cohort tables from the
 * combined all-ICD encounters file:
 *   - CREATE TABLE ... AS SELECT DISTINCT (deduplication)
 *   - SELECT INTO :macro_var (push aggregate scalar to macro space)
 *   - COUNT(DISTINCT col) aggregate
 *   - Dataset option DROP= inside FROM clause
 *   - %PUT of the resulting macro variable
 */

/* Mock all-ICD encounters table — matches columns the PROC SQL block reads */
data allicd;
   length patient_deid 8 enc_date 8 enc_deid 8 code $10
          source $4 version $5 codetype $4
          mom_age_at_Enc 8 mom_marital_status $1 mom_race $20 mom_raceth $20 insurance $20;
   format enc_date date9.;
   input patient_deid enc_date date9. enc_deid code $ source $ version $ codetype $
         mom_age_at_Enc mom_marital_status $ mom_race $ mom_raceth $ insurance $;
   datalines;
1001 15JAN2023 5001 Z3A.08 hb icd10 dx10 28 M White NH-White Medicaid
1001 15JAN2023 5001 O03.1  hb icd10 dx10 28 M White NH-White Medicaid
1001 02FEB2023 5002 Z34.91 hb icd10 dx10 28 M White NH-White Medicaid
1002 10JAN2023 5003 O00.1  hb icd10 dx10 31 S Black NH-Black Medicare
1002 10JAN2023 5003 Z3A.20 hb icd10 dx10 31 S Black NH-Black Medicare
1002 22MAR2023 5005 O09.5  hb icd10 dx10 31 S Black NH-Black Private
1003 04APR2023 5006 O80    hb icd10 dx10 24 M Asian NH-Asian Private
;
run;

proc sql;
   /* Grab all the de-identified IDs of the potential pregnant people */
   create table women_ids as
      select distinct patient_deid
      from allicd;

   /* Demographic information on the potential pregnant people */
   create table women_demog as
      select distinct patient_deid, mom_age_at_Enc, mom_marital_status, mom_raceth, insurance
      from allicd;

   /* Count of all distinct IDs */
   select count(distinct patient_deid) as PatientIDs into :womencnt
   from allicd;

   /* All-encounters dataset with one row per code */
   create table women_diag_proc as
      select *
      from allicd (drop=mom_age_at_Enc mom_marital_status mom_race mom_raceth insurance);
quit;

%put NOTE: womencnt = &womencnt;

proc print data=women_ids;
   title "women_ids (distinct patient_deid)";
run;

proc print data=women_demog;
   title "women_demog (distinct demographic combinations)";
run;
