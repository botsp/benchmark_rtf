/* pharmaverseadam: one V8 member per XPT. Replace matching SAS datasets. */
%let xptdir=%sysget(HOME)/benchmark_rtf/adam;
%let sasdir=%sysget(HOME)/benchmark_rtf/adam;

options mautosource dlcreatedir;
libname adam "&sasdir";
options nodlcreatedir;

%macro convert_one(entry);
    %local member rows actual quotedpath saved_replace;
    %let member=%scan(&entry,1,.);
    filename rawxpt "&xptdir./&entry";
    filename testxpt "&sasdir./_import_%sysfunc(compress(%sysfunc(uuidgen()),-)).xpt";

    data _null_;
        length block $80;
        retain width 0 nextlen 645 nvars 0;
        retain obsblock bytes;
        if _n_=1 then do;
            fid=fopen('rawxpt','I',80,'F');
            bytes=input(compress(finfo(fid,'File Size (bytes)'),','),32.);
            rc=fclose(fid);
        end;
        infile rawxpt recfm=f lrecl=80;
        file testxpt recfm=f lrecl=80;
        input block $char80.;

        /* NAMESTR starts at byte 641; each 140-byte descriptor stores width at +4. */
        if _n_=8 then do;
            nvars=input(substr(block,49,10),10.);
            obsblock=9+ceil(nvars*140/80);
        end;
        if nextlen<=640+140*nvars and nextlen<=_n_*80 then do;
            width=width+input(substr(block,nextlen-(_n_-1)*80,2),s370fpib2.);
            nextlen=nextlen+140;
        end;
        if _n_=obsblock and substr(block,21,8)='OBSV8' and width>=80 then do;
            payload=bytes-80*_n_;
            n=input(substr(block,49,15),15.);
            if n=0 and mod(payload,width)<80 then do;
                n=floor(payload/width);
                substr(block,49,15)=put(n,15.);
                substr(block,64,15)=put(0,15.);
            end;
            if n>0 then call symputx('rows',n,'L');
            call symputx('quotedpath',quote(trim(pathname('testxpt')),"'"),'L');
        end;
        put block $char80.;
    run;
    %if &syserr ne 0 or not %length(&rows) %then %do;
        %put ERROR: [XPT] Cannot prepare &entry for import.;
        %abort cancel;
    %end;

    %xpt2loc(libref=work, filespec=&quotedpath);
    %if %sysfunc(fdelete(testxpt)) ne 0 %then
        %put WARNING: [XPT] Could not remove temporary copy of &entry.;
    filename testxpt clear;
    filename rawxpt clear;

    /* Do not replace a good dataset with an empty or incomplete import. */
    %let actual=0;
    proc sql noprint;
        select count(*) into :actual trimmed from work.&member;
    quit;
    %if &syscc>4 or &actual ne &rows %then %do;
        %put ERROR: [XPT] &entry expected &rows rows but imported &actual..;
        %abort cancel;
    %end;
    %let saved_replace=%sysfunc(getoption(replace));
    options replace;
    proc copy in=work out=adam memtype=data;
        select &member;
    run;
    options &saved_replace;
    %if &syserr ne 0 %then %abort cancel;
    proc delete data=work.&member; run;
    %put NOTE: [XPT] Saved ADAM.&member with &rows rows.;
%mend;

filename indir "&xptdir";
filename imports temp;
data _null_;
    length entry $256;
    file imports;
    did=dopen('indir');
    if not did or libref('adam') ne 0 then do;
        putlog 'ERROR: [XPT] Cannot open input or output directory.';
        abort cancel;
    end;
    do i=1 to dnum(did);
        entry=dread(did,i);
        if prxmatch('/^[A-Za-z_][A-Za-z0-9_]{0,31}\.xpt$/i',strip(entry)) then do;
            put '%convert_one(' entry +(-1) ');';
            count+1;
        end;
    end;
    rc=dclose(did);
    if count=0 then putlog 'WARNING: [XPT] No matching XPT files found.';
run;
%include imports;
filename indir clear;
filename imports clear;
libname adam clear;
