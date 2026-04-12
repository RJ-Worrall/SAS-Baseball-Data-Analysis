/*

Author: RJ Worrall

Program Purpose: Given a name and a year, provide detailed statistics regarding
that player's batting average by opponent and by month using a SAS macro.

Descritpion: This code requires no prior setup, as all functionality is
contained in the macro. In order to use the program, the user must specify 
a year and a player's name, provided the player and year both have data 
from the given files. If no data exists for either, nothing will be returned.
An example macro callfor this data is included here:
%player_ba(year=2009, player_name=Derek Jeter);

Macro Calls:
*%player_ba(year=2009, player_name=Derek Jeter);
*%player_ba(year=2024, player_name=Aaron Judge);
*%player_ba(year=2015, player_name=Joe Mauer);


*/
%macro player_ba(year=, player_name=);

    %let zipfile = C:\Users\rj2wo\OneDrive\Desktop\STA 402\&year.eve.zip;

    /* Read all files inside the zipfile */
    filename ev zip "&zipfile";

    data events_raw;
        infile ev("*.EV*") lrecl=500 truncover;
        input raw_line $char500.;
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





