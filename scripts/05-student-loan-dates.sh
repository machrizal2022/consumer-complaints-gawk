gawk 'BEGIN{
  FPAT="([^,]*)|(\"([^\"]|\"\")*\")"
}
NR>1{
  date=$2; text=$7
  if (!match(date,/^[0-9]{2}\/[0-9]{2}\/[0-9]{4}$/)) next
  if (index(text,"Student loan")){
    split(date,a,"/")
    key = a[3] a[2] a[1]
    print key "\t" date "\t" $0
  }
}' filtered_complaints.csv | sort | awk 'NR==1{print "FIRST:\n"$0} {last=$0} END{print "\nLAST:\n"last}'
