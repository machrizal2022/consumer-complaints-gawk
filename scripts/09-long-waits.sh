gawk 'BEGIN{
 FPAT="([^,]*)|(\"([^\"]|\"\")*\")"
 IGNORECASE=1

 B="(^|[^[:alnum:]_])"
 E="([^[:alnum:]_]|$)"

TIME_UNIT="(second|sec|seconds|minute|min|minutes|hour|hr|hrs|hours|day|days|week|weeks|month|months|year|years)"
  NUM="([0-9]+(\\.[0-9]+)?)"
  TIME_RE=NUM "[[:space:]]*" TIME_UNIT
  ALT_TIME="(over|past|since|within|after|beyond)[[:space:]]+[0-9]+[[:space:]]+(week|month|year)"
}
FNR==1{ next }
{
  t=$7
  gsub(/^"|"$/,"",t); gsub(/^[[:space:]]+|[[:space:]]+$/,"",t)
  tl=tolower(t)
  if (match(tl, B "(waitlist|await|weight)" E)) next
  if (match(tl, "(time[- ]?frame|life[- ]?time|real[- ]?time|part[- ]?time|full[- ]?time)")) next
  if (match(tl,
"(internet.*slow|connection.*slow|wifi.*slow|network.*slow|download.*slow|upload.*slow)"))
next
  if (match(tl, "(payment.*due|bill.*due|due.*date|overdue.*payment|mortgage.*due)")) next
  pair1 = (tl ~ /(wait|waiting|waited|hold(ing)?|held|delay(ed)?|queue(d)?|stuck|stalled).*(long|time|hour|hr|minute|min|day|week|month|year|forever|ages|extended|excessive|unreasonable|prolonged)/)
  pair2 = (tl ~ /(long|time|year|forever|ages|extended|excessive|unreasonable|prolonged).*(wait|waiting|waited|hold(ing)?|held|delay(ed)?|queue(d)?|stuck|stalled)/)
  took = (tl ~ /took.*(long|forever|too long)/)
  phrase = (tl ~ /(been waiting|still waiting|kept waiting|made.*wait|had to wait)/)
  slow = (tl ~ /(slow.*process|slow.*service|slow.*response|ridiculously.*slow)/)
  hold4 = (tl ~ /(on hold.*for|hold.*for *[0-9]+|transfer.*transfer|endless.*loop)/)
  tout = (tl ~ /(timeout|time.*out|timed.*out|expired.*wait)/)
  norep = (tl ~ /(no[[:space:]]*response|unresponsive|no[[:space:]]*reply|no[[:space:]]*call[[:space:]]*back|callback)/)
  near_d1 = match(tl, TIME_RE ".*(wait|waiting|hold|response)")
  near_d2 = match(tl, "(wait|waiting|hold|response).*" TIME_RE)
 near_d = (near_d1 || near_d2)

 emotion = (tl ~ /(frustrated|annoyed|upset|angry).*(wait|waiting|delay|hold|response|customer.*service|support)/) ||
        (tl ~ /(wait|waiting|delay|hold|response|customer.*service|support).*(frustrated|annoyed|upset|angry)/)

 still_patterns = (tl ~ /(still.*processing|still.*reviewing|still.*pending|still.*waiting|yet.*to.*(receive|hear|get.*back))/)

 process = (tl ~ /(approval.*delay|processing.*slow|review.*taking.*(long|time)|application.*(pending|delay)|status.*(pending|stuck))/)

 cs_slow = (tl ~ /(customer.*(service|support).*(slow|terrible|poor|unresponsive)|support.*(slow|unresponsive|terrible)|help.*desk.*(slow|unresponsive))/)

 never_patterns = (tl ~ /(never.*(heard.*back|received.*response|got.*call.*back|respond|reply|contact|follow))/)

 comparative = (tl ~ /(longer.*than.*(expected|promised|usual)|more.*time.*than.*(expected|promised)|should.*(not.*take.*this.*long|have.*been.*faster)|expected.*(quicker|faster).*(response|service))/)

 specific_time = (tl ~ /(several|multiple|many).*(hour|day|week|month).*(wait|delay|hold|processing|review)/) ||
          (tl ~ /(wait|delay|hold|processing|review).*(several|multiple|many).*(hour|day|week|month)/)

 alt_dur = match(tl, ALT_TIME) && (tl ~ /(wait|waiting|response|process|review|approval|contact|service)/)

 informal_time = (tl ~ /(forever|eternity|ages).*(wait|response|service|process)/) ||
         (tl ~ /(wait|response|service|process).*(forever|eternity|ages)/)

 delayed_resp = (tl ~ /(follow.*up.*(delay|never|still.*wait)|callback.*(delay|never.*receiv|still.*wait)|promised.*(call|email|contact).*(never|still.*wait))/)

 if (pair1 || pair2 || took || phrase || slow || near_d || hold4 || tout || norep ||
    emotion || still_patterns || process || cs_slow || never_patterns ||
    comparative || specific_time || alt_dur || informal_time || delayed_resp) c++
}
END{ print c+0 }' filtered_complaints.csv
