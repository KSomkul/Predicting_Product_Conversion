%let data = cproject.ads;

%let data2 = cproject.clean;

*Group of continuous variables;
%let var_num = age insulin_usage times_testing;

*Group of date variables;
%let var_date = conversion_date start_date bill_date libre_prompt_date;

*Group of dichotomous variables;
%let var_cat = gender method diabetes_type elig_waiver pro_offer; 
			
*Group of categorical variables with multiple levels;
%let var_cat2 = brand state referral_type insurance;

** DATA STEP;
data work.ads; set &data;
	
	* Creating A New Dependent Variable: Cgm_conversion;
	cgm_conversion = conversion_date;
	if conversion_date in (' ') 
	then cgm_conversion = 0; 	/* patients who did not convert to cgm */
	else cgm_conversion = 1;	/* patients who converted to cgm */
	
	* Handling Categorical Variables;	
	* ~referral type from 35 to 3 categories;	
	referral_type2 = referral_type;
	if referral_type in ('MARKETING' 'EMPLOYEE' 'INSURANCE COMPANY' 'DEXCOM' 'TRADE SHOW' 'DME' 'GAS CARD REFERRAL' 
						 'INSURANCE COMPANY' 'MANUFACTURER' 'INTERNET' 'PATIENT REFERRAL') 
		then referral_type2 = 'COMMERCIAL';
	if referral_type in ('UHC Agent' 'ICA Agent' 'EDC Agent' 'MANAGED CARE BROK' 'INSURANCE BROKER') 
		then referral_type2 = 'AGENT';
	if referral_type in ('HOME HEALTH' 'HOSPITAL' 'PHARMACY' 'PHARMACY PARTNER' 'BLIND CENTER' 'MANAGED CARE'
						 'LTC' 'ASSISTED LIVING' 'CA MEDICAL GROUPS' 'MEDICAL GROUP' 'CLINIC' 'MEDICAID' 'MEDI-CAL'
						 'ENDOCRINOLOGIST' 'HEALTHCARE PROFES' 'PHYSICIAN' 'CDE') 
		then referral_type2 = 'HCA';
	if referral_type in ('MISCELLANEOUS' 'Unknown' 'ACQUISITION') 
		then referral_type2= 'OTHER';
		
	* ~insurance from 909 to 2 categories;
	insurance_2=insurance;
	if insurance IN (' ') then insurance_2='N/A';
	else if index(insurance,'MEDI-CAL') then insurance_2='GOVERNMENT INS';
	else if index(insurance,'MCAL') then insurance_2='GOVERNMENT INS';
	else if index(insurance,'MEDICAID CA') then insurance_2='GOVERNMENT INS';
	else if index(insurance,'MEDICARE') then insurance_2='GOVERNMENT INS';
	else if index(insurance,'TRICARE') then insurance_2='GOVERNMENT INS';
	else if index(insurance,'CHAMP VA') then insurance_2='GOVERNMENT INS';
	else if index(insurance,'DUAL') then insurance_2='GOVERNMENT INS';
	else if index(insurance,'MERIDIAN') then insurance_2='GOVERNMENT INS';
	else if index(insurance,'MEDICAID MO') then insurance_2='GOVERNMENT INS';
	else if index(insurance,'MEDICAID OR') then insurance_2='GOVERNMENT INS';
	else if index(insurance,'MEDICAID SC') then insurance_2='GOVERNMENT INS';
	else insurance_2='COMMERCIAL INS';
	
	* ~brands from 20 to 7 categories;
	strip_brand = brand;
	IF brand IN (' ')
		THEN strip_brand='N/A';
	IF brand IN ('ASSURE PLATINUM STRIPS 50CT' 'EMBRACE STRIPS 50CT' 'EVENCARE G3 STRIPS 50CT' 'NOVAMAX STRIPS 50CT' 'RETAIL PHARMACIST CHOICE STRIP')
		THEN strip_brand='OTHER';
	IF brand IN ('CONTOUR NEXT STRIPS 50CT' 'CONTOUR STRIPS 50CT' 'RETAIL CONTOUR NEXT STRIPS 50C' 'RETAIL CONTOUR STRIPS 50CT') 
		THEN strip_brand='CONTOUR';
	IF brand IN ('FREESTYLE NEO STRIPS 25CT' 'FREESTYLE NEO STRIPS 50CT' 'RETAIL FREESTYLE LITE STRIPS 1') 
		THEN strip_brand='FREESTYLE';
	IF brand IN ('MEDI-CAL TRUE METRIX STRIPS 50' 'RETAIL TRUE METRIX STRIPS 100C' 'RETAIL TRUE METRIX STRIPS 50CT' 'TRUE METRIX STRIPS 50CT' 'TRUE RESULT STRIPS 50CT') 
		THEN strip_brand='TRUE';
	IF brand IN ('PRODIGY ALL-IN-ONE STRIPS 50CT') 
		THEN strip_brand='PRODIGY';
	IF brand IN ('UNISTRIP STRIPS 50CT') 
		THEN strip_brand='UNISTRIP';
	IF brand IN ('RETAIL GUIDE STRIPS 50CT') 
		THEN strip_brand='ACCU-CHEK';
	
	* ~states 
		Categorizing state into Medicare Jurisdictions: A, B, C, & D
		Adding 'ny' and 'sd' into the "A" category;
	IF state IN ('CT' 'DE' 'DC' 'ME' 'MD' 'MA' 'NH' 'NJ' 'NY' 'ny' 'PA' 'RI' 'VT') THEN MEDIJURI='A';  
	IF state IN ('IL' 'IN' 'KY' 'MI' 'MN' 'OH' 'WI') THEN MEDIJURI='B'; 
	IF state IN ('AL' 'AR' 'CO' 'FL' 'GA' 'LA' 'MS' 'NM' 'NC' 'OK' 'PR' 'SC' 'TN' 'TX' 'VI' 'VA' 'WV') THEN MEDIJURI='C';  
	IF state IN ('AK' 'AS' 'AZ' 'CA' 'GU' 'HI' 'ID' 'IA' 'KS' 'MO' 'MT' 'NE' 'NV' 'ND' 'MP' 'OR' 'SD' 'sd' 'UT' 'WA' 'WY') THEN MEDIJURI='D';  

	* ~method;
	method_2 = method;
	if method in ('on CGM') then method_2 = 'CGM';
	else method_2 = 'SMBG';
	
	* Handling Continuous Variables;		
	* ~age
		Categorizing age into 3 levels:
		1.Children and young adults (1-26)
		2.Adults(27-65)
		3.Seniors(65+);
	if 1<=age<27  then age_cat = 1;
	if 27<=age<65  then age_cat = 2;
	if age>=65  then age_cat = 3;
	
	* ~insulin_usage
		Categorizing insulin age into 4 levels;
	if insulin_usage = 0 then insulin_cat = 0;  	 /*patients who did not inject insulin*/
	else if 1<=insulin_usage<6 then insulin_cat = 1; /*patients who injected insulin 1-6 times*/
	else if insulin_usage>=6 then insulin_cat = 2;	 /*patients who injected insulin more than 6 times*/
	else insulin_cat = 9; 	

	* Handling Date Variables;	
	* ~libre_prompt_date;
	if libre_prompt_date in (.) then libre_prompt = 0;
	else libre_prompt = 1; *creating a new cat var;
	
	* ~start_date & bill_date
		transforming start_date & bill_date into time form variables;
	member_inyears = round(yrdif(start_date, '30apr2019'd, 'Actual'),.1);
	last_bill_indays = round(datdif(bill_date, '30apr2019'd, 'Actual'),.1);
