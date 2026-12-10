//+------------------------------------------------------------------+
//|                                          AtrTrendOrderSendEA.mq5 |
//|                                    Copyright 2026, Pineify (MIT) |
//|                                https://pineify.app/mql5-ai-coding-agent |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Pineify"
#property link      "https://pineify.app/mql5-ai-coding-agent"
#property version   "1.00"

input int    InpFastEma   = 21;     // Fast EMA Period
input int    InpSlowEma   = 55;     // Slow EMA Period
input int    InpAtrPeriod = 14;     // ATR Period
input double InpSlAtrMult = 2.0;    // Stop-Loss (x ATR)
input double InpTpAtrMult = 3.0;    // Take-Profit (x ATR)
input double InpRiskPct   = 1.0;    // Risk Per Trade (% Balance)
input ulong  InpMagic     = 202612; // EA Magic Number
input ulong  InpDeviation = 15;     // Max Deviation (Points)

int      g_fastHandle  = INVALID_HANDLE;
int      g_slowHandle  = INVALID_HANDLE;
int      g_atrHandle   = INVALID_HANDLE;
datetime g_lastBarTime = 0;

int OnInit()
{
   g_fastHandle = iMA(_Symbol, _Period, InpFastEma, 0, MODE_EMA, PRICE_CLOSE);
   g_slowHandle = iMA(_Symbol, _Period, InpSlowEma, 0, MODE_EMA, PRICE_CLOSE);
   g_atrHandle  = iATR(_Symbol, _Period, InpAtrPeriod);

   if(g_fastHandle == INVALID_HANDLE || g_slowHandle == INVALID_HANDLE || g_atrHandle == INVALID_HANDLE)
   {
      Print("Indicator handle creation failed, error=", GetLastError());
      return(INIT_FAILED);
   }
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
   if(g_fastHandle != INVALID_HANDLE) IndicatorRelease(g_fastHandle);
   if(g_slowHandle != INVALID_HANDLE) IndicatorRelease(g_slowHandle);
   if(g_atrHandle  != INVALID_HANDLE) IndicatorRelease(g_atrHandle);
}

double CalcRiskLots(double stopDistancePrice)
{
   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double minVol    = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxVol    = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double volStep   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   if(stopDistancePrice <= 0.0 || tickSize <= 0.0 || tickValue <= 0.0 || volStep <= 0.0)
      return(minVol);

   double riskMoney  = AccountInfoDouble(ACCOUNT_BALANCE) * (InpRiskPct / 100.0);
   double lossPerLot = (stopDistancePrice / tickSize) * tickValue;
   if(lossPerLot <= 0.0)
      return(minVol);

   double rawLots     = riskMoney / lossPerLot;
   double steppedLots = MathFloor(rawLots / volStep) * volStep;
   return(MathMax(minVol, MathMin(maxVol, NormalizeDouble(steppedLots, 2))));
}

bool HasOpenPosition(ENUM_POSITION_TYPE &posType, ulong &ticket, double &volume)
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong t = PositionGetTicket(i);
      if(t > 0 && PositionGetString(POSITION_SYMBOL) == _Symbol && (ulong)PositionGetInteger(POSITION_MAGIC) == InpMagic)
      {
         posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
         volume  = PositionGetDouble(POSITION_VOLUME);
         ticket  = t;
         return(true);
      }
   }
   return(false);
}

bool CloseTicket(ulong ticket, ENUM_POSITION_TYPE posType, double volume)
{
   MqlTradeRequest req;
   MqlTradeResult  res;
   ZeroMemory(req);
   ZeroMemory(res);

   req.action       = TRADE_ACTION_DEAL;
   req.position     = ticket;
   req.symbol       = _Symbol;
   req.volume       = volume;
   req.deviation    = InpDeviation;
   req.magic        = InpMagic;
   req.type         = (posType == POSITION_TYPE_BUY) ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
   req.price        = (posType == POSITION_TYPE_BUY) ? SymbolInfoDouble(_Symbol, SYMBOL_BID) : SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   req.type_filling = ORDER_FILLING_IOC;

   if(!OrderSend(req, res) || (res.retcode != TRADE_RETCODE_DONE && res.retcode != TRADE_RETCODE_PLACED))
   {
      Print("Close failed, retcode=", res.retcode);
      return(false);
   }
   return(true);
}

bool OpenMarketOrder(ENUM_ORDER_TYPE orderType, double volume, double price, double sl, double tp, string comment)
{
   MqlTradeRequest req;
   MqlTradeResult  res;
   ZeroMemory(req);
   ZeroMemory(res);

   req.action       = TRADE_ACTION_DEAL;
   req.symbol       = _Symbol;
   req.volume       = volume;
   req.type         = orderType;
   req.price        = price;
   req.sl           = sl;
   req.tp           = tp;
   req.deviation    = InpDeviation;
   req.magic        = InpMagic;
   req.comment      = comment;
   req.type_filling = ORDER_FILLING_IOC;

   if(!OrderSend(req, res) || (res.retcode != TRADE_RETCODE_DONE && res.retcode != TRADE_RETCODE_PLACED))
   {
      Print("OrderSend failed, retcode=", res.retcode);
      return(false);
   }
   return(true);
}

void OnTick()
{
   datetime barTime = iTime(_Symbol, _Period, 0);
   if(barTime == g_lastBarTime)
      return;
   g_lastBarTime = barTime;

   double fastBuf[2], slowBuf[2], atrBuf[1];
   if(CopyBuffer(g_fastHandle, 0, 1, 2, fastBuf) < 2) return;
   if(CopyBuffer(g_slowHandle, 0, 1, 2, slowBuf) < 2) return;
   if(CopyBuffer(g_atrHandle,  0, 1, 1, atrBuf)  < 1) return;

   // Confirmed closed bars: index 0 = bar[2], index 1 = bar[1]
   bool bullCross = (fastBuf[0] <= slowBuf[0]) && (fastBuf[1] > slowBuf[1]);
   bool bearCross = (fastBuf[0] >= slowBuf[0]) && (fastBuf[1] < slowBuf[1]);
   double atr     = atrBuf[0];
   if(atr <= 0.0) return;

   ENUM_POSITION_TYPE openType = POSITION_TYPE_BUY;
   ulong  openTicket = 0;
   double openVol    = 0.0;
   bool   hasPos     = HasOpenPosition(openType, openTicket, openVol);

   int    digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   double ask    = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid    = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   if(bullCross)
   {
      if(hasPos && openType == POSITION_TYPE_SELL && CloseTicket(openTicket, openType, openVol))
         hasPos = false;

      if(!hasPos)
      {
         double slDist = atr * InpSlAtrMult;
         double sl     = NormalizeDouble(ask - slDist, digits);
         double tp     = NormalizeDouble(ask + atr * InpTpAtrMult, digits);
         OpenMarketOrder(ORDER_TYPE_BUY, CalcRiskLots(slDist), ask, sl, tp, "Pineify ATR Trend Buy");
      }
   }
   else if(bearCross)
   {
      if(hasPos && openType == POSITION_TYPE_BUY && CloseTicket(openTicket, openType, openVol))
         hasPos = false;

      if(!hasPos)
      {
         double slDist = atr * InpSlAtrMult;
         double sl     = NormalizeDouble(bid + slDist, digits);
         double tp     = NormalizeDouble(bid - atr * InpTpAtrMult, digits);
         OpenMarketOrder(ORDER_TYPE_SELL, CalcRiskLots(slDist), bid, sl, tp, "Pineify ATR Trend Sell");
      }
   }
}
//+------------------------------------------------------------------+
