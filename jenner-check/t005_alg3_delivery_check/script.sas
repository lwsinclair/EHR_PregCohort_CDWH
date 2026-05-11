/* t005_alg3_delivery_check — adapted from Chase_step1b_AssignOutcome_Algorithm3.sas
 *
 * Exercises Algorithm 3's "delivery procedure present, check for delivery
 * concordance" logic:
 *   - PROC FORMAT with a multi-range $outcdpr format and an OTHER= clause
 *   - A nested IF/THEN/ELSE cascade over the 5 delivery-outcome columns
 *   - PUT() with a user-format inside an IF predicate
 *   - Categorization into PRD-LBM / PRD-LBS / PRD-MLS / PRD-SB / PRD-UDL /
 *     PRD-Dsc / PRD-Not the original algorithm produces
 */

proc format;
   /*Indicator format for if someone has a procedure code for an outcome (0/1)*/
   value $outcdpr
    '010','011' ,'110', '111'= '1'
          '012'       , '112' = '1'
          '013'       , '113' = '1'
    other='0'
   ;
run;

/* Mock discordant outcome groups with the columns Algorithm 3 reads */
data disc_outcomes;
   length LBM LBS MLS SB UDL SAB IAB UAB EM AEM $3
          Delivery Abortion Ectopic $3;
   input LBM $ LBS $ MLS $ SB $ UDL $ SAB $ IAB $ UAB $ EM $ AEM $
         Delivery $ Abortion $ Ectopic $;
   datalines;
110 000 000 000 000 000 000 000 000 000 110 000 000
110 000 000 010 000 000 000 000 000 000 110 000 000
000 110 000 000 100 000 000 000 000 000 110 000 000
000 000 000 100 010 000 000 000 000 000 010 000 000
000 000 000 000 000 100 000 010 000 000 000 100 000
000 000 000 000 000 000 000 000 100 010 000 000 100
;
run;

data disc_alg3;
   length Disc_OutPot3 $8;
   Disc_OutPot3 = '';
   set disc_outcomes;
   Discordant3 = 0;

   /*If there is a delivery procedure code present, check for concordant combos*/
   if put(delivery, $outcdpr.) = '1' then do;
      /* Concordant delivery codes per Table 1 */
      if      lbm NE ('000') And SB='000' And LBS='000' and MLS='000'
              then do; discordant3=1; Disc_OutPot3='PRD-LBM'; end;
      else if lbs NE ('000') And SB='000' And LBM='000' and MLS='000'
              then do; discordant3=1; Disc_OutPot3='PRD-LBS'; end;
      else if mls NE ('000') And SB='000' And LBM='000' and LBS='000'
              then do; discordant3=1; Disc_OutPot3='PRD-MLS'; end;
      else if sb  NE ('000') And MLS='000' And LBM='000' and LBS='000'
              then do; discordant3=1; Disc_OutPot3='PRD-SB';  end;
      else if UDL NE ('000') And SB='000' And MLS='000' And LBM='000' and LBS='000'
              then do; discordant3=1; Disc_OutPot3='PRD-UDL'; end;
      /* Discordant delivery codes */
      else do;
         Discordant3=2; Disc_OutPot3='PRD-Dsc';
      end;
   end;
   /* No delivery procedure */
   else if put(delivery, $outcdpr.) = '0' then do;
      Discordant3 = 3; Disc_OutPot3 = 'PRD-Not';
   end;
run;

proc print data=disc_alg3;
   var Delivery LBM LBS MLS SB UDL Discordant3 Disc_OutPot3;
   title "Algorithm 3: delivery procedure / outcome concordance check";
run;

proc freq data=disc_alg3;
   tables Disc_OutPot3;
   title "Algorithm 3 discordance categories";
run;
