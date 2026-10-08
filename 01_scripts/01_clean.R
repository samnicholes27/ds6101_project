


# LIBRARIES --------------------------------------------------------------------
library(tidyverse)
library(haven)
library(ipumsr)



# IMPORT DATA ------------------------------------------------------------------
getwd()

meps <- read.fwf(
  "00_data/raw/meps_00001.dat",
  widths = c(4, 2, 7, 3, 10, 2, 3, 8, 1, 4, 4, 1,
             12, 12, 12, 13, 1, 1, 1, 1, 1, 1),
  col.names = c(
    "YEAR", "PERNUM", "DUID", "PID", "MEPSID", "PANEL", "PSUANN", "STRATANN",
    "PSUPLD", "STRATAPLD", "PANELYR", "RELYR", "PERWEIGHT", "SAQWEIGHT",
    "DIABWEIGHT", "SDOHWT", "DELAYCOST", "YBARCARE", "YBARDENTAL", "YBARMEDS",
    "DELAYDTCST", "DELAYRXCST"))



# Value labels
delay_labels <- c(
  "NIU" = 0,
  "No" = 1,
  "Yes" = 2,
  "Unknown-refused" = 7,
  "Unknown-not ascertained" = 8,
  "Unknown-don't know" = 9
)

# Apply value labels
meps$DELAYCOST  <- labelled(meps$DELAYCOST, labels = delay_labels)
meps$YBARCARE   <- labelled(meps$YBARCARE, labels = delay_labels)
meps$YBARDENTAL <- labelled(meps$YBARDENTAL, labels = delay_labels)
meps$YBARMEDS   <- labelled(meps$YBARMEDS, labels = delay_labels)
meps$DELAYDTCST <- labelled(meps$DELAYDTCST, labels = delay_labels)
meps$DELAYRXCST <- labelled(meps$DELAYRXCST, labels = delay_labels)

table(meps$DELAYCOST)

# ------------------------------------------------------------------------------


nhis <- readr::read_csv(
  "00_data/raw/child24csv/child24.csv",
  guess_max = Inf,
  show_col_types = FALSE
)

table(nhis$RXDL12M_C)

