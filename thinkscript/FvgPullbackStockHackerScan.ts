# Stock Hacker Custom Scan: Bullish FVG + RVOL Filter [Pineify]
# Paste in: Scan -> Stock Hacker -> Add filter -> Study -> Custom -> thinkScript Editor
# Select desired aggregation (e.g., D, 1h, 15m) in the Stock Hacker dropdown.

input atrLength = 14;
input minGapAtrMult = 0.25;
input withinBars = 5;
input rvolLength = 20;
input minRvol = 1.2;

def atrVal = Average(TrueRange(high, close, low), atrLength);
def bullFvg = low > high[2] and (low - high[2]) >= (atrVal * minGapAtrMult);

# Track if a qualified Bullish FVG formed within the last N bars
def recentBullFvg = Sum(bullFvg, withinBars) > 0;
def avgVol = Average(volume, rvolLength);
def rvolPass = avgVol > 0 and (volume / avgVol) >= minRvol;

# Confirm price closes above prior bar midpoint (holding structure)
def structureHold = close > hl2[1] and close > open;

# Stock Hacker requires strictly ONE plot statement
plot scan = recentBullFvg and rvolPass and structureHold;
