
This step would prepare the adam for benchmark usgae, it's using the public/non-sensitive adam datasets from [{pharmaverseadam}](https://cran.r-project.org/web/packages/pharmaverseadam/index.html).

First, we can just download the converted-ready adam sas datasets; Or manually download xpt from this page or R, and use [convert_xpt_to_sas.sas](https://github.com/botsp/benchmark_rtf/blob/main/adam/_03_convert_xpt_to_sas.sas) to conduct the conversion.

**Note on XPT-to-SAS7BDAT Conversion**

The **behavior of %xpt2loc may vary across SAS environments** and maintenance releases. During testing, differences were observed between SAS OnDemand for Academics (SAS 9.4 M9) and a commercial SAS environment (SAS 9.4 M7). In particular, certain XPT V8 files may be converted into SAS7BDAT datasets containing zero observations despite retaining the correct variable metadata.

If you choose to start from the XPT files, please use conversion code appropriate for your SAS environment and verify the resulting observation counts before proceeding.

Alternatively, you may download and use the SAS7BDAT files provided here directly to bypass the conversion step.

