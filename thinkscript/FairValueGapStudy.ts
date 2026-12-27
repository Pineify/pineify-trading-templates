# Fair Value Gap (FVG) Upper Study [Pineify]
# Paste in: Charts -> Studies -> Edit Studies -> Studies tab -> Create

declare upper;

input atrLength = 14;
input minGapAtrMult = 0.25;
input showCloud = yes;
input showMidline = yes;
input showLabel = yes;
input enableAlerts = no;

def atrVal = Average(TrueRange(high, close, low), atrLength);
def minGap = atrVal * minGapAtrMult;

# Classic 3-bar Fair Value Gap definitions (no future-bar lookahead)
def bullGapSize = low - high[2];
def bearGapSize = low[2] - high;
def newBullFvg = low > high[2] and bullGapSize >= minGap;
def newBearFvg = high < low[2] and bearGapSize >= minGap;

# Persist most recent unmitigated Bullish FVG zone
rec bullTop = if newBullFvg then low else if !IsNaN(bullTop[1]) and low > bullBot[1] then bullTop[1] else Double.NaN;
rec bullBot = if newBullFvg then high[2] else if !IsNaN(bullBot[1]) and low > bullBot[1] then bullBot[1] else Double.NaN;

# Persist most recent unmitigated Bearish FVG zone
rec bearTop = if newBearFvg then low[2] else if !IsNaN(bearTop[1]) and high < bearTop[1] then bearTop[1] else Double.NaN;
rec bearBot = if newBearFvg then high else if !IsNaN(bearBot[1]) and high < bearTop[1] then bearBot[1] else Double.NaN;

plot BullFvgTop = bullTop;
plot BullFvgBottom = bullBot;
plot BullFvgMid = if showMidline and !IsNaN(bullTop) then (bullTop + bullBot) / 2 else Double.NaN;

plot BearFvgTop = bearTop;
plot BearFvgBottom = bearBot;
plot BearFvgMid = if showMidline and !IsNaN(bearTop) then (bearTop + bearBot) / 2 else Double.NaN;

BullFvgTop.SetPaintingStrategy(PaintingStrategy.HORIZONTAL);
BullFvgBottom.SetPaintingStrategy(PaintingStrategy.HORIZONTAL);
BullFvgMid.SetStyle(Curve.SHORT_DASH);
BullFvgTop.SetDefaultColor(Color.GREEN);
BullFvgBottom.SetDefaultColor(Color.GREEN);
BullFvgMid.SetDefaultColor(Color.LIGHT_GREEN);

BearFvgTop.SetPaintingStrategy(PaintingStrategy.HORIZONTAL);
BearFvgBottom.SetPaintingStrategy(PaintingStrategy.HORIZONTAL);
BearFvgMid.SetStyle(Curve.SHORT_DASH);
BearFvgTop.SetDefaultColor(Color.RED);
BearFvgBottom.SetDefaultColor(Color.RED);
BearFvgMid.SetDefaultColor(Color.PINK);

AddCloud(if showCloud then BullFvgTop else Double.NaN, if showCloud then BullFvgBottom else Double.NaN, Color.DARK_GREEN, Color.DARK_GREEN);
AddCloud(if showCloud then BearFvgTop else Double.NaN, if showCloud then BearFvgBottom else Double.NaN, Color.DARK_RED, Color.DARK_RED);

def bullActive = !IsNaN(bullTop);
def bearActive = !IsNaN(bearTop);

AddLabel(showLabel, if bullActive then "Bull FVG: " + Round(bullBot, 2) + " - " + Round(bullTop, 2) else "Bull FVG: Mitigated", if bullActive then Color.GREEN else Color.GRAY);
AddLabel(showLabel, if bearActive then "Bear FVG: " + Round(bearBot, 2) + " - " + Round(bearTop, 2) else "Bear FVG: Mitigated", if bearActive then Color.RED else Color.GRAY);

Alert(enableAlerts and newBullFvg, "Bullish FVG formed", Alert.BAR, Sound.Ding);
Alert(enableAlerts and newBearFvg, "Bearish FVG formed", Alert.BAR, Sound.Bell);
