#formative - tidyverse practice

library(tidyverse)
library(haven)
library(readr)
library(janitor)


DATADIR <- "/home/om25003/formative/data"


###### SECTION 1 - load demographics data

    demo_file <- file.path(DATADIR,"original","DEMO_D.XPT")
    demo_data <- read_xpt(demo_file,col_select=c("SEQN","RIAGENDR","RIDAGEYR","RIDAGEMN","RIDRETH1"),skip=0,.name_repair=unique)     # read in only ID, age, gender, and ethnicity columns     # read in only ID, age, gender, and ethnicity columns
    #glimpse(demo_data)

    # note: ethnicity coded as numeric:
    # 1 - “Mexican American”, 2 - “Hispanic”, 3 - "non-Hispanic white", 4 - "non-Hispanic black", 5 - "other non-Hispanic race"


###### SECTION 2 - merge demographics data

    BMX_file <- file.path(DATADIR,"original","BMX_D.csv")
    BMX_data <- read_csv(BMX_file,na = c("N/A","NA", ""))

    # convert names to lowercase
    BMX_data <- janitor::clean_names(BMX_data) |> select(!x1)
    demo_data <- janitor::clean_names(demo_data)


    # Merge the Body Measurement Data with the demographics data, keeping the rows from the Body Measurement Data. reorder demo variables to after seqn IDs.
    merged_data <- left_join(BMX_data,demo_data) |> relocate(riagendr:ridreth1, .after = seqn)


###### SECTION 3 - merge sample information

    accel_file <- file.path(DATADIR,"derived","datamatch.txt")
    matched_accel <- tibble(read.table(accel_file,header = FALSE,sep=",",col.names=c("seqn","in_sample")))

    # merge into the other data
    merged_data <- left_join(merged_data,matched_accel) |> relocate(in_sample, .after = seqn)


###### SECTION 4 - create an obesity variable

    merged_data <- merged_data |> mutate(
        obesity = if_else(bmxbmi >= 30, 1, 0)
    ) |> relocate(c("obesity","bmxbmi"), .after = in_sample)
    #check: merged_data |> select(bmxbmi,obesity) |> View()


###### SECTION 5 - summarise the data

    # What percentage of the people in the BMX data who are considered to have obesity also have accel data? How does this compare to the people who are not considered to have obesity?
    merged_data |> summarize( 
        in_sample = mean(in_sample, na.rm = TRUE), 
        .by = obesity
    )
    # 79.8% (not) vs 93.8% (obese)

    # What percentage of males have activity monitor data? How does this compare to females?
    merged_data |> summarize( 
        in_sample = mean(in_sample, na.rm = TRUE), 
        .by = riagendr
    )
    # 73.8% (1) vs 76.0% (2)

    # What is the maximum reported height in cm of a child under 16 in this sample?
    merged_data |> group_by(ridagemn < (16*12)) |> 
                    summarise(max(bmxht, na.rm=TRUE))
    # 191cm


##### SECTION 6 - export

    merged_data |> write_csv("~/formative/data/derived/body_measurements.csv")