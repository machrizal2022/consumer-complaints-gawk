# Analyse complaint records without emitting individual narratives.
BEGIN {
    if ("CSV" in PROCINFO) {
        if (input_format == "legacy") fail("Choose either --csv or legacy mode.")
    } else if (input_format == "legacy") {
        FPAT = "([^,]*)|(\"([^\"]|\"\")*\")"
    } else {
        fail("Use --csv for standard CSV or -v input_format=legacy for a one-line export.")
    }

    wait_term = "\\<(wait(ed|ing)?|waiting time|on hold|held|delay(ed|s)?|queue(d)?)\\>"
    wait_duration = "\\<(over |more than |about |at least )?([0-9]+([.][0-9]+)?|one|two|three|four|five|six|seven|eight|nine|ten|several|a few|an|a|half an)\\s*(seconds?|secs?|minutes?|mins?|hours?|hrs?|days?|weeks?|months?|years?)\\>"
    wait_pattern = wait_term "[^.!?;]{0,75}" wait_duration "|" wait_duration "[^.!?;]{0,75}" wait_term
}

function fail(message) {
    print "complaints: " message > "/dev/stderr"
    failed = 1
    exit 2
}

function trim(value) {
    gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
    return value
}

function field(number,    value) {
    value = $number
    if (input_format == "legacy" && value ~ /^"([^"]|"")*"$/) {
        value = substr(value, 2, length(value) - 2)
        gsub(/""/, "\"", value)
    }
    return value
}

FNR == 1 {
    delete columns
    field_count = NF
    for (i = 1; i <= NF; i++) {
        name = trim(field(i))
        if (i == 1) sub(/^\xef\xbb\xbf/, "", name)
        if (name in columns) fail("Duplicate CSV header: " name)
        columns[name] = i
    }
    if (!("Complaint_ID" in columns) || !("Date_received" in columns) ||
        !("Product" in columns) || !("Consumer_complaint_narrative" in columns)) {
        fail("Expected Complaint_ID, Date_received, Product and Consumer_complaint_narrative.")
    }
    headers++
    next
}

{
    records++
    if (NF != field_count) {
        malformed++
        next
    }

    id = trim(field(columns["Complaint_ID"]))
    received = datetime_key(trim(field(columns["Date_received"])))
    if (id != "" && tolower(id) != "na" && received != "") {
        if (first_date == "" || received < first_date) first_date = received
        if (last_date == "" || received > last_date) last_date = received
    }

    if (id !~ /^[0-9]{7}$/) {
        invalid_id++
        next
    }
    valid_id++
    if (received == "") invalid_date++

    product = product_group(field(columns["Product"]))
    products[product]++

    narrative = tolower(trim(field(columns["Consumer_complaint_narrative"])))
    if (narrative == "" || narrative == "na") next
    narr_count++
    gsub(/[[:space:]]+/, " ", narrative)

    if (narrative ~ /\<student[ -]+loans?\>/) {
        student_count++
        if (received != "") {
            if (first_student == "" || received < first_student) first_student = received
            if (last_student == "" || received > last_student) last_student = received
        }
    }
    if (card_fraud(product, narrative)) fraud_count++
    if (narrative ~ wait_term && narrative ~ wait_duration &&
        match(narrative, wait_pattern)) {
        wait_count++
        phrase = substr(narrative, RSTART, RLENGTH)
        match(phrase, wait_duration, duration_parts)
        wait_units[time_unit(duration_parts[4])]++
    }
}

