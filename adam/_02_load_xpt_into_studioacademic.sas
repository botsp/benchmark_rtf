/* To download xpt from Repo(https://github.com/botsp/benchmark_rtf/tree/main/adam) and then add to SAS Studio Academic */
/* Create a folder named as adam */

filename home "~";
%let homedir=%sysfunc(pathname(home));
%macro download_adam;
%let files=adab adae adapet_neuro adbcva_ophtha
adce_vaccine adcm adcoeq_metabolic adeg adex
adface_vaccine adis_vaccine adlb adlb_metabolic
adlb_neuro adlbhy admh adnv_neuro adoe_ophtha
adpc adpp adppk adrs_onco adsl adsl_vaccine
adtpet_neuro adtr_onco adtte_onco advfq_ophtha
advs advs_metabolic advs_peds;

%let n=%sysfunc(countw(&files));
%do i=1 %to &n;
    %let f=%scan(&files,&i);
    filename xpt "&homedir./ADaM/&f..xpt" recfm=n;
    proc http
        url="https://raw.githubusercontent.com/botsp/benchmark_rtf/main/adam/&f..xpt"
        method="GET"
        out=xpt;
    run;
    %put Downloaded &f..xpt - HTTP &SYS_PROCHTTP_STATUS_CODE;
    filename xpt clear;
%end;
%mend;
%download_adam;
