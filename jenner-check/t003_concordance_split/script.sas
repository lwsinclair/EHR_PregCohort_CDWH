/* t003_concordance_split — adapted from chase_step1b_AssignAllConcordanceFlagMacro.sas
 *
 * Exercises the %conctbl macro that drives "Table 1" concordance:
 *   - %IF inside a DATA step macro for conditional code generation
 *   - SUBSTR + MAX + CAT to merge two 3-digit DX/PR/RX codetypes
 *   - UPCASE on a macro-string literal
 *   - The concordance pairings used throughout the algorithm
 *     (LBM/UDL, LBS/UDL, MLS/UDL, SB/UDL, SAB/UAB, IAB/UAB, EM/AEM)
 */

%macro conctbl(o1, o2);
   if (outcomegroup_OutcomesNORX_N = 2
       and &o1 ne '000'
       and &o2 ne '000'
       %IF &o2 = UAB %then %do; And UAB not in ('001' '002' '003') %END;)
   then do;
      Concordant = 1;
      Outcome_Concordant = upcase("&o1");
      Outcome_Concordant_CodeType =
        cat(max(substr(&o1,1,1), substr(&o2,1,1)),
            max(substr(&o1,2,1), substr(&o2,2,1)),
            max(substr(&o1,3,1), substr(&o2,3,1)));
   end;
%mend;

/* Small mock outcome-group dataset — each patient has multiple outcomes recorded */
data outcome_groups;
   length patient_deid 8
          LBM LBS MLS SB UDL SAB IAB UAB EM AEM $3;
   input patient_deid LBM $ LBS $ MLS $ SB $ UDL $ SAB $ IAB $ UAB $ EM $ AEM $;
   outcomegroup_OutcomesNORX_N = 2;
   datalines;
1001 110 000 000 000 010 000 000 000 000 000
1002 000 000 000 100 000 000 000 000 000 000
1003 000 000 000 100 000 100 000 010 000 000
1004 000 000 000 000 000 100 000 010 000 000
1005 000 000 000 000 000 000 110 010 000 000
1006 000 000 000 000 000 000 000 000 100 010
;
run;

data concord_check;
   length Outcome_Concordant $4 Outcome_Concordant_CodeType $3;
   /* Empty-string assignments before SET so the columns inherit char type
      regardless of the order Jenner picks for var-type inference. */
   Outcome_Concordant = '';
   Outcome_Concordant_CodeType = '';
   set outcome_groups;
   Concordant = 0;
   Outcome_Concordant = 'not';

   %conctbl(LBM, UDL)
   %ConcTbl(LBS, UDL)
   %ConcTbl(MLS, UDL)
   %ConcTbl(SB , UDL)
   %ConcTbl(SAB, UAB)
   %ConcTbl(IAB, UAB)
   %ConcTbl(EM , AEM)
   ;;;;
run;

proc print data=concord_check;
   var patient_deid Concordant Outcome_Concordant Outcome_Concordant_CodeType;
   title "Table 1 concordance flag applied to outcome pairs";
run;
