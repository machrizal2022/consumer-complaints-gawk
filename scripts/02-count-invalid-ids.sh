gawk 'BEGIN{
  FPAT="([^,]*)|(\"([^\"]|\"\")*\")"
}
NR>1{
  id=$1
  gsub(/^"|"$/,"",id); gsub(/^[[:space:]]+|[[:space:]]+$/,"",id)
  low=tolower(id)
 if (id=="" || low=="na" || id !~ /^[0-9]{7}$/) c++
}
END{print c+0}' consumer_complaints.csv
