/* t002_alg1_hierarchy — adapted from Chase_step1b_AssignOutcome_Algorithm1.sas
 *
 * Exercises Algorithm 1's hierarchy-based outcome assignment:
 *   - SET concat of concordant + discordant outcome groups
 *   - ARRAY of the 10 candidate outcomes (LBM..AEM)
 *   - DO ... UNTIL that walks the hierarchy and picks the first non-'000' entry
 *   - PUT() with a user-defined character format ($outclass) to derive
 *     the outcome class (Delivery / Abortion / Ectopic)
 *
 * In the upstream script the loop uses VNAME(hier(i)) to recover the
 * winning outcome's variable name. Here we use a parallel temporary
 * array (hname) holding the same names — semantically identical and
 * exercises the same hierarchy-walk pattern.
 */

proc format;
	value $outclass
	 'LBM','LBS','MLS','SB','UDL' = 'Delivery'
	 'SAB', 'IAB' , 'UAB' = 'Abortion'
	 'EM','AEM' = 'Ectopic'
	;
run;

/* Mock concordant + discordant outcome groups: each row is a "patient pregnancy outcome group"
 * with a 3-digit evidence code per possible outcome type (LBM..AEM).
 * The 3 digits are dx/pr/rx flags. */
data conc_outcomes;
   length LBM LBS MLS SB UDL SAB IAB UAB EM AEM $3
          Delivery Abortion Ectopic $3
          Outcome_Concordant $4;
   input LBM $ LBS $ MLS $ SB $ UDL $ SAB $ IAB $ UAB $ EM $ AEM $
         Delivery $ Abortion $ Ectopic $ Outcome_Concordant $;
   datalines;
000 110 000 000 100 000 000 000 000 000 110 000 000 LBS
000 000 000 000 000 100 000 000 000 000 000 100 000 SAB
000 000 000 000 000 000 100 001 000 000 000 100 000 IAB
000 000 000 000 000 000 000 000 100 100 000 000 100 EM
;
run;

data disc_outcomes;
   length LBM LBS MLS SB UDL SAB IAB UAB EM AEM $3
          Delivery Abortion Ectopic $3
          Outcome_Concordant $4;
   input LBM $ LBS $ MLS $ SB $ UDL $ SAB $ IAB $ UAB $ EM $ AEM $
         Delivery $ Abortion $ Ectopic $ Outcome_Concordant $;
   datalines;
110 000 000 010 000 000 000 000 000 000 110 000 000 not
000 000 000 000 000 100 100 000 000 000 000 100 000 not
;
run;

data outcomes_alg1;
   set conc_outcomes (in=a)
       disc_outcomes (in=b);

   Discordant1 = b;

   array hier(*) LBM LBS MLS SB UDL SAB IAB UAB EM AEM;
   array hname(10) $3 _temporary_ ('LBM' 'LBS' 'MLS' 'SB' 'UDL' 'SAB' 'IAB' 'UAB' 'EM' 'AEM');

   length Outcome_Assigned1 $3 Outcome_Assigned_Codetype1 $3 Outcome_Class_Assigned1 $8;
   Outcome_Assigned1 = 'unk';

   do i = 1 to dim(hier) until (Outcome_Assigned1 ne 'unk');
      if hier(i) ne '000' then do;
         Outcome_Assigned1 = hname(i);

         IF Outcome_Assigned1 in ('LBM' 'LBS' 'UDL' 'SB' 'MLS')
            then Outcome_Assigned_Codetype1 = Delivery;
         ELSE IF Outcome_Assigned1 in ('SAB' 'IAB' 'UAB')
            then Outcome_Assigned_Codetype1 = Abortion;
         ELSE IF Outcome_Assigned1 in ('EM' 'AEM')
            then Outcome_Assigned_Codetype1 = Ectopic;
      end;
   end;

   Outcome_Class_Assigned1 = put(Outcome_Assigned1, $outclass.);

   drop i;
run;

proc print data=outcomes_alg1;
   var Outcome_Assigned1 Outcome_Assigned_Codetype1 Outcome_Class_Assigned1 Discordant1;
   title "Algorithm 1: pregnancy outcomes assigned from hierarchy";
run;
