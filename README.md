# sta_220-dashboard_digimons
Repository for my Dashboard Data

##What is this?
This is a dashboard on all the types of Digimon. It allows people especially people who have played 
“Digimon Story: Cyber Sleuth” which released for Playstation Vita in 2015 and Playstation 4 in 2016
to examine each digimon's abilities and craft the ultimate digimon team. This data was collected by Rachel Tatman
who Rachel Tataman who is an enthusiast in the field. She updated this data last 9 years ago when the last update of Digimon Story: Sleuth dropped.

##Where did this data come from?
Source: Kaggle, Rachael Tatman, 2017 File: DigiDB_digimonlist.csv
Kaggle, LianeBriseBois, 2019

I also used a website called Digipath finder when it came to referencing this sheet
http://37.97.147.73/pathfinder%204.0/index.html?gameMode=0&start=400&end=-1&skills=&bans=

## How do I run it?
Open sta220-dashboard.Rproj, then run scripts/01_import.R and set working directory to data in sta220 dashboard.
Or you could run it as it is from script 01 to 02.
## What does each script do?
01_import.R Converts the source data table into a usable dataset called
digimon_list.csv – which can be found in data.
02_figures.R displays code that plots various scatterplots based on the variables in the datasets.

## What is in each folder?
data/: raw files, never edited by hand, as well as edited files.
scripts/: run in order by number.
output/: made by the scripts.
app/: where all the code for running the shiny app is.

## Who made it, and when was it last updated?
Sahoj Mokkala, Created: 11/1/2026
Updated: 12/11/2026

## Small Discrepancies
It is important to note that I had switched to using a newer dataset after the old one was not as reliable and ended up missing a few digimon and entire level columns.
The new dataset that I used(LianeBrisebois) was perfectly compatible and had the most important level milestones in the game. The data columns were not properly cleaned so I did the cleaning itself
in the first script where I simultaneously imported the data as well.
