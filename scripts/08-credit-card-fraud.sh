gawk 'BEGIN{FPAT="([^,]*)|(\"([^\"]|\"\")*\")"}
NR>1{
 gsub(/^"|"$/,"",$3); gsub(/^"|"$/,"",$7)
 p=tolower($3); n=tolower($7)

    cc = (p~/credit.*card/ || n~/credit.card|creditcard|cc\b|(visa|master|amex|discover).card/)

 fraud = n~/(fraud|unauthori[sz]ed|stolen|scam|fake|bogus|deceit|identity.theft|account.compromise|account.hacked|never.made|did.not.make|unrecogni[sz]ed|suspicious.charge|unknown.transaction|never.authorized|without.permission|not.my.purchase)/

    exclude = n~/(credit.report|credit.score|credit.bureau|no.fraud|not.fraud|dispute.resolution)/

    if(cc && fraud && !exclude) c++
}
END{print c+0}' filtered_complaints.csv
