# Consumer Complaint Analysis with GNU awk

[Read the HTML report](https://machrizal2022.github.io/consumer-complaints-gawk/)

I used GNU awk and regular expressions to inspect a CSV export of consumer complaints. I checked the dates and IDs first, then used the filtered file to compare product categories and search the narratives. The scripts contain the original shell commands.

## What I found

The records I included in the date check ran from **1 December 2011 at 00:54** to **7 January 2020 at 22:22**. The ID check found **285,336 invalid IDs**. After filtering, the analysis reported **12 product categories**. The first and last dated matches for the literal phrase **Student loan** fell on 28 March 2015 and 5 December 2019.

The narrative searches matched **14,614 complaints with possible credit card fraud language** and **128,676 complaints about long waits**. These figures count text matches. The wait rule included exact durations as well as phrases such as “still waiting”.

## Run the commands

Use an interactive Bash terminal with GNU awk and the standard utilities `sort`, `uniq`, `tee` and `head`. Clone the repository first.

```bash
git clone https://github.com/machrizal2022/consumer-complaints-gawk.git
cd consumer-complaints-gawk
```

Download `complaints.csv` and save it in the repository folder as `consumer_complaints.csv` to match the original commands. [Example data on Google Drive](https://drive.google.com/file/d/17tvZ9bWTiLRbiMbVJiGs1rysMLs3rEVD/view?usp=drive_link)

### Check and filter the CSV

Check the date range and count invalid IDs. The filter keeps records with seven digit IDs and removes the time from the date column. The preview shows the header and first two filtered records.

```bash
bash scripts/01-date-range.sh
bash scripts/02-count-invalid-ids.sh
bash scripts/03-filter-complaints.sh
bash scripts/04-preview-filtered-file.sh
```

### Search the filtered records

The remaining commands use `filtered_complaints.csv`. They find the first and last student loan mentions, group the products, and count complaints that match the fraud or wait rules.

```bash
bash scripts/05-student-loan-dates.sh
bash scripts/06-product-categories.sh
bash scripts/07-top-five-products.sh
bash scripts/08-credit-card-fraud.sh
bash scripts/09-long-waits.sh
```

The student loan search displays the matching records in your own terminal. The product category script uses `/dev/tty` to display the category names as it counts them.

[See the workflow and results in the HTML report](https://machrizal2022.github.io/consumer-complaints-gawk/#workflow)
