
Assume that use SAS Studio Academic as the production environment.


--Option1: Download the Repo into SAS Studio Academic(zip format, It requires that your SAS session can support Unzip command)
````
%let homedir=/home/keyao_smu0;
%let target=&homedir./benchmark;
filename repo "&target./benchmark_rtf.zip";
proc http
    url="https://github.com/botsp/benchmark_rtf/archive/refs/heads/main.zip"
    method="GET"
    out=repo;
run;
%put HTTP Status: &SYS_PROCHTTP_STATUS_CODE;
filename repo clear;
````

--Option2: Download files into SAS Studio Academic(one by one)