run;
proc stdize data=work.ads out=work.out
    oprefix=Orig_			/* prefix for original variables */
    reponly					/* only replace; do not standardize */
   	method=median;			/* or MEAN, MINIMUM, MIDRANGE, etc. */
  	var times_testing;		/* you can list multiple variables to impute */
	run;
data work.transform; set work.out;
	if  times_testing ne 0 then do;
		sqrt_times_test = sqrt(times_testing);
		sq_times_test=(times_testing*times_testing);
		log_times_test = log(times_testing);
		inv_times_test = 1/(times_testing);
		inv_sqrt_times_test= 1/(sqrt(times_testing));
		inv_sq_times_test= 1/(times_testing*times_testing);
		end;
	else do;
		sqrt_times_test = 0;
		sq_times_test=0;
		log_times_test = 0;
		inv_times_test = 0;
		inv_times_test=0;
		inv_times_test=0;
		end;
run;
data work.clean; set work.transform;;
	label referral_type2 = 'Type of referrals';
	label MEDIJURI = 'DME Jurisdiction Map as of October 2017';
	label elig_waiver = 'Eligibility Waiver';
	label pro_offer = 'Patient reorder opportunity offer';
	label diabetes_type = 'Type of diabetes: T1D or T2D';
	label gender = 'Gender: Male or female';
	label insurance_2 = 'Type of insurance';
	label strip_brand = 'Brand of testing strips';
	label age_cat = 'Age category';
	label method_2 = 'Type of method: SMBG or CGM';
	label CGM_conversion = 'CGM conversion: 0 or 1';
	label insulin_cat = 'Number of insulin injections per day';
	label libre_prompt = 'Prompted to use Libre';
	label times_testing = 'Finger pricks per day';
	label sqrt_times_test = 'Time pricked finger with the square root unit';
	label sq_times_test = 'Time pricked finger with the square unit';
	label log_times_test = 'Time pricked finger with the log unit';
	label inv_times_test = 'Time pricked finger with the inverse unit';
	label inv_sqrt_times_test = 'Time pricked finger with the inverse of square root unit';
	label inv_sq_times_test = 'Time pricked finger with the inverse of square unit';
	label Orig_times_testing = 'Original times patients pricked finger per day';
