//+------------------------------------------------------------------+
//|                                                 EmaAtrTrendEA.mq4|
//|                                    Copyright 2026, Pineify (MIT) |
//|                               https://pineify.app/mql4-ai-coding-agent |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Pineify"
#property link      "https://pineify.app/mql4-ai-coding-agent"
#property version   "1.00"
#property strict

input int    InpFastEma   = 21;     // Fast EMA Period
input int    InpSlowEma   = 55;     // Slow EMA Period
input int    InpAtrPeriod = 14;     // ATR Period
input double InpSlAtrMult = 2.0;    // Stop-Loss (x ATR)
input double InpTpAtrMult = 3.0;    // Take-Profit (x ATR)
input double InpRiskPct   = 1.0;    // Risk Per Trade (% Balance)
input int    InpSlippage  = 15;     // Max Slippage (Points)
input int    InpMagic     = 202604; // EA Magic Number

datetime g_lastBarTime = 0;

double CalcRiskLots(double stopDistancePrice)
{
   double tickSize  = MarketInfo(Symbol(), MODE_TICKSIZE);
   double tickValue = MarketInfo(Symbol(), MODE_TICKVALUE);
   double minLot    = MarketInfo(Symbol(), MODE_MINLOT);
   double maxLot    = MarketInfo(Symbol(), MODE_MAXLOT);
   double lotStep   = MarketInfo(Symbol(), MODE_LOTSTEP);

   if(stopDistancePrice <= 0.0 || tickSize <= 0.0 || tickValue <= 0.0 || lotStep <= 0.0)
      return(minLot);

   double riskMoney  = AccountBalance() * (InpRiskPct / 100.0);
   double lossPerLot = (stopDistancePrice / tickSize) * tickValue;
   if(lossPerLot <= 0.0)
      return(minLot);

   double lots = MathFloor((riskMoney / lossPerLot) / lotStep) * lotStep;
   return(MathMax(minLot, MathMin(maxLot, NormalizeDouble(lots, 2))));
}

int FindOpenTicket(int &orderType)
{
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
      {
         if(OrderSymbol() == Symbol() && OrderMagicNumber() == InpMagic)
         {
            orderType = OrderType();
            return(OrderTicket());
         }
      }
   }
   return(-1);
}

void OnTick()
{
   if(Time[0] == g_lastBarTime)
      return;
   g_lastBarTime = Time[0];

   if(Bars < InpSlowEma + 5)
      return;

   double fastPrev = iMA(Symbol(), Period(), InpFastEma, 0, MODE_EMA, PRICE_CLOSE, 2);
   double slowPrev = iMA(Symbol(), Period(), InpSlowEma, 0, MODE_EMA, PRICE_CLOSE, 2);
   double fastCurr = iMA(Symbol(), Period(), InpFastEma, 0, MODE_EMA, PRICE_CLOSE, 1);
   double slowCurr = iMA(Symbol(), Period(), InpSlowEma, 0, MODE_EMA, PRICE_CLOSE, 1);
   double atr      = iATR(Symbol(), Period(), InpAtrPeriod, 1);

   if(atr <= 0.0)
      return;

   bool bullCross = (fastPrev <= slowPrev) && (fastCurr > slowCurr);
   bool bearCross = (fastPrev >= slowPrev) && (fastCurr < slowCurr);

   int openType = -1;
   int ticket   = FindOpenTicket(openType);

   if(bullCross)
   {
      if(ticket > 0 && openType == OP_SELL)
      {
         if(OrderSelect(ticket, SELECT_BY_TICKET))
         {
            if(!OrderClose(ticket, OrderLots(), Ask, InpSlippage, clrWhite))
               Print("OrderClose sell failed, error=", GetLastError());
         }
         ticket = -1;
      }
      if(ticket < 0)
      {
         double slDist = atr * InpSlAtrMult;
         double sl = NormalizeDouble(Ask - slDist, Digits);
         double tp = NormalizeDouble(Ask + atr * InpTpAtrMult, Digits);
         double lots = CalcRiskLots(slDist);
         int res = OrderSend(Symbol(), OP_BUY, lots, Ask, InpSlippage, sl, tp, "Pineify ATR Buy", InpMagic, 0, clrDodgerBlue);
         if(res < 0)
            Print("OrderSend buy failed, error=", GetLastError());
      }
   }
   else if(bearCross)
   {
      if(ticket > 0 && openType == OP_BUY)
      {
         if(OrderSelect(ticket, SELECT_BY_TICKET))
         {
            if(!OrderClose(ticket, OrderLots(), Bid, InpSlippage, clrWhite))
               Print("OrderClose buy failed, error=", GetLastError());
         }
         ticket = -1;
      }
      if(ticket < 0)
      {
         double slDist = atr * InpSlAtrMult;
         double sl = NormalizeDouble(Bid + slDist, Digits);
         double tp = NormalizeDouble(Bid - atr * InpTpAtrMult, Digits);
         double lots = CalcRiskLots(slDist);
         int res = OrderSend(Symbol(), OP_SELL, lots, Bid, InpSlippage, sl, tp, "Pineify ATR Sell", InpMagic, 0, clrCoral);
         if(res < 0)
            Print("OrderSend sell failed, error=", GetLastError());
      }
   }
}
//+------------------------------------------------------------------+
