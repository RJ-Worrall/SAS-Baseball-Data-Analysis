/*
   Jenner compatibility bundle for ProjectFinalDraft2-1.sas

   This runs RJ Worrall's %player_ba macro essentially as written. The only
   change is the data source: instead of reading the Retrosheet event files
   out of a zip at a hard-coded Windows path (filename ev zip "...\&year.eve.zip"),
   it reads a sample of the repo's own 2009 New York Yankees event lines that
   are embedded inline below, so the program runs anywhere with no setup.

   Everything else is the author's code unchanged: the game/player/play parsing,
   the PRXMATCH hit and at-bat classification, the PROC SQL batting-average
   summaries by month and by opponent, and the two PROC SGPLOT bar charts.

   The macro call at the bottom is the author's own headline example:
       %player_ba(year=2009, player_name=Derek Jeter);
*/
%macro player_ba(year=, player_name=);

    /* Sampled Retrosheet event lines for the 2009 Yankees (real repo data) */
    data events_raw;
        infile datalines truncover;
        input raw_line $char500.;
    datalines;
id,NYA200904160
info,date,2009/04/16
info,visteam,CLE
info,hometeam,NYA
start,jeted001,"Derek Jeter",1,1,6
play,1,1,jeted001,10,BX,8/F
play,3,1,jeted001,22,CBBFFX,S5/G-
play,4,1,jeted001,31,B.BBCB,W
play,6,1,jeted001,32,CBFBBX,43/G
id,NYA200904210
info,date,2009/04/21
info,visteam,OAK
info,hometeam,NYA
start,jeted001,"Derek Jeter",1,1,6
play,1,1,jeted001,11,FBX,9/F
play,2,1,jeted001,11,BC1>S,SB2
play,2,1,jeted001,22,BC1>S.*BX,S4/L+.2-3
play,3,1,jeted001,32,BCCB*BB,W
play,6,1,jeted001,01,SX,13/G-
play,8,1,jeted001,11,BSX,S4/G+
id,NYA200904300
info,date,2009/04/30
info,visteam,ANA
info,hometeam,NYA
start,jeted001,"Derek Jeter",1,1,6
play,1,1,jeted001,22,CFBBX,43/G
play,3,1,jeted001,22,BCCFBX,63/G
play,7,1,jeted001,01,CX,S8/L
play,8,1,jeted001,00,,NP
play,8,1,jeted001,30,.BBBB,W
id,NYA200905040
info,date,2009/05/04
info,visteam,BOS
info,hometeam,NYA
start,jeted001,"Derek Jeter",1,1,6
play,1,1,jeted001,22,BFFBS,K
play,3,1,jeted001,10,BX,S7/L
play,5,1,jeted001,22,B1CCBC,K
play,7,1,jeted001,10,BX,63/G-
play,9,1,jeted001,00,H,HP.1-2
id,NYA200905060
info,date,2009/05/06
info,visteam,TBA
info,hometeam,NYA
start,jeted001,"Derek Jeter",1,1,6
play,1,1,jeted001,32,CBBBFX,13/G
play,4,1,jeted001,12,BSFX,63/G
play,6,1,jeted001,12,CBFX,53/G
play,8,1,jeted001,00,,NP
play,8,1,jeted001,12,.FBCC,K
play,10,1,jeted001,00,,NP
play,10,1,jeted001,00,,NP
play,10,1,jeted001,22,..CFBBX,3/G
id,NYA200905150
info,date,2009/05/15
info,visteam,MIN
info,hometeam,NYA
start,jeted001,"Derek Jeter",1,1,6
play,1,1,jeted001,10,BX,7/L
play,3,1,jeted001,31,CBBBB,W
play,5,1,jeted001,20,BBX,HR/9/F
play,7,1,jeted001,32,CBBBFX,63/G
play,8,1,jeted001,01,CX,8/F
id,NYA200906020
info,date,2009/06/02
info,visteam,TEX
info,hometeam,NYA
start,jeted001,"Derek Jeter",1,1,6
play,1,1,jeted001,31,BFBBX,S8/L
play,2,1,jeted001,00,11X,S6/G.1-2
play,4,1,jeted001,32,BBBCCB,W
play,5,1,jeted001,11,FBX,S9/L
play,6,1,jeted001,02,FCFX,36(1)/FO/G.2-3
id,NYA200906120
info,date,2009/06/12
info,visteam,NYN
info,hometeam,NYA
start,jeted001,"Derek Jeter",1,1,6
play,1,1,jeted001,21,BBCX,9/F
play,3,1,jeted001,11,F11B>X,43/G.1-2
play,5,1,jeted001,21,FBBX,HR/9/F
play,7,1,jeted001,00,,NP
play,7,1,jeted001,00,,NP
play,7,1,jeted001,10,..BX,53/G
play,9,1,jeted001,22,FBCBX,S8/G
id,NYA200906160
info,date,2009/06/16
info,visteam,WAS
info,hometeam,NYA
start,jeted001,"Derek Jeter",1,1,6
play,1,1,jeted001,00,X,9/F
play,2,1,jeted001,12,BCFX,43/G
play,4,1,jeted001,30,BBBB,W
play,6,1,jeted001,10,BX,53/G-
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

%player_ba(year=2009, player_name=Derek Jeter);