function datetime_key(value,    date, year, month, day, hour, minute, days, leap) {
    if (match(value, /^([0-9]{2})\/([0-9]{2})\/([0-9]{4})([[:space:]]+([0-9]{2}):([0-9]{2}))?$/, date)) {
        day = date[1] + 0
        month = date[2] + 0
        year = date[3] + 0
    } else if (match(value, /^([0-9]{4})-([0-9]{2})-([0-9]{2})([[:space:]T]+([0-9]{2}):([0-9]{2}))?$/, date)) {
        year = date[1] + 0
        month = date[2] + 0
        day = date[3] + 0
    } else {
        return ""
    }

    hour = date[5] + 0
    minute = date[6] + 0
    if (year < 1 || month < 1 || month > 12 || day < 1 || hour > 23 || minute > 59) return ""
    leap = year % 400 == 0 || (year % 4 == 0 && year % 100 != 0)
    days = month == 2 ? 28 + leap : (month == 4 || month == 6 || month == 9 || month == 11 ? 30 : 31)
    if (day > days) return ""
    return sprintf("%04d-%02d-%02d %02d:%02d", year, month, day, hour, minute)
}

function product_group(value,    key) {
    value = trim(value)
    key = tolower(value)
    if (key == "" || key == "na") return "Unknown"
    if (key ~ /bank account or service|checking or savings/) return "Checking or savings"
    if (key ~ /credit reporting|credit repair/) return "Credit reporting"
    if (key ~ /credit card|prepaid card/) return "Credit card"
    if (key ~ /consumer loan|personal loan$/) {
        if (key !~ /payday|title/) return "Personal loan"
    }
    if (key ~ /payday|title loan/) return "Payday or title loan"
    if (key ~ /debt collection/) return "Debt collection"
    if (key ~ /money transfer|virtual currency/) return "Money transfer or virtual currency"
    if (key ~ /student loan/) return "Student loan"
    if (key == "mortgage") return "Mortgage"
    return value
}

function card_fraud(product, narrative,    card, fraud, excluded) {
    card = product == "Credit card" || narrative ~ /\<credit[ -]?card(s)?\>/
    fraud = narrative ~ /\<(fraud(ulent)?|unauthori[sz]ed|stolen|scam(med)?|unrecogni[sz]ed|identity theft|unknown transaction)\>/
    excluded = narrative ~ /\<(no fraud|not fraud|not fraudulent)\>/ ||
        (product == "Credit reporting" && narrative !~ /\<credit[ -]?card(s)?\>/)
    return card && fraud && !excluded
}

function time_unit(unit) {
    if (unit ~ /^(sec|second)/) return "Seconds"
    if (unit ~ /^(min|minute)/) return "Minutes"
    if (unit ~ /^(hr|hour)/) return "Hours"
    if (unit ~ /^day/) return "Days"
    if (unit ~ /^week/) return "Weeks"
    if (unit ~ /^month/) return "Months"
    if (unit ~ /^year/) return "Years"
    return "Unknown"
}

function by_count(left, left_count, right, right_count) {
    return left_count == right_count ? (left < right ? -1 : left != right) : right_count - left_count
}

function show(value) {
    return value == "" ? "No match" : value
}

END {
    if (failed) exit 2
    if (!headers) fail("The input is empty or has no CSV header.")

    printf "Consumer complaints summary\n"
    printf "Records read: %d\nRows skipped for unexpected field count: %d\n", records, malformed
    printf "Valid seven digit IDs: %d\nInvalid IDs: %d\n", valid_id, invalid_id
    printf "Missing or invalid dates among valid IDs: %d\n", invalid_date
    printf "Earliest dated complaint: %s\nLatest dated complaint: %s\n", show(first_date), show(last_date)
    printf "\nProducts among valid IDs (%d groups)\n", length(products)
    total_products = asorti(products, names, "by_count")
    for (i = 1; i <= total_products && i <= 5; i++)
        printf "%8d  %s\n", products[names[i]], names[i]
    printf "\nNarratives available: %d\n", narr_count
    printf "Student loan mentions: %d\n", student_count
    printf "First dated student loan mention: %s\nLast dated student loan mention: %s\n", show(first_student), show(last_student)
    printf "Possible credit card fraud: %d\n", fraud_count
    printf "Wait mentions with a stated duration: %d\n", wait_count
    total_units = asorti(wait_units, units, "by_count")
    for (i = 1; i <= total_units; i++)
        printf "%8d  %s\n", wait_units[units[i]], units[i]
}
