#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
export LC_ALL=C

gawk --csv -f src/complaints.awk samples/complaints.csv | diff -u tests/expected-summary.txt -

legacy_summary=$(
    printf '%s\n' 'Complaint_ID,Date_received,Product,Consumer_complaint_narrative' \
        '1000200,01/01/2020,Credit card,I waited two weeks for an update about my suspicious account.' \
        '1000201,02/01/2020,Student loan' \
        '123,02/01/2020,Student loan,An artificial row.' |
        gawk -v input_format=legacy -f src/complaints.awk
)
printf '%s\n' "$legacy_summary" | grep -qx 'Rows skipped for unexpected field count: 1'
printf '%s\n' "$legacy_summary" | grep -qx 'Invalid IDs: 1'
printf '%s\n' "$legacy_summary" | grep -qx 'Wait mentions with a stated duration: 1'

if printf '%s\n' 'Wrong,Header' | gawk --csv -f src/complaints.awk > /dev/null 2>&1; then
    printf '%s\n' 'Expected the script to reject a missing header.' >&2
    exit 1
fi

printf '%s\n' 'Passed standard CSV, legacy export, and missing header checks.'
