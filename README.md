# SAS-Baseball-Data-Analysis

Data Source/Explanation: http://www.retrosheet.org/datause.txt

A full explanation of the file structure is given at: https://www.retrosheet.org/eventfile.htm

Program Purpose:  
Given a name and a year, provide detailed statistics and visualizations regarding that player's batting average by opponent and by month using a SAS macro.

Descritpion:  
This code requires no prior setup, as all functionality is contained in the macro. In order to use the program, the user must specify a year and a player's name, provided the player and year both have data  from the given files. If no data exists for either, nothing will be returned. An example macro callfor this data is included here: %player_ba(year=2009, player_name=Derek Jeter); When the information is correctly specified, the macro will return bar graphs and detailed tables containing the statistics for the selected player.

File Description:  
Each zipfile contains yearly data for each MLB team, contained in EVA/EVN and ROS Files. The SAS program itself extracts the data from the EVA/EVN files.

Primary Features:  
Tables   
Bar Charts

Tools Used:  
SAS

Future Improvements:  
Currently, this program only creates one macro for analysis, but there is a lot of potential analysis in this data. I would defenitely see the creation of additional macros to conduct other kinds of analysis helpful, with potential examples creating different visualizations, or perhaps talking about data at the team level rather than the individual player level. Comparing statistics between years could also be very helpful, with examples being analyzing roster changes, trends, and other variables, and how they affected a team's performance over time.

