library(tidyverse)
library(dplyr)
library(ggplot2)


digimon <- read_delim("data/Digimon.csv", delim = ";", show_col_types = FALSE)

# Create a table between Digimon Stage and LV 50 attack
relationship_between_Digimon_stage_and_lv_50_attack <- digimon |> 
  select(Stage, `ATK lvl 50`)
ggplot(relationship_between_Digimon_stage_and_lv_50_attack, aes(x = Stage, y = `ATK lvl 50`)) +
  geom_point(color = "darkblue")+
  labs(
    title = "Relationship between Stage and Attack",
    x = "Stage",
    
    y = "Attack",
    caption = "Source: Digimon Database by Rachel Tatman"
  ) +
  theme_minimal()
  

relationship_between_Digimon_stage_and_lv_1_attack <- digimon |> 
  select(Stage, `ATK lvl 1`)
ggplot(relationship_between_Digimon_stage_and_lv_1_attack, aes(x = Stage, y = `ATK lvl 1`)) +
  geom_point(color = "pink")+
  labs(
    title = "Relationship between Stage and Attack",
    x = "Stage",
    
    y = "Attack",
    caption = "Source: Digimon Database by Rachel Tatman"
  ) +  theme_minimal()

relationship_between_Digimon_stage_and_lv_99_attack <- digimon |> 
  select(Stage, `ATK lvl 99`)
ggplot(relationship_between_Digimon_stage_and_lv_99_attack, aes(x = Stage, y = `ATK lvl 99`)) +
  geom_point(color = "lightblue")+
  labs(
    title = "Relationship between Stage and Attack",
    x = "Stage",
    
    y = "Attack",
    caption = "Source: Digimon Database by Rachel Tatman"
  ) +
  theme_minimal()

