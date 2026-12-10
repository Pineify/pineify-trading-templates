// Copyright 2026, Pineify (MIT) — https://pineify.app/ninjatrader-ai-coding-agent

#region Using declarations
using System;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using NinjaTrader.Cbi;
using NinjaTrader.Data;
using NinjaTrader.NinjaScript;
using NinjaTrader.NinjaScript.Indicators;
using NinjaTrader.NinjaScript.Strategies;
#endregion

namespace NinjaTrader.NinjaScript.Strategies
{
    public class DualTimeframeEmaStrategy : Strategy
    {
        private EMA fastEma;
        private EMA slowEma;
        private EMA htfTrendEma;
        private ATR atr;

        [NinjaScriptProperty]
        [Range(2, 200)]
        [Display(Name = "Fast EMA Period", Order = 1, GroupName = "Parameters")]
        public int FastEmaPeriod { get; set; }

        [NinjaScriptProperty]
        [Range(5, 300)]
        [Display(Name = "Slow EMA Period", Order = 2, GroupName = "Parameters")]
        public int SlowEmaPeriod { get; set; }

        [NinjaScriptProperty]
        [Range(5, 300)]
        [Display(Name = "HTF Trend EMA Period", Order = 3, GroupName = "Parameters")]
        public int HtfEmaPeriod { get; set; }

        [NinjaScriptProperty]
        [Range(2, 100)]
        [Display(Name = "ATR Period", Order = 4, GroupName = "Risk")]
        public int AtrPeriod { get; set; }

        [NinjaScriptProperty]
        [Range(1, 20)]
        [Display(Name = "Contracts", Order = 5, GroupName = "Risk")]
        public int OrderQuantity { get; set; }

        protected override void OnStateChange()
        {
            if (State == State.SetDefaults)
            {
                Description = "Multi-series NinjaScript 8 strategy combining primary-series EMA crossover with 15-minute trend confirmation and ATR brackets.";
                Name = "DualTimeframeEmaStrategy";
                Calculate = Calculate.OnBarClose;
                EntriesPerDirection = 1;
                EntryHandling = EntryHandling.AllEntries;
                IsExitOnSessionCloseStrategy = true;
                ExitOnSessionCloseSeconds = 30;
                FastEmaPeriod = 21;
                SlowEmaPeriod = 55;
                HtfEmaPeriod = 50;
                AtrPeriod = 14;
                OrderQuantity = 1;
            }
            else if (State == State.Configure)
            {
                AddDataSeries(BarsPeriodType.Minute, 15);
            }
            else if (State == State.DataLoaded)
            {
                fastEma = EMA(Closes[0], FastEmaPeriod);
                slowEma = EMA(Closes[0], SlowEmaPeriod);
                htfTrendEma = EMA(Closes[1], HtfEmaPeriod);
                atr = ATR(BarsArray[0], AtrPeriod);
            }
        }

        protected override void OnBarUpdate()
        {
            if (CurrentBars[0] < SlowEmaPeriod || CurrentBars[1] < HtfEmaPeriod)
                return;

            // Route order logic strictly on the primary series (BarsInProgress == 0)
            if (BarsInProgress != 0)
                return;

            bool htfBullish = Closes[1][0] > htfTrendEma[0];
            bool htfBearish = Closes[1][0] < htfTrendEma[0];

            double atrTicks = Math.Max(4.0, Math.Round((atr[0] * 2.0) / TickSize));
            double tpTicks = Math.Round(atrTicks * 1.5);

            if (CrossAbove(fastEma, slowEma, 1) && htfBullish && Position.MarketPosition != MarketPosition.Long)
            {
                SetStopLoss("LongEntry", CalculationMode.Ticks, atrTicks, false);
                SetProfitTarget("LongEntry", CalculationMode.Ticks, tpTicks);
                EnterLong(OrderQuantity, "LongEntry");
            }
            else if (CrossBelow(fastEma, slowEma, 1) && htfBearish && Position.MarketPosition != MarketPosition.Short)
            {
                SetStopLoss("ShortEntry", CalculationMode.Ticks, atrTicks, false);
                SetProfitTarget("ShortEntry", CalculationMode.Ticks, tpTicks);
                EnterShort(OrderQuantity, "ShortEntry");
            }
        }
    }
}
