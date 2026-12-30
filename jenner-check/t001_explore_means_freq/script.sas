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

proc means data= &data n nmiss min mean median max;
	var &var_num; 
	run; 

** CHECKING CATEGORICAL VARIABLES;
proc freq data=&data;
	table &var_cat;
	run;

proc freq data=&data order=freq nlevels;
	table &var_cat2;
	run;
proc tabulate data=&data;
	var &var_date;
	table &var_date ,n nmiss (min mean median max)*f=mmddyy10.; 
	run;
proc univariate data=&data;
	var &var_num; 
	histogram / normal;
	run;
