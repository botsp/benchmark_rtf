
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

--Option2: Download the Repo and manually upload


--**Option3**: Connect it to Github Repo
<img width="1470" height="704" alt="image" src="https://github.com/user-attachments/assets/807c5f6d-5d33-457f-9795-0114b3166e01" />


