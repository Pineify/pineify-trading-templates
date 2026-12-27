# Custom Watchlist Column: Trend + RVOL + FVG State [Pineify]
# Paste in: Watchlist -> Customize -> Custom Quotes -> thinkScript Editor

input fastLen = 9;
input slowLen = 21;
input rvolLen = 20;

def fastEma = ExpAverage(close, fastLen);
def slowEma = ExpAverage(close, slowLen);
def avgVol = Average(volume, rvolLen);
def rvol = if avgVol > 0 then volume / avgVol else 0;

def bullFvg = low > high[2];
def bearFvg = high < low[2];
def recentBull = Sum(bullFvg, 3) > 0;
def recentBear = Sum(bearFvg, 3) > 0;

def stateCode =
    if recentBull and fastEma > slowEma then 2
    else if fastEma > slowEma then 1
    else if recentBear and fastEma < slowEma then -2
    else if fastEma < slowEma then -1
    else 0;

plot State = stateCode;

AddLabel(
    yes,
    (if stateCode == 2 then "BULL FVG"
     else if stateCode == 1 then "UP"
     else if stateCode == -2 then "BEAR FVG"
     else if stateCode == -1 then "DOWN"
     else "FLAT") + " " + Round(rvol, 1) + "x",
    Color.BLACK
);

AssignBackgroundColor(
    if stateCode == 2 then Color.GREEN
    else if stateCode == 1 then Color.LIGHT_GREEN
    else if stateCode == -2 then Color.RED
    else if stateCode == -1 then Color.PINK
    else Color.LIGHT_GRAY
);
