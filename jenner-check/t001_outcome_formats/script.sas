/* t001_outcome_formats — adapted from chase_Step0_FormatStatements.sas
 *
 * Exercises:
 *   - PROC FORMAT with multi-range character mappings
 *   - PUT() with user-defined formats applied to a small dataset
 *   - The same outcome-coding vocabulary used throughout the pregnancy
 *     algorithm (LBM/LBS/MLS/SB/UDL/SAB/IAB/UAB/EM/AEM and the
 *     three-digit DX/PR/RX evidence codetype).
 */

proc format;

	value $outabbr
	'Live Birth (Multiple)' = 'LBM'
	'Live Birth (Singleton)' = 'LBS'
	'Live Birth (Uncategorized)'= 'LBS'
	'Mixed Delivery' ='MLS'
	'Stillbirth' ='SB'
	'Uncategorized Delivery' ='UDL'
	'Spontaneous Abortion'='SAB'
	'Induced Abortion'= 'IAB'
	'Unspecified Abortion'='UAB'
	'Ectopic/Molar' ='EM'
	'Abortion, Ectopic, or Molar'='AEM'
	;

	/*Assign each outcome type to an outcome class;*/
	value $outclass
	 'LBM','LBS','MLS','SB','UDL' = 'Delivery'
	 'SAB', 'IAB' , 'UAB' = 'Abortion'
	 'EM','AEM' = 'Ectopic'
	 ;

	/*Indicator variable (y/n) for if there is any code or order based
	  evidence for that pregnancy outcome*/
	value $outcyn
	 '000'='No'
	 '100','110','101','111', '010','011' ,'001'='Yes'
	;

	/*Create a letter-based indicator variable for the information
	  available to support the outcome assignment*/
	value $outcd
	 '000'='None'
	 '010','011' ,'110', '111', '012','112', '013','113'= 'PR'
	 '100', '101' ,'102','103' ='DX'
	 '001', '002' ,'003'='RX'
	;
run;

/* Apply the formats to a small set of representative outcome groups */
data pregnancy_outcomes;
   length outcome $40 codetype $3;
   input outcome $ codetype $;
   datalines;
Live_Birth_Singleton 100
Stillbirth 010
Spontaneous_Abortion 001
Ectopic/Molar 100
Induced_Abortion 003
;
run;

data classify;
   set pregnancy_outcomes;
   code_kind = put(codetype, $outcd.);
   has_evidence = put(codetype, $outcyn.);
run;

proc print data=classify;
   title "Outcome groups classified by evidence type";
run;
