# benchmark_rtf

- Dummy183 SAS benchmark         

Generate 127 clinical tables and 56 listings in RTF using the public example ADaM datasets from [{pharmaverseadam}](https://github.com/pharmaverse/pharmaverseadam).

The reports were generated in **SAS Studio Academic**, a free SAS environment. This repository contains the SAS programs, metadata catalogs and generated RTF reports. The source ADaM datasets and SAS runtime are not included.

The generated reports support a supplementary benchmark for [ReporTOON](https://github.com/botsp/ReporTOON).

You can **download the RTF [outputs](https://github.com/botsp/benchmark_rtf/tree/main/rtf_outputs) provided here directly for benchmarking**. To reproduce these outputs or learn more about their basic information, please follow the steps below.



## Quick start

1. Clone this repository or extract its source archive into SAS Studio Academic. Keep the directory structure intact. Use the actual repository directory as `CodeDir`.
2. Make the input SAS datasets available in SAS Studio Academic and choose a separate, writable output directory. Keep the code, input and output directories separate.
3. Edit the three path assignments at the top of [01_config.sas](01_config.sas): `CodeDir`, `AdamDir` and `OutputDir`. Use absolute paths without surrounding quotes or trailing separators. Spaces are allowed; avoid commas, quotes, semicolons, parentheses and SAS macro triggers (`&`, `%`) in paths.
4. **Submit the entire `01_config.sas` in a fresh SAS session.** It loads [00_master.sas](00_master.sas) automatically. No working-directory change, AUTOEXEC, manual LIBNAME, Python installation or shell command is needed to run the SAS report programs.
5. Save the SAS log. Check the results as described below. Reset the session before another submission; opening another editor tab does not reset it.

`CodeDir` is the directory containing the two top-level SAS files. In SAS Studio Academic, all paths refer to files and folders available within the SAS environment, not your local computer. Keep the repository directory structure, filenames and metadata CSVs intact.

## Selecting reports

Change only `Only` in the configuration. `ALL` is the default. To test the setup, first run a small selection, then start a fresh session for ALL.

```sas
%let Only = T001 T121 L033;
```

One ID is also valid. Use spaces, not commas or ranges. Selection determines membership, not execution order. Unknown and repeated IDs stop the run. A full run validates the 11 input profiles before generating reports. A subset uses the existing study and selected module checks without requiring unrelated datasets. A subset is not a substitute for full validation.

## Results and verification

Each run creates `dummy183-run-YYYYMMDDThhmmss` under `OutputDir`. Earlier runs are not overwritten. The timestamp comes from the SAS session clock.

| Result | What to check |
| --- | --- |
| `tables/` | One RTF per selected table; 127 for ALL. |
| `listings/` | One RTF per selected listing; 56 for ALL. |
| `Run-Status.txt` | Each requested ID appears once. Match the stem plus `.rtf` to the catalog. |
| `Checks.csv` | Every check is `PASS`, with nonmissing `Observed` equal to `Expected`. |
| `qc/` | RunStatus, SuiteChecks, denominators, report-level data and analysis diagnostics. |

For ALL, look for these messages in the SAS log:

```text
NOTE: [Dummy183] Planned=183 DistinctIDs=183 FailedOrBlocked=0
NOTE: [Dummy183] 183 reports generated. Checks passed. Check Word layout separately.
```

Review errors, warnings and unexpected notes even if the messages appear. If the log ends before the final message, verify the complete status file, QC results and actual RTFs before accepting the run. An aborted run can leave a partial directory without final status files. For the benchmark input data, all 183 reports are expected to be `GENERATED`; investigate any `GENERATED-EMPTY` rather than treating it as equivalent. `BLOCKED` or failed checks invalidate the run. Do not merge partial runs.

The published [rtf_outputs](rtf_outputs) directory contains the generated tables, listings, `Run-Status.txt` and `Checks.csv`. The `qc/` directory is not included in the published outputs. QC datasets can contain subject-level records; keep them with the run in your SAS environment rather than adding them to the repository.

## Reproducibility

In a full ALL run in SAS Studio Academic, all 183 reports were generated and all 1,276 QC checks passed. Every check had a nonmissing `Observed` value equal to `Expected`.

The generated reports contain 29,337 SAS logical report pages. These counts refer to report blocks, not physical pages rendered by Word. The QC checks validate the programmed calculations and consistency checks; they do not establish complete clinical accuracy or rendered-layout fidelity.

For repeat runs, compare the same input data version, report selection and program version. Check the report set, titles, columns, ordering, values, logical pagination and QC results.

The benchmark population is 306 subjects, including 254 safety subjects (86 placebo, 72 high dose and 96 low dose by actual treatment). There are 1,122 treatment-emergent events in 217 subjects. Report-specific populations and denominators take precedence over these study totals.

T121 retains the 1,512 selected ADPP records in `QC.T121source`. It collapses profiles identical across the selected fields except SRCSEQ, not merely records with equal measurements. Expect 504 subject-parameter profiles from 168 subjects, with 0/72/96/168 observed per parameter in placebo/high/low/total. ADPP does not distinguish sampling intervals. Inconsistent profiles block T121; inspect `QC.T121issues` and the log.

RTF footers intentionally show the real generation date and time. Preserve the originals. For content comparisons, disregard only the changing run metadata, not clinical dates. RTF byte counts, hashes, token counts, font substitution and physical page breaks may differ by run or environment. SAS QC does not verify the physical layout or guarantee byte-identical files. If rendered-layout validation is needed, review the reports in the intended viewer separately.

## Troubleshooting

- **Missing module or profile:** verify the extraction, `CodeDir`, access permissions and filename case. Do not mix modules from different releases.
- **ADAM, QC or reserved WORK members already exist:** start a new SAS session. Do not delete existing user libraries to force a rerun.
- **Profile mismatch:** check the dataset version, study, keys and variable types against the input catalog. Do not disable checks or edit counts to force acceptance.
- **Cannot create output:** verify the parent directory exists, is writable and has sufficient free space. If the timestamp is already in use, retry in a fresh session at a later time.
- **Unexpected output or QC failure:** keep the full log and the run directory. Investigate the first diagnostic and the affected ID before rerunning.

Independent replication on a second SAS installation remains pending.
