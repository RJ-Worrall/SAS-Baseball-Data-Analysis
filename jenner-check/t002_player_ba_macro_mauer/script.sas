/*
   Jenner compatibility bundle for ProjectFinalDraft2-1.sas (second example)

   Same %player_ba macro, run for a different player and year to show the
   macro's &year / &player_name parameters working against a second team's
   real data. The only change from the repo's program is the data source:
   instead of reading the Retrosheet zip at a hard-coded Windows path, the
   2015 Minnesota Twins event lines for Joe Mauer (sampled from the repo's
   own 2015eve.zip) are embedded inline below.

   Macro call is the author's documented example:
       %player_ba(year=2015, player_name=Joe Mauer);
*/
%macro player_ba(year=, player_name=);

    /* Sampled Retrosheet event lines for the 2015 Twins (real repo data) */
    data events_raw;
        infile datalines truncover;
        input raw_line $char500.;
    datalines;
id,MIN201504130
info,date,2015/04/13
info,visteam,KCA
info,hometeam,MIN
start,mauej001,"Joe Mauer",1,3,3
play,1,1,mauej001,00,X,7/F
play,3,1,mauej001,12,BCSX,7/L
play,6,1,mauej001,11,BCX,S9/L.2-3
play,8,1,mauej001,12,CBFFFX,16(1)3/GDP
id,MIN201504170
info,date,2015/04/17
info,visteam,CLE
info,hometeam,MIN
start,mauej001,"Joe Mauer",1,3,3
play,1,1,mauej001,02,CSFS,K
play,4,1,mauej001,12,FCBS,K
play,6,1,mauej001,30,IIII,IW
play,8,1,mauej001,00,,NP
play,8,1,mauej001,20,B*BX,43/G
play,10,1,mauej001,00,,NP
play,10,1,mauej001,01,.C>B,SB2.1-3(E2/TH)
play,10,1,mauej001,31,.C>B.III,IW
id,MIN201504270
info,date,2015/04/27
info,visteam,DET
info,hometeam,MIN
start,mauej001,"Joe Mauer",1,3,3
play,1,1,mauej001,11,BSX,8/F
play,3,1,mauej001,21,BCBX,63/G
play,5,1,mauej001,00,X,43/G
play,8,1,mauej001,00,,NP
play,8,1,mauej001,32,.BBCBFX,D7/L
id,MIN201505010
info,date,2015/05/01
info,visteam,CHA
info,hometeam,MIN
start,mauej001,"Joe Mauer",1,3,3
play,1,1,mauej001,21,B1BC1X,6(1)3/GDP
play,4,1,mauej001,30,1BBBB,W.1-2
play,6,1,mauej001,01,CX,7/F
play,8,1,mauej001,00,,NP
play,8,1,mauej001,11,.CBX,6(1)3/GDP.2-3
id,MIN201505040
info,date,2015/05/04
info,visteam,OAK
info,hometeam,MIN
start,mauej001,"Joe Mauer",1,3,3
play,1,1,mauej001,32,BC*BFBFS,K
play,2,1,mauej001,10,BX,7/F
play,5,1,mauej001,22,LBBFS,K
play,6,1,mauej001,22,SBFBX,7/F
id,MIN201505150
info,date,2015/05/15
info,visteam,TBA
info,hometeam,MIN
start,mauej001,"Joe Mauer",1,3,3
play,3,1,mauej001,12,BCFX,7/F
play,6,1,mauej001,12,CBFX,S3/G-
play,7,1,mauej001,00,X,43/G
id,MIN201506050
info,date,2015/06/05
info,visteam,MIL
info,hometeam,MIN
start,mauej001,"Joe Mauer",1,3,3
play,1,1,mauej001,32,CBTFBBFC,K
play,4,1,mauej001,22,BCBFX,S9/L
play,7,1,mauej001,30,IIII,IW
id,MIN201506170
info,date,2015/06/17
info,visteam,SLN
info,hometeam,MIN
start,mauej001,"Joe Mauer",1,2,3
play,1,1,mauej001,11,BFX,D7/L
play,3,1,mauej001,10,BX,54(1)/FO/G
play,5,1,mauej001,22,BBCCFS,K
play,7,1,mauej001,00,,NP
play,7,1,mauej001,22,.BBFST,K
id,MIN201506190
info,date,2015/06/19
info,visteam,CHN
info,hometeam,MIN
start,mauej001,"Joe Mauer",1,3,3
play,3,1,mauej001,00,X,43/G
play,5,1,mauej001,00,>B,SB3
play,5,1,mauej001,31,>B.BBCB,W
play,7,1,mauej001,32,CBBFBB,W
id,MIN201507060
info,date,2015/07/06
info,visteam,BAL
info,hometeam,MIN
start,mauej001,"Joe Mauer",1,3,3
play,1,1,mauej001,11,CBX,43/G
play,3,1,mauej001,00,X,S1/BG.1-2
play,6,1,mauej001,12,CCBS,K
play,8,1,mauej001,21,CBBX,7/L
;
run;

    /* Extract game info */
    data game_info;
        set events_raw;
        length game_id $20 date $10 visteam $10 hometeam $10;
        retain game_id date visteam hometeam;

        if substr(raw_line,1,2)='id' then game_id = scan(raw_line,2,',');
        else if index(raw_line,'info,visteam') then visteam = scan(raw_line,3,',');
		else if index(raw_line,'info,hometeam') then hometeam= scan(raw_line,3,',');
        else if index(raw_line,'info,date') then date = scan(raw_line,3,',');

        if substr(raw_line,1,4)='play' then output;
    run;

    /* Extract player info */
    data player_info;
        set events_raw;
        length batter_id $10 batter_name $50;

        if index(raw_line,'start,') then do;
            batter_id  = scan(raw_line,2,',');
            batter_name = dequote(scan(raw_line,3,','));
            output;
        end;
    run;

    proc sort data=player_info nodupkey;
        by batter_id;
    run;

    /* Extract play by play events */
    data plays;
        set game_info;
        length inning $2 batter_id $10 event $50 homeaway $2 opponent $10;

        inning     = scan(raw_line,2,',');
		homeaway   = scan(raw_line,3,','); * 1 is home 0 is vis;
        batter_id  = scan(raw_line,4,',');
        event      = scan(raw_line,7,',');
		if homeaway = 1 then opponent = visteam;
    	else if homeaway = 0 then opponent = hometeam;
        output;
    run;

    /* Merge plays with player names */
    proc sql;
        create table full_plays as
        select *
        from plays as p
        left join player_info as pi
        on p.batter_id = pi.batter_id;
    quit;

    /* Identify hits and at bats */
    data batting;
        set full_plays;
        length hit ab 3;


        if prxmatch('/^(S|D|T|H|HR)/', event) then hit = 1;
        else hit = 0;


        if not prxmatch('/^(SF|I|IW|W)/', event) then ab = 1;
        else ab = 0;


        year  = input(substr(date,1,4),4.);
        month = input(substr(date,6,2),2.);
    run;

    /* Filter to the selected player + year */
    data player;
        set batting;
        where batter_name = "&player_name" and year = &year and ab = 1;
    run;

    /* Summaries */
    proc sql;
        create table ba_by_month as
        select
            month,
            sum(hit) as hits,
            sum(ab) as abs,
            calculated hits / calculated abs as batting_avg
        from player
        group by month;

        create table ba_by_opp as
        select
            opponent,
            sum(hit) as hits,
            sum(ab) as abs,
            calculated hits / calculated abs as batting_avg
        from player
        group by opponent;
    quit;

    /* plots */

    title "Batting Average by Month (&year) - &player_name";
    proc sgplot data=ba_by_month;
        vbar month / response=batting_avg datalabel;
        yaxis label="Batting Average";
		xaxis label="Month";
    run;

    title "Batting Average by Opponent (&year) - &player_name";
    proc sgplot data=ba_by_opp;
        vbar opponent / response=batting_avg datalabel;
        yaxis label="Batting Average";
		xaxis label="Opponent";
    run;

    title;

%mend player_ba;

%player_ba(year=2015, player_name=Joe Mauer);
