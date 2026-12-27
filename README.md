# Pineify Trading Templates

Open-source, compiler-verified indicator and strategy templates for **TradingView Pine Script v6**, **MetaTrader 5 (MQL5)**, **MetaTrader 4 (MQL4)**, **cTrader Automate (C#)**, and **NinjaTrader 8 (NinjaScript)**.

Every template in this repository is written for confirmed bar-close execution (no lookahead repainting) and verified with its target platform's syntax and API compiler before release.

Maintained by **[Pineify](https://pineify.app)** — visual Pine Script builder and multi-platform AI trading code agent for TradingView, MetaTrader, cTrader, and NinjaTrader.

## Compiler Verification Matrix

| Platform | File | Type | Key Focus | Compiler Check |
| :--- | :--- | :--- | :--- | :---: |
| **Pine Script v6** | [`pine-script-v6/auto-mtf-support-resistance-zones.pine`](./pine-script-v6/auto-mtf-support-resistance-zones.pine) ([TradingView](https://www.tradingview.com/script/f32tC1JZ-Auto-Multi-Timeframe-S-R-Zones-Pineify/)) | Indicator | Auto multi-timeframe S/R zones, polarity flips, PDH/PDL & PWH/PWL — uses **0 manual drawing slots** | Pass (0 errors) |
| **Pine Script v6** | [`pine-script-v6/zero-loop-4in1-confluence-suite.pine`](./pine-script-v6/zero-loop-4in1-confluence-suite.pine) ([TradingView](https://www.tradingview.com/script/lwKuQYuA-Zero-Loop-4-in-1-Confluence-Suite-Pineify/)) | Indicator | Zero-loop `O(1)` 4-in-1 suite (EMA ribbon + Bollinger Bands + ATR trailing stop + RSI/ADX HUD) — **11/64 plots, 0 manual drawing slots** | Pass (0 errors) |
| **Pine Script v6** | [`pine-script-v6/buying-selling-pressure-pine-tiles.pine`](./pine-script-v6/buying-selling-pressure-pine-tiles.pine) | Indicator | Pine Script v6 **Pine Tiles** dashboard (`tile.table()` + `tile.chart()`, sortable multi-window buying/selling pressure table + independent cumulative net pressure curve, `overlay=true`) | Pass (0 errors) |
| **Pine Script v6** | [`pine-script-v6/buying-selling-pressure-oscillator.pine`](./pine-script-v6/buying-selling-pressure-oscillator.pine) ([TradingView](https://www.tradingview.com/script/15Go3Sjy-Buying-Selling-Pressure-Oscillator-Dashboard-Pineify/)) | Indicator | Community-publishable range-weighted buying/selling pressure histogram, signal EMA, and 4-window HUD (`O(1)` zero loops, closed-bar alerts) | Pass (0 errors) |
| **Pine Script v6** | [`pine-script-v6/ema-rsi-atr-risk-strategy.pine`](./pine-script-v6/ema-rsi-atr-risk-strategy.pine) | Strategy | Confirmed-bar EMA + RSI entries, ATR stop/target brackets, % equity sizing, webhook JSON alert payload | Pass (0 errors) |
| **Pine Script v6** | [`pine-script-v6/mtf-trend-volatility-screener.pine`](./pine-script-v6/mtf-trend-volatility-screener.pine) | Indicator | 6-symbol tuple-packed `request.security` screener table (Trend, RSI, ATR%, Volume ratio) | Pass (0 errors) |
| **MQL5 (MT5)** | [`mql5/VWAPSessionBands.mq5`](./mql5/VWAPSessionBands.mq5) | Indicator | Intraday session-reset VWAP with ±1 SD and ±2 SD standard deviation bands | Pass (MetaEditor 5) |
| **MQL5 (MT5)** | [`mql5/AtrTrendOrderSendEA.mq5`](./mql5/AtrTrendOrderSendEA.mq5) | Expert Advisor | Zero-dependency native `OrderSend` EA with confirmed-bar EMA crossover, ATR SL/TP, and % balance lot sizing | Pass (MetaEditor 5) |
| **MQL4 (MT4)** | [`mql4/EmaAtrTrendEA.mq4`](./mql4/EmaAtrTrendEA.mq4) | Expert Advisor | `#property strict` MT4 EA with bar-close EMA crossover, ATR SL/TP, and risk-normalized lots | Pass (MetaEditor 4) |
| **cTrader C#** | [`ctrader-csharp/EmaAtrTrendBot.cs`](./ctrader-csharp/EmaAtrTrendBot.cs) | cBot | `OnBar()` confirmed-bar EMA crossover with ATR pip stops/targets and normalized volume sizing | Pass (cTrader C#) |
| **NinjaScript 8** | [`ninjascript-8/DualTimeframeEmaStrategy.cs`](./ninjascript-8/DualTimeframeEmaStrategy.cs) | Strategy | Multi-series `State.Configure` (`AddDataSeries` 15m) with `BarsInProgress` routing and ATR tick brackets | Pass (NinjaScript 8) |
| **thinkScript (TOS)** | [`thinkscript/FairValueGapStudy.ts`](./thinkscript/FairValueGapStudy.ts) | Chart Study | 3-bar Fair Value Gap (FVG) upper study with ATR min-gap filter, `rec` unmitigated zone persistence, `AddCloud`, and alerts | Native TOS Editor (no CLI compiler) |
| **thinkScript (TOS)** | [`thinkscript/ProbabilityEnvelopeStudy.ts`](./thinkscript/ProbabilityEnvelopeStudy.ts) | Chart Study | Volatility-scaled +/-1 sigma (68%) & +/-2 sigma (95%) probability envelope with `imp_volatility()` + realized-vol fallback | Native TOS Editor (no CLI compiler) |
| **thinkScript (TOS)** | [`thinkscript/FvgPullbackStockHackerScan.ts`](./thinkscript/FvgPullbackStockHackerScan.ts) | Stock Hacker Scan | Strictly 1-plot boolean Stock Hacker FVG + RVOL scan with zero secondary aggregation | Native TOS Editor (no CLI compiler) |
| **thinkScript (TOS)** | [`thinkscript/MomentumFvgWatchlistColumn.ts`](./thinkscript/MomentumFvgWatchlistColumn.ts) | Watchlist Column | Sortable custom Watchlist column (`AddLabel` + `AssignBackgroundColor`) for EMA trend, RVOL, and active FVG state | Native TOS Editor (no CLI compiler) |

## Quick Start

### TradingView (Pine Script v6)
1. Open **Pine Editor** on any TradingView chart.
2. Paste any file from [`pine-script-v6/`](./pine-script-v6/) and click **Add to chart**.
3. For [`auto-mtf-support-resistance-zones.pine`](./pine-script-v6/auto-mtf-support-resistance-zones.pine), adjust `Higher Timeframe 1/2`, `Merge Distance (x ATR)`, and `Max Active Zones` in the indicator settings. All zones and PDH/PDL/PWH/PWL lines are rendered programmatically and do not count against TradingView Basic's 30 manual drawing limit.
4. For [`zero-loop-4in1-confluence-suite.pine`](./pine-script-v6/zero-loop-4in1-confluence-suite.pine), toggle the EMA ribbon, Bollinger Bands, ATR trailing stop, and RSI/ADX status HUD independently inside one indicator slot (free TradingView Basic accounts are capped at 2 indicators per chart). All calculations run in strict `O(1)` time with zero loops to avoid TradingView's 500 ms per-bar timeout (`RE10110`).

### MetaTrader 5 / MetaTrader 4
1. Open **MetaEditor** (`F4` in MT5/MT4) and copy the `.mq5` or `.mq4` file into `MQL5/Indicators`, `MQL5/Experts`, or `MQL4/Experts`.
2. Press `F7` to compile and attach to a chart or Strategy Tester.

### cTrader Automate
1. Open **cTrader Automate** -> **New cBot**, paste [`ctrader-csharp/EmaAtrTrendBot.cs`](./ctrader-csharp/EmaAtrTrendBot.cs), and click **Build**.

### NinjaTrader 8
1. Open **NinjaScript Editor**, create a new Strategy named `DualTimeframeEmaStrategy`, paste [`ninjascript-8/DualTimeframeEmaStrategy.cs`](./ninjascript-8/DualTimeframeEmaStrategy.cs), and press `F5` to compile.

## Related Documentation & Tools

- [Pine Script v6 AI Coding Agent](https://pineify.app/pine-script-ai-coding-agent) & [Visual Pine Script Editor](https://pineify.app/visual-pine-editor)
- [Guide: TradingView's 30 Drawing Limit & How to Fix It](https://pineify.app/resources/blog/tradingview-30-drawing-limit)
- [MQL5 AI Coding Agent](https://pineify.app/mql5-ai-coding-agent) · [MT5 VWAP Indicator Guide](https://pineify.app/mql5/vwap-indicator-mt5)
- [MQL4 AI Coding Agent](https://pineify.app/mql4-ai-coding-agent)
- [cTrader C# AI Coding Agent](https://pineify.app/ctrader-ai-coding-agent)
- [NinjaTrader 8 AI Coding Agent](https://pineify.app/ninjatrader-ai-coding-agent)
- [TradingView Official Profile (`@Pineify`)](https://www.tradingview.com/u/Pineify/)

## License

- Pine Script v6 templates: [Mozilla Public License 2.0 (MPL-2.0)](https://mozilla.org/MPL/2.0/) (standard TradingView open-source script license)
- MQL5, MQL4, cTrader C#, NinjaScript 8 templates & repository tooling: [MIT License](./LICENSE)


## Related Benchmark & Interactive Tools

- **[Pine Script v6 AI Compile Benchmark (2026)](https://github.com/Pineify/pine-script-v6-ai-benchmark)**: 30-task, 120-run TradingView Pine v6 compiler benchmark dataset (all raw scripts, Draft #1 diffs, CSV/JSON) — [Read full benchmark report](https://pineify.app/resources/blog/best-ai-for-pine-script-an-in-depth-guide-to-the-top-tools).
- **[TradingView Backtest CSV Analyzer](https://pineify.app/backtest-report/analyze-tradingview-csv)**: 100% browser-local analyzer for TradingView `List of Trades` CSV/XLSX exports (losing streaks, Ulcer Index, VaR95/CVaR95, Skewness, weekday/monthly heatmaps) — [Watch 4-min overfitting audit walkthrough (YouTube)](https://youtu.be/2d4EYltadCY).
- **[TradingView Plan Limits & Indicator Calculator (2026)](https://pineify.app/visual-pine-editor/tradingview-indicator-limits)**: Interactive calculator and limits matrix covering Basic through Ultimate plan caps (indicator slots, 30 manual drawings, 64 plot outputs, 500 ms runtime).
- **[TradingView Webhook JSON Generator & Validator](https://pineify.app/pine-script/guides/tradingview-webhook-alerts)**: Browser-local validator for TradingView alert placeholders, JSON syntax auto-fixes, and Pine Script v6 alert code.

### thinkorswim (thinkScript)
1. For chart studies (`FairValueGapStudy.ts`, `ProbabilityEnvelopeStudy.ts`), open **Charts -> Studies -> Edit Studies -> Studies tab -> Create**, paste the source, and click **OK**.
2. For `FvgPullbackStockHackerScan.ts`, open **Scan -> Stock Hacker -> Add filter -> Study -> Custom -> thinkScript Editor** (strictly 1 plot, choose timeframe in dropdown).
3. For `MomentumFvgWatchlistColumn.ts`, open **Watchlist -> Customize -> Custom Quotes -> thinkScript Editor**.
