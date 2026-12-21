gawk 'BEGIN{
 FPAT="([^,]*)|(\"([^\"]|\"\")*\")"; OFS=","
}
NR==1 {print; next}
{
  id=$1
  gsub(/^"|"$/,"",id); gsub(/^[[:space:]]+|[[:space:]]+$/,"",id)

  if (id ~ /^[0-9]{7}$/) {
    d=$2; gsub(/^"|"$/,"",d)
    split(d,a," ")
    $2=a[1]
    print
  }
}' consumer_complaints.csv > filtered_complaints.csv
