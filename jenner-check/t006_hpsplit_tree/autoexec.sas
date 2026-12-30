options obs=100; /* cap input rows for the captured run */

/* Stand-in for the confidential patient file the script imports: 96 invented rows with the same column names. */
libname Cproject ".";
data cproject.ads;
	length patientid 8 gender $6 method $20 diabetes_type $8 elig_waiver $15 pro_offer $12
	       brand $40 state $2 referral_type $20 insurance $30;
	format conversion_date start_date bill_date libre_prompt_date mmddyy10.;
	do i = 1 to 96;
		patientid = 1000 + i;
		gender = ifc(mod(i*7,5) < 3, 'female', 'male');
		diabetes_type = ifc(mod(i,3) = 0, 'Type I', 'Type II');
		elig_waiver = ifc(mod(i,4) = 0, 'on waiver', 'not on waiver');
		pro_offer = ifc(mod(i,5) = 0, 'noncompliant', 'compliant');
		brand = scan('CONTOUR NEXT STRIPS 50CT|FREESTYLE NEO STRIPS 50CT|TRUE METRIX STRIPS 50CT|PRODIGY ALL-IN-ONE STRIPS 50CT|UNISTRIP STRIPS 50CT|RETAIL GUIDE STRIPS 50CT|EMBRACE STRIPS 50CT', mod(i,7)+1, '|');
		if mod(i,11) = 0 then brand = ' ';
		state = scan('NY|IL|TX|CA|FL|OH|WA|PA|GA|AZ', mod(i*3,10)+1, '|');
		referral_type = scan('MARKETING|UHC Agent|HOSPITAL|PHYSICIAN|INTERNET|BROKER|Unknown|PHARMACY|INSURANCE BROKER', mod(i*5,9)+1, '|');
		insurance = scan('MEDICARE PART B|AETNA PPO|MEDI-CAL HMO|BLUE CROSS|TRICARE|CIGNA|UNITED HEALTH', mod(i*3,7)+1, '|');
		if mod(i,13) = 0 then insurance = ' ';
		age = 8 + mod(i*17, 78);
		insulin_usage = mod(i*5, 9);
		times_testing = 1 + mod(i*3, 6);
		if mod(i,17) = 0 then times_testing = .;
		start_date = '01jan2012'd + mod(i*37, 2000);
		bill_date = '01mar2019'd + mod(i, 40);
		/* conversion odds depend on referral, age and insurance so the models have signal */
		p = 0.15 + 0.25*(mod(i*5,9) in (2,3,4)) + 0.20*(age < 40) + 0.15*(mod(i*3,7) in (1,2));
		if mod(i*29, 100) / 100 < p then do;
			method = 'on CGM';
			conversion_date = '01apr2019'd - mod(i, 60);
			libre_prompt_date = conversion_date - 10;
		end;
		else do;
			method = 'finger stick';
			conversion_date = .;
			if mod(i,6) = 0 then libre_prompt_date = '01feb2019'd; else libre_prompt_date = .;
		end;
		output;
	end;
	drop i p;
run;
