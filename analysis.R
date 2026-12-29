# World Cup Attendance & Venue Planning / independent portfolio analysis
# Run source("analysis.R") in base R. Output goes to getwd().
# Source notes: tables hand-entered. Local dates, 2026. Missing = NA.
# [1] Boston Research Division p.3 (round-trip ticket sales and total scanned riders)
# https://www.bostonplans.org/getattachment/68e4e1a4-1ca3-4ee0-8533-4e584ac4bd07
# [2] MassDOT p.9 (June 17, 8am ticket snapshot)
# https://www.mass.gov/doc/world-cup-2026-update-presented-to-the-massdot-board-on-june-17-2026/download
# [3] Massachusetts confirms 14 round trips each match
# https://www.mass.gov/news/governor-healey-celebrates-successful-world-cup-operations-across-massachusetts
# [4] Boston Globe, 20,000 reported cap. June 13 reportedly sold out at 19,900.
# https://www.bostonglobe.com/2026/07/17/storylab/boston-world-cup-data/
# https://www.bostonglobe.com/2026/06/16/sports/world-cup-boston-live-news-norway-iraq/
# [5] NJ TRANSIT interagency report, Ridership & Service Data. Use NJT rows only.
# https://www.njtransit.com/press-releases/new-jersey-interagency-transportation-after-action-report-aar-njny-stadium-fifa
# [6] NYU C2SMART, combined rail area and shuttle bus terminal egress estimates
# https://c2smart.engineering.nyu.edu/worldcup-metlife/
bos <- read.csv("boston.csv",na.strings="")
bos$per_trip <- bos$sold/bos$trips
bos$benchmark <- bos$sold/20000
bos$lead <- as.integer(as.Date(paste0("2026/",bos$date),"%Y/%m/%d")-as.Date("2026-06-17"))
bos$late <- ifelse(bos$lead>0,bos$sold-bos$snapshot,NA)
nj <- read.csv("nj.csv")
nyu <- read.csv("camera.csv")
stopifnot(!anyDuplicated(nj$id),!anyDuplicated(nyu$id),all(nyu$id %in% nj$id),
 !anyDuplicated(bos$date),sum(bos$sold)==108940,sum(bos$trips)==98,
 sum(bos$snapshot,na.rm=TRUE)==69888,sum(nj$inbound+nj$outbound)==370358)
nj <- merge(nj,nyu,by="id",all.x=TRUE)
nj$delta <- nj$outbound-nj$inbound
nj$hourly <- nj$outbound*60/nj$mins
nj$camera_gap <- nj$estimate-nj$outbound
# Counterfactual: constant service rate, all traffic ready at once, no interruptions.
# This calculates processing time only. It does not estimate queue waits.
rates <- c(20000,22000,24000,26000)
duration <- outer(nj$outbound*60,rates,"/")
sensitivity <- data.frame(rate=rates,within60=colSums(duration<=60),
 within70=colSums(duration<=70),within80=colSums(duration<=80),max_min=apply(duration,2,max))
flags <- data.frame(threshold=c(.8,.85,.9,.95,1))
flags$matches <- sapply(flags$threshold,function(p) sum(bos$benchmark>=p))
print(bos); print(flags); print(nj); print(sensitivity)
print(mean(abs(nj$camera_gap),na.rm=TRUE))
stopifnot(sum(!is.na(nj$estimate))==5,all(nj$delta>0),sum(nj$mins<=60)==7,
 sum(bos$benchmark>=.9)==2,sensitivity$within60[3]==5)
fmt <- function(x) formatC(x,format="f",digits=0,big.mark=",")
ink <- "#142C42"; sea <- "#00685D"; warm <- "#A44222"; muted <- "#435D71"
pdf("Matchday_Transit.pdf",width=8.5,height=11,useDingbats=FALSE)
par(mar=rep(0,4),xaxs="i",yaxs="i",family="Helvetica")
txt <- function(x,y,s,size=10,c=ink,b=FALSE,a=0) text(x,y,s,adj=c(a,.5),cex=size/12,col=c,font=if(b)2 else 1)
rule <- function(y) segments(36,y,576,y,col="#CAD8DB")
page <- function(i,city,title,sub){
 plot.new();plot.window(c(0,612),c(792,0))
 txt(36,37,paste("2026 WORLD CUP    /    MATCHDAY TRANSIT     +     ",city),9,sea,TRUE)
 txt(576,37,paste(i,"/ 2"),9,muted,TRUE,1)
 txt(36,78,title,23,ink,TRUE);txt(36,108,sub,10.5);rule(131)
}
page(1,"FOXBOROUGH, MA","Same train schedule, different sales",
 "Boston ran 14 round trips per game. Ticket sales per scheduled round trip ranged from 779 to 1,421.")