run;
data cproject.clean; set work.clean; run;
data work.checkvif; set &data2;

	if referral_type2 = 'COMMERCIAL' then referral_type2_num = 1;
	if referral_type2 = 'AGENT' then referral_type2_num = 2;
	if referral_type2 = 'HCA' then referral_type2_num = 3;
	if referral_type2 = 'OTHER' then referral_type2_num = 4;
	
	if gender = 'male' then gender_num = 1;
	if gender = 'female' then gender_num = 2;
	
	if MEDIJURI = 'A' then MEDIJURI_num = 1;
	if MEDIJURI = 'B' then MEDIJURI_num = 2;
	if MEDIJURI = 'C' then MEDIJURI_num = 3;
	if MEDIJURI = 'D' then MEDIJURI_num = 4;
	
	if diabetes_type = 'Type I' then Diabetes_type_num = 1;
	if diabetes_type = 'Type II' then Diabetes_type_num = 2;
	
	if elig_waiver = 'not on waiver' then elig_waiver_num = 1;
	if elig_waiver = 'on waiver' then elig_waiver_num = 2;
	
	if pro_offer = 'compliant' then pro_offer_num = 1;
	if pro_offer = 'noncompliant' then pro_offer_num = 2;
	
	if insurance_2 = 'GOVERNMENT INS' then insurance_num = 1;
	if insurance_2 = 'COMMERCIAL INS' then insurance_num = 2;
	if insurance_2 = 'N/A' then insurance_num = 3;
	
	if strip_brand='N/A' then strip_brand_num = 1;
	if strip_brand='OTHER' then strip_brand_num = 2;
	if strip_brand='CONTOUR' then strip_brand_num = 3;
	if strip_brand='FREESTYLE' then strip_brand_num = 4;
	if strip_brand='TRUE' then strip_brand_num = 5;
	if strip_brand='PRODIGY' then strip_brand_num = 6;
	if strip_brand='UNISTRIP' then strip_brand_num = 7;
	if strip_brand='ACCU-CHEK' then strip_brand_num = 8;
	
	if method_2 ='CGM' then method_num = 1;
	if method_2 ='SMBG' then method_num = 2;
run;

proc freq data=work.checkvif;
 	table strip_brand_num pro_offer_num elig_waiver_num diabetes_type_num 
 	medijuri_num gender_num referral_type2_num insurance_num insulin_cat method_num;
	run;

	*Correlation matrix w/ VIF;
proc reg data=work.checkvif;
  model cgm_conversion = strip_brand_num pro_offer_num elig_waiver_num diabetes_type_num 
 	medijuri_num gender_num referral_type2_num libre_prompt age_cat insurance_num insulin_cat 
 	times_testing member_inyears last_bill_indays method_num/ vif;
  title 'VIF table';
	run;
	quit;
