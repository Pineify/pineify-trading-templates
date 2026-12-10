// Copyright 2026, Pineify (MIT) — https://pineify.app/ctrader-ai-coding-agent

using System;
using cAlgo.API;
using cAlgo.API.Indicators;

namespace cAlgo.Robots
{
    [Robot(AccessRights = AccessRights.None)]
    public class EmaAtrTrendBot : Robot
    {
        private const string BotLabel = "PineifyEmaAtrTrend";

        [Parameter("Fast EMA Period", DefaultValue = 21, MinValue = 2)]
        public int FastEmaPeriod { get; set; }

        [Parameter("Slow EMA Period", DefaultValue = 55, MinValue = 5)]
        public int SlowEmaPeriod { get; set; }

        [Parameter("ATR Period", DefaultValue = 14, MinValue = 2)]
        public int AtrPeriod { get; set; }

        [Parameter("Stop-Loss (x ATR)", DefaultValue = 2.0, MinValue = 0.5)]
        public double SlAtrMult { get; set; }

        [Parameter("Take-Profit (x ATR)", DefaultValue = 3.0, MinValue = 0.5)]
        public double TpAtrMult { get; set; }

        [Parameter("Risk Per Trade (%)", DefaultValue = 1.0, MinValue = 0.1, MaxValue = 10.0)]
        public double RiskPercent { get; set; }

        private ExponentialMovingAverage _fastEma;
        private ExponentialMovingAverage _slowEma;
        private AverageTrueRange _atr;

        protected override void OnStart()
        {
            _fastEma = Indicators.ExponentialMovingAverage(Bars.ClosePrices, FastEmaPeriod);
            _slowEma = Indicators.ExponentialMovingAverage(Bars.ClosePrices, SlowEmaPeriod);
            _atr = Indicators.AverageTrueRange(AtrPeriod, MovingAverageType.Exponential);
        }

        protected override void OnBar()
        {
            if (Bars.Count < SlowEmaPeriod + 3)
                return;

            // Confirmed closed bars (Last(1) = most recent closed bar, Last(2) = prior closed bar)
            double fastPrev = _fastEma.Result.Last(2);
            double slowPrev = _slowEma.Result.Last(2);
            double fastCurr = _fastEma.Result.Last(1);
            double slowCurr = _slowEma.Result.Last(1);
            double atrVal = _atr.Result.Last(1);

            if (double.IsNaN(atrVal) || atrVal <= 0)
                return;

            bool bullCross = fastPrev <= slowPrev && fastCurr > slowCurr;
            bool bearCross = fastPrev >= slowPrev && fastCurr < slowCurr;

            if (!bullCross && !bearCross)
                return;

            double slPips = Math.Round((atrVal * SlAtrMult) / Symbol.PipSize, 1);
            double tpPips = Math.Round((atrVal * TpAtrMult) / Symbol.PipSize, 1);

            if (slPips <= 0 || tpPips <= 0)
                return;

            double volumeUnits = CalculateVolumeUnits(slPips);
            var existing = Positions.Find(BotLabel, SymbolName);

            if (bullCross)
            {
                if (existing != null && existing.TradeType == TradeType.Sell)
                {
                    ClosePosition(existing);
                    existing = null;
                }
                if (existing == null)
                    ExecuteMarketOrder(TradeType.Buy, SymbolName, volumeUnits, BotLabel, slPips, tpPips);
            }
            else if (bearCross)
            {
                if (existing != null && existing.TradeType == TradeType.Buy)
                {
                    ClosePosition(existing);
                    existing = null;
                }
                if (existing == null)
                    ExecuteMarketOrder(TradeType.Sell, SymbolName, volumeUnits, BotLabel, slPips, tpPips);
            }
        }

        private double CalculateVolumeUnits(double stopLossPips)
        {
            double riskAmount = Account.Balance * (RiskPercent / 100.0);
            double rawUnits = riskAmount / (stopLossPips * Symbol.PipValue);
            double normalized = Symbol.NormalizeVolumeInUnits(rawUnits, RoundingMode.Down);
            return Math.Max(Symbol.VolumeInUnitsMin, Math.Min(Symbol.VolumeInUnitsMax, normalized));
        }
    }
}
