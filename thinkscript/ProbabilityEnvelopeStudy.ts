# Probability Technical Envelope (+/-1 Sigma and +/-2 Sigma) [Pineify]
# Paste in: Charts -> Studies -> Edit Studies -> Studies tab -> Create

declare upper;

input anchorLength = 20;
input volLookback = 20;
input horizonDays = 5;
input useImpliedVol = yes;
input showTwoSigma = yes;
input showCloud = yes;
input showLabel = yes;

# Realized annualized volatility from log returns (fallback when IV is unavailable)
def logRet = if close[1] > 0 then Log(close / close[1]) else 0;
def histVol = StDev(logRet, volLookback) * Sqrt(252);
def ivSeries = imp_volatility();
def activeVol = if useImpliedVol and !IsNaN(ivSeries) and ivSeries > 0 then ivSeries else histVol;

# Expected 1-sigma move over horizonDays around rolling EMA basis
def basisVal = ExpAverage(close, anchorLength);
def oneSigmaMove = basisVal * activeVol * Sqrt(horizonDays / 252.0);
def zScore = if oneSigmaMove > 0 then (close - basisVal) / oneSigmaMove else 0;

plot Basis = basisVal;
plot Upper1Sigma = basisVal + oneSigmaMove;
plot Lower1Sigma = basisVal - oneSigmaMove;
plot Upper2Sigma = if showTwoSigma then basisVal + (2 * oneSigmaMove) else Double.NaN;
plot Lower2Sigma = if showTwoSigma then basisVal - (2 * oneSigmaMove) else Double.NaN;

Basis.SetDefaultColor(Color.WHITE);
Basis.SetStyle(Curve.SHORT_DASH);
Upper1Sigma.SetDefaultColor(Color.CYAN);
Lower1Sigma.SetDefaultColor(Color.CYAN);
Upper2Sigma.SetDefaultColor(Color.ORANGE);
Lower2Sigma.SetDefaultColor(Color.ORANGE);

AddCloud(if showCloud then Upper1Sigma else Double.NaN, if showCloud then Lower1Sigma else Double.NaN, Color.DARK_GRAY, Color.DARK_GRAY);

def absZ = AbsValue(zScore);
AddLabel(
    showLabel,
    "Prob Zone: " + Round(zScore, 2) + " sigma (" +
    (if absZ <= 1.0 then "Inside 68% Band" else if absZ <= 2.0 then "68%-95% Stretch" else "Outside 95% Tail") +
    ") | Vol: " + AsPercent(activeVol),
    if absZ > 2.0 then Color.ORANGE else if absZ > 1.0 then Color.CYAN else Color.LIGHT_GRAY
);
