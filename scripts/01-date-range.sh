gawk 'BEGIN{
  FPAT = "([^,]*)|(\"([^\"]|\"\")*\")"
}
NR>1 && $1!="NA"{
  d = $2
    if (match(d,/^([0-9]{2})\/([0-9]{2})\/([0-9]{4})([[:space:]]+[0-9]{2}:[0-9]{2})?$/,m)) {
    dd=m[1]; mm=m[2]; yy=m[3]; tm=m[4]
    if (tm=="") tm=" 00:00"
    key = yy mm dd substr(tm,2)
    print key "\t" dd "/" mm "/" yy tm
  }
}' consumer_complaints.csv |
sort |
awk 'NR==1{print "Earliest:", $2, $3} {last=$2" "$3} END{print "Latest:", last}'
