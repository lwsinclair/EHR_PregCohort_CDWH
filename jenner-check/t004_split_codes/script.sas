/* t004_split_codes — adapted from chase_0_prep_importmarchdata.sas
 *
 * Exercises the %split macro that explodes pipe-delimited diagnosis-code
 * strings into one row per code:
 *   - Macro that generates DATA-step code with parameter substitution
 *   - DO ... UNTIL with SCAN(..., "|") to walk a delimited list
 *   - Conditional OUTPUT inside the inner loop
 *   - Multi-row fan-out from a single input row
 *   - Downstream summarization with PROC FREQ
 */

/* Mock EHR-style encounter rows with pipe-delimited ICD-10 codes,
   matching the shape the upstream script reads from imported Excel data. */
data icd10_encs;
   length patient_deid 8 enc_deid 8
          mom_diag_icd10_hb_all $200
          mom_diag_icd10_hb_flag 8;
   input patient_deid enc_deid mom_diag_icd10_hb_flag mom_diag_icd10_hb_all $;
   datalines;
1001 5001 1 Z3A.08|O03.1
1001 5002 1 Z34.91
1002 5003 1 O00.1|Z3A.20|O09.522
1003 5004 0 .
;
run;

%macro split(codevar, src, ver, typ, n);
   if &codevar. ne '' and &codevar. ne '.' then do;
      Source = "&src.";
      Version = "&ver.";
      Codetype = "&typ.";
      do i = 1 to 40 until (stop&n. = 1);
         code = scan(&codevar., i, "|");
         if code ne '' then output;
            else stop&n. = 1;
      end;
   end;
%mend;

data exploded;
   length source $4 version $5 codetype $4 code $10;
   /* Force char inference on the merge columns before SET */
   source = ''; version = ''; codetype = ''; code = '';
   set icd10_encs;
   %split(mom_diag_icd10_hb_all, hb, icd10, dx10, 1);
   keep patient_deid enc_deid code source version codetype i;
   rename i = position;
run;

proc print data=exploded;
   title "Encounters exploded into one row per ICD-10 diagnosis code";
run;

proc freq data=exploded;
   tables source*version*codetype / list;
   title "Code source breakdown";
run;
