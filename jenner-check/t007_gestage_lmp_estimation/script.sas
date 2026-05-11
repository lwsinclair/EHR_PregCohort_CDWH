/* t007_gestage_lmp_estimation — adapted from chase_GestationalAge_macro.sas
 *
 * Exercises GA Step 1: for each gestational-age encounter linked to a
 * pregnancy, compute the estimated last menstrual period (LMP) by
 * subtracting the gestational-age-days reading from the encounter date,
 * with an adjustment for encounters happening after the pregnancy outcome.
 *
 *   - SAS dates read with date9. informat
 *   - DATA-step COALESCE() and signed date arithmetic (preg_outcome -/+ 7)
 *   - PROC SQL INNER JOIN with BETWEEN range predicate on dates
 *   - CASE expression with calculated column reference (a.dt_gapreg - b.enc_date)
 *   - LMP estimate per the original Step 1 logic
 */

/* One row per pregnancy (idxpren) */
data pregs;
   length patient_deid 8 idxpren 8 dt_indexprenatal 8 dt_preg_outcome 8 dt_ltfu 8
          prenonly 8 outconly 8 preg_outcome_clean $4;
   format dt_indexprenatal dt_preg_outcome dt_ltfu dt_gapreg
          dt_gaenclb dt_gaencub mmddyy10.;
   input patient_deid idxpren dt_indexprenatal :date9. dt_preg_outcome :date9.
         dt_ltfu :date9. prenonly outconly preg_outcome_clean $;
   /* GA-encounter eligibility window: 7 days before/after preg-outcome (or ltfu) */
   if prenonly then Dt_GAEncLB = dt_ltfu - 7;
      else dt_GAEncLB = dt_preg_outcome - 7;
   if prenonly then Dt_GAEncUB = dt_ltfu + 7;
      else dt_GAEncUB = dt_preg_outcome + 7;
   /* For LMP work we use preg-outcome date if available, else ltfu */
   DT_GAPreg = coalesce(dt_preg_outcome, dt_ltfu);
   datalines;
1001 101 02JAN2023 11OCT2023 . 0 0 LBS
1002 102 14MAR2023 25NOV2023 . 0 0 LBS
1003 103 07MAY2023 . 15NOV2023 1 0 LBS
;
run;

/* Multiple gestational-age encounters per pregnancy */
data ga_encs;
   length patient_deid 8 enc_date 8 code $10 gestational_age_days 8
          preg_outcome $4;
   format enc_date mmddyy10.;
   input patient_deid enc_date :date9. code $ gestational_age_days preg_outcome $;
   datalines;
1001 06FEB2023 Z3A.05 35 LBS
1001 13MAR2023 Z3A.10 70 LBS
1001 09OCT2023 Z3A.39 273 LBS
1002 28MAR2023 Z3A.04 28 LBS
1002 22NOV2023 Z3A.37 259 LBS
1003 02JUN2023 Z3A.08 56 LBS
;
run;

proc sql;
   create table AnyGAEnc as
      select distinct a.patient_deid, a.idxpren, a.dt_indexprenatal, a.prenonly, a.outconly,
             a.dt_gapreg, a.preg_outcome_clean,
             b.preg_outcome as ga_preg_outcome,
             b.code,
             b.gestational_age_days,
             b.enc_date as dt_GAEnc,
             a.dt_gapreg - b.enc_date as Days_PregtoGAEnc,
             /* If GA-enc after Preg-Outcome, treat as f/up — don't adjust;
                otherwise back-date by the encounter's distance from outcome  */
             case
               when (a.dt_gapreg - b.enc_date) < 0 then a.dt_gapreg - b.gestational_age_days
               else a.dt_gapreg - (b.gestational_age_days + (a.dt_gapreg - b.enc_date))
             end as dt_LMP
      from pregs a
      inner join ga_encs b
         on a.patient_deid = b.patient_deid
         and b.enc_date between a.dt_GAEncLB and a.dt_GAEncUB
      order by a.patient_deid, b.enc_date;
quit;

proc print data=AnyGAEnc;
   var patient_deid dt_indexprenatal dt_gapreg dt_GAEnc gestational_age_days
       Days_PregtoGAEnc dt_LMP;
   format dt_indexprenatal dt_gapreg dt_GAEnc dt_LMP mmddyy10.;
   title "GA Step 1: LMP estimates from in-window gestational-age encounters";
run;
