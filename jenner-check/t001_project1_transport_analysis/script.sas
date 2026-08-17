/* 200B Project 1 */

/* Our research question is to characterize how mode
of transportation, departure time, day of week and
presence of rain are related to average speed (miles/hour)
during a commute to the UCLA campus. Optional: you may use other
variables in the model if you chose, e.g., use the zip code
variable to create some interesting predictor, and/or include
interactions if appropriate*/

data a;
infile datalines dsd firstobs=1;
length UID $30
       Date $40
       Day_of_Week $12
       Comments $90
       Mode_of_Transport $30;

input UID
      Travel_Time
      Date
      Starting_ZIP_Code
      Distance
      Mode_of_Transport
      Departure_Time
      Day_of_Week $
      Rain $
      Comments $;
datalines;
900000001,86,01/01/2019,90230,7.2,bike,431,Monday,N,
900000138,80,02/02/2019,90024,2.7,bike,618,Friday,N,
900000275,76,01/23/2019,90230,17.7,lyft,472,Thursday,N,
900000412,5,01/23/2019,90064,8.8,bus,470,Wednesday,N,
900000549,16,02/04/2019,90034,21.2,ride share,773,Monday,Y,
900000686,73,01/13/2019,90024,14.0,uber,655,Tuesday,N,
900000823,10,01/25/2019,90034,24.6,bike,803,Monday,Y,
900000960,40,02/21/2019,90403,9.4,uber,541,Tuesday,N,
900001097,87,01/20/2019,90230,4.6,bike,443,Thursday,Y,
900001234,39,01/22/2019,90034,21.1,walk,477,Monday,N,
900001371,56,02/03/2019,90025,22.9,uber,468,Thursday,Y,
900001508,87,02/05/2019,90034,3.8,ride share,742,Friday,Y,
900001645,79,02/12/2019,90025,24.9,bus,620,Thursday,N,
900001782,11,01/05/2019,90230,4.3,lyft,665,Monday,Y,
900001919,53,02/17/2019,90034,24.3,walk,708,Monday,N,
900002056,87,02/04/2019,90034,11.1,walk/ride share,361,Wednesday,N,
900002193,69,01/28/2019,90230,7.7,bike,438,Wednesday,N,
900002330,74,01/20/2019,90034,12.4,car,835,Wednesday,N,
900002467,35,01/08/2019,91343,23.7,car,734,Thursday,N,
900002604,73,01/05/2019,90230,12.1,bus,495,Friday,Y,
900002741,32,01/23/2019,90034,10.2,uber,584,Friday,Y,
900002878,20,01/08/2019,90024,8.7,bike,661,Tuesday,N,
900003015,14,01/08/2019,90024,22.7,uber,396,Friday,N,
900003152,40,02/07/2019,91343,3.7,walk/ride share,484,Thursday,Y,
900003289,29,01/04/2019,90230,11.0,lyft,570,Thursday,N,
900003426,88,01/02/2019,90064,18.3,car,487,Tuesday,N,
900003563,73,02/05/2019,90064,4.9,walk/ride share,487,Monday,Y,
900003700,75,01/02/2019,90230,25.0,walk,407,Tuesday,N,
;
run;

PROC FORMAT;
value d_time low-420 = "Before 7AM"
		   421-480 = "7AM - 8AM"
		   481-540 = "8AM - 9AM"
           541-600 = "9AM - 10PM"
           601-660 = "10AM - 11AM"
           661-720 = "11AM - 12PM"
           721-780 = "12PM - 1PM"
           781-high = "After 1PM";
value rain 0 = "No Rain"
           1 = "Rain";
run;

DATA myset;
SET a;
IF UID = . THEN delete;
RENAME Mode_of_Transport = Trans;
RUN;

DATA myset;
SET myset;
Travel_Time_Hour = Travel_Time / 60;
Ave_Speed = Distance / Travel_Time_Hour;
log2speed = log2(Ave_Speed);
if Trans = 'walk' then trans_dum = 0;
else if Trans = 'car' or (Trans = 'Car/walk') then trans_dum = 1;
else if Trans = 'bus' or (Trans ='Bus') then trans_dum = 2;
else if Trans = 'ride share' or (Trans = 'walk/ride share') then trans_dum = 3;
else if Trans = 'bike' then trans_dum = 4;
else if Trans = 'uber' or (Trans = 'Lyft') or (Trans = 'lyft') then trans_dum = 5;
else trans_dum = 6; /* other */

