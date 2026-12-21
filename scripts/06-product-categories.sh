gawk 'BEGIN{
  FPAT="([^,]*)|(\"([^\"]|\"\")*\")"
}
NR>1{
  product = $3
  gsub(/^"|"$/, "", product)
  gsub(/^[[:space:]]+|[[:space:]]+$/, "", product)
  pl = tolower(product)
  if (pl ~ /bank account or service/ || pl == "checking or savings account" ||
toupper(product)=="NA") {
    product="Checking or savings"
  } else if (pl ~ /consumer loan/) {
    product="Personal loan"
  } else if (pl ~ /credit card or prepaid card/) {
    product="Credit card"
  } else if (pl ~ /credit reporting|credit repair/) {
    product="Credit reporting, credit repair services, or other personal consumer reports"
  } else if (pl ~ /debt collection/) {
    product="Debt collection"
  } else if (pl ~ /money transfer|money transfers|virtual currency/) {
    product="Money transfer, virtual currency, or money service"
  } else if (pl ~ /payday loan|title loan|personal loan/) {
    product="Payday loan"
  } else if (pl ~ /other financial service/) {
    product="Deposit advance"
  }
  print product
}' filtered_complaints.csv | sort | uniq | tee /dev/tty | awk 'END{print "unique value product column:", NR}'
