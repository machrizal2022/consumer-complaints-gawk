# Consumer Complaint Analysis with GNU awk

[Read the HTML report](https://machrizal2022.github.io/consumer-complaints-gawk/)

I built a command line project to turn a large complaint export into a short quality and triage report. The script checks identifiers and dates, groups related products, and uses regular expressions to flag narratives for review. It reads the file once and outputs aggregate counts without printing individual complaint text.

## Try it with the included sample

Use GNU awk **5.3 or newer** for standard CSV parsing. The small example is synthetic and covers quoted commas, escaped quotes, a multiline narrative, invalid IDs and an invalid leap date. It does not require a data download.

```bash
git clone https://github.com/machrizal2022/consumer-complaints-gawk.git
cd consumer-complaints-gawk
gawk --csv -f src/complaints.awk samples/complaints.csv
bash tests/check.sh
```

The example reads **12 records**, finds **2 invalid IDs**, and flags **1 possible credit card fraud mention** and **3 wait mentions with a stated duration**. The test compares the full report with [the expected output](tests/expected-summary.txt).

## Use the example dataset

Download [complaints.csv from Google Drive](https://drive.google.com/file/d/17tvZ9bWTiLRbiMbVJiGs1rysMLs3rEVD/view?usp=drive_link) and save it as `complaints.csv` in the project folder. The export used for this project keeps each record on one line and contains some literal quotation marks in unquoted descriptions. Use legacy mode for this specific export.

```bash
gawk -v input_format=legacy -f src/complaints.awk complaints.csv
```

Use `--csv` for standard CSV files with quoted fields or embedded newlines. Legacy mode reads one physical line per record and skips rows with an unexpected field count. The full export stays outside Git.

## What the report checks

| Check | Rule |
| --- | --- |
| Complaint IDs | Count records where the trimmed ID is exactly seven digits. Report invalid IDs and rows with unexpected field counts separately. |
| Date coverage | Validate calendar dates in `DD/MM/YYYY` or `YYYY-MM-DD` form, with optional hours and minutes. Show the first and last date among records with a nonempty ID other than `NA`. Dates without times display as midnight. |
| Product ranking | Merge obvious label variants, keep missing products as `Unknown`, and show the five largest groups among valid IDs. |
| Student loans | Count narratives that mention the term and report the first and last valid dates for those matches. |
| Possible card fraud | Look for card context and terms such as unauthorized, stolen or fraudulent. Exclude explicit phrases such as “no fraud”. |
| Reported waits | Look for a wait or delay phrase near a duration. Count the unit in the first recognized duration for each matching complaint. |

The narrative rules identify text worth reviewing. The counts depend on the wording people use and on the regular expressions. They cannot confirm that fraud occurred or measure service performance by themselves.

The required headers are `Complaint_ID`, `Date_received`, `Product` and `Consumer_complaint_narrative`. Extra columns are allowed, and the column order is flexible.

[GNU awk documentation for CSV input](https://www.gnu.org/software/gawk/manual/gawk.html#Comma-Separated-Fields)