if Departure_Time <= 420 then departure_time_interval = 0; /* before 7 */
if Departure_Time > 420 and Departure_Time <= 480 then departure_time_interval = 1; /* 7-8 */
if Departure_Time >480 and Departure_Time <= 540 then departure_time_interval = 2; /* 8-9 */
if Departure_Time >540 and Departure_Time <= 600 then departure_time_interval = 3; /* 9-10 */
if Departure_Time >600 and Departure_Time <= 660 then departure_time_interval = 4; /* 10-11 */
if Departure_Time >660 and Departure_Time <= 720 then departure_time_interval = 5; /* 11-12 */
if Departure_Time >720 and Departure_Time <= 780 then departure_time_interval = 6; /* 12-1 */
if Departure_Time >780 then departure_time_interval = 7; /* after */

if Rain = 'N' then rain_or_not = 0;
if Rain = 'Y' then rain_or_not = 1;

if Day_of_Week = 'Monday' then what_day = 1;
if Day_of_Week = 'Tuesday' then what_day = 2;
if Day_of_Week = 'Wednesday' then what_day = 3;
if Day_of_Week = 'Thursday' then what_day = 4;
if Day_of_Week = 'Friday' then what_day = 5;
RUN;

/* set dummy variables */
data d2;
set myset;
/* before 7 am as reference group */
if Departure_Time > 420 and Departure_Time <= 480 then d2 = 1; else d2 = 0; /* 7-8 */
if Departure_Time >480 and Departure_Time <= 540 then d3 = 1; else d3 = 0; /* 8-9 */
if Departure_Time >540 and Departure_Time <= 600 then d4 = 1; else d4 = 0; /* 9-10 */
if Departure_Time >600 and Departure_Time <= 660 then d5 = 1; else d5 = 0; /* 10-11 */
if Departure_Time >720 and Departure_Time <= 780 then d7 = 1; else d7 = 0; /* 12-1 */
if Departure_Time > 780 then d8=1; else d8=0;

/* Trans = 'walk' reference group */
if Trans = 'car' or (Trans = 'Car/walk') then t1 = 1; else t1 = 0;
if Trans = 'bus' or (Trans ='Bus') then t2 = 1; else t2 = 0;
if Trans = 'ride share' or (Trans = 'walk/ride share')then t3 = 1; else t3 = 0;
if Trans = 'bike' then t4 = 1; else t4 = 0;
if Trans = 'uber' or (Trans = 'Lyft') or (Trans = 'lyft') then t5 = 1; else t5 = 0;
if trans_dum = 6 then t6 = 1; else t6 = 0;

/* rain as reference group */
if Rain_or_not = 0 then r = 1;
if Rain_or_not = 1 then r = 0;

/* Monday as a reference group */
if what_day = 2 then w1=1; else w1 = 0;
if what_day = 3 then w2=1; else w2 = 0;
if what_day = 4 then w3=1; else w3 = 0;
if what_day = 5 then w4=1; else w4 = 0;
run;

data d2; set d2;
format rain_or_not rain.;

run;

/* examine the univariate distribution of variables */
proc univariate data = d2;
var what_day Ave_Speed rain_or_not;
run;

proc sgplot data=d2;
    histogram Ave_Speed / fillattrs=(color=CX4DBF81) binwidth=1;
    xaxis label="Average Speed (miles/hour)";
    title "Distribution of Average Speed";
run;

proc sgplot data=d2;
	histogram trans_dum / fillattrs=(color=CX4DBF81);
	xaxis label="Mode of Transportation" values=(-1 to 7 by 1);
	title "Distribution of Different Methods of Transportation";
run;
proc sgplot data=d2;
	histogram departure_time_interval / binwidth=1 binstart=0 fillattrs=(color=CX4DBF81);
	xaxis label="Departure Time";
	title "Distribution of Different Departure Time";
run;
proc sgplot data=d2;
	histogram what_day / fillattrs=(color=CX4DBF81) binwidth=1 binstart=1;
	xaxis values = (1 to 5 by 1);
	xaxis label = "Day of the Week";
	title "Distributioin of Days of the week";
run;
proc sgplot data=d2;
    histogram rain_or_not / fillattrs=(color=CX4DBF81) binwidth=1 binstart=0;
    xaxis label = "Rain or not" values=(0 to 1 by 1);
    title "Distribution of Rain";
run;