txt(36,152,"DATE     FIXTURE",9,muted,TRUE)
txt(270,152,"SOLD",9,muted,TRUE,1);txt(347,152,"PER TRIP",9,muted,TRUE,1)
txt(367,152,"SHARE OF 20,000 REFERENCE",9,muted,TRUE)
for(i in 1:7){
 y <- 153+32*i
 txt(36,y,bos$date[i],9,muted);txt(75,y,bos$game[i]);txt(270,y,fmt(bos$sold[i]),10,ink,TRUE,1)
 txt(347,y,fmt(bos$per_trip[i]),10,ink,FALSE,1)
 p <- bos$benchmark[i];col <- if(p>=.9) warm else sea
 rect(367,y-5,517,y+5,col="#E5F0F0",border=NA)
 rect(367,y-5,367+150*p,y+5,col=col,border=NA)
 txt(576,y,sprintf("%.1f%%",100*p),10,col,TRUE,1)
}
segments(502,169,502,390,col=ink,lty=3);rule(400)
txt(36,425,"When should a planner review the schedule?",15,ink,TRUE)
txt(36,450,"At a hypothetical 90% alert threshold, June 13 and 19 would have triggered a review on final sales.")
txt(36,468,"An 85% threshold adds June 26. A 100% threshold flags nothing, even though June 13 reportedly sold out.")
txt(36,486,"A useful alert needs the actual sellable inventory for each match. The 20,000 figure is a reference only.")
txt(36,527,"What was visible on June 17?",15,ink,TRUE)
txt(36,552,"At 8 a.m., June 19 had sold 16,113 tickets. June 23 and 26 had sold 11,206 and 11,124. None had")
txt(36,570,"reached 90%. Another 2,994, 5,055 and 6,674 tickets sold respectively. The different lead times")
txt(36,588,"(2, 6 and 9 calendar days) prevent a like-for-like booking comparison.")
txt(36,628,"Next data request",14,sea,TRUE)
txt(36,652,"Collect inventory, cumulative net sales and scans at the same lead times across games. Record sellouts")
txt(36,670,"and ticket releases. Compare departures individually before considering any change in service.")
rule(696)
txt(36,718,"108,940 tickets sold    /    106,373 scanned riders    /    98 round trips",10,sea,TRUE)
txt(36,738,"Per-trip sales are averages, not observed loads. No match-level scans were imputed.",9,muted)
txt(36,755,"Sources [1-4]   City of Boston, MassDOT, Commonwealth of Massachusetts and The Boston Globe. URLs in R.",8.5,muted)
page(2,"EAST RUTHERFORD, NJ","How fast did fans leave by NJ TRANSIT?",
 "Outbound counts exceeded inbound counts at all eight matches. Seven matches cleared in 60 minutes.")
txt(36,152,"MATCH    FIXTURE",9,muted,TRUE)
for(i in 1:5)txt(c(272,344,406,472,576)[i],152,c("IN","OUT","GAP","MIN","OUT / HOUR")[i],9,muted,TRUE,1)
for(i in 1:8){
 y <- 151+29*i
 txt(36,y,paste0("#",nj$id[i]),9,muted);txt(80,y,nj$game[i])
 txt(272,y,fmt(nj$inbound[i]),10,ink,FALSE,1);txt(344,y,fmt(nj$outbound[i]),10,ink,TRUE,1)
 txt(406,y,paste0("+",nj$delta[i]),10,sea,TRUE,1)
 txt(472,y,nj$mins[i],10,if(nj$mins[i]>60)warm else ink,TRUE,1)
 txt(576,y,fmt(nj$hourly[i]),10,ink,FALSE,1)
}
rule(404)
txt(36,430,"A service target needs both a volume and a time window",14,ink,TRUE)
txt(36,455,"At a steady 24,000 passengers per hour, five games fit a 60-minute target and all eight fit 70 minutes.")
txt(36,473,"Even 26,000 per hour falls just short of the largest observed volume of 26,221 in an hour.")
txt(36,498,"ASSUMED PASSENGERS / HOUR",9,muted,TRUE)
for(i in 1:4){
 x <- 210+90*i
 txt(x,498,fmt(rates[i]),10,sea,TRUE,1)
 txt(x,520,paste(sensitivity$within60[i],"/ 8"),10,ink,TRUE,1)
 txt(x,540,paste(sensitivity$within70[i],"/ 8"),10,ink,TRUE,1)
}
txt(36,520,"Games within 60 minutes");txt(36,540,"Games within 70 minutes")
txt(36,566,"This scenario assumes a constant rate and everyone ready at once. It cannot estimate individual waits.",9,muted)
txt(36,603,"Can camera estimates replace agency counts?",14,ink,TRUE)
txt(36,628,"For five matched dates, NYU camera estimates of outbound traffic differed from NJ TRANSIT counts")
txt(36,646,"by 953 people on average in absolute terms. Four estimates were lower and one was higher. Camera")
txt(36,664,"coverage and counting boundaries differ. Keep the agency series for planning and flag discrepancies.")
rule(696)
txt(36,718,"183,532 inbound    /    186,826 outbound    /    3,294 more outbound movements",10,sea,TRUE)
txt(36,738,"These are directional movements, not unique people. The separate host committee shuttles are excluded.",9,muted)
txt(36,755,"Sources [5-6]   NJ TRANSIT interagency report, Ridership & Service Data, and NYU C2SMART. URLs in R.",8.5,muted)
dev.off()