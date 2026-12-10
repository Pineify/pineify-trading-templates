//+------------------------------------------------------------------+
//|                                            VWAPSessionBands.mq5  |
//|                                    Copyright 2026, Pineify (MIT) |
//|                                https://pineify.app/mql5/vwap-indicator-mt5 |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Pineify"
#property link      "https://pineify.app/mql5-ai-coding-agent"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 5
#property indicator_plots   5

#property indicator_label1  "VWAP"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_width1  2

#property indicator_label2  "Upper +1 SD"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrMediumSeaGreen
#property indicator_style2  STYLE_DASH

#property indicator_label3  "Lower -1 SD"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrMediumSeaGreen
#property indicator_style3  STYLE_DASH

#property indicator_label4  "Upper +2 SD"
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrCoral
#property indicator_style4  STYLE_DOT

#property indicator_label5  "Lower -2 SD"
#property indicator_type5   DRAW_LINE
#property indicator_color5  clrCoral
#property indicator_style5  STYLE_DOT

input double InpBandMult1 = 1.0; // Inner Band StdDev Multiplier
input double InpBandMult2 = 2.0; // Outer Band StdDev Multiplier

double BufVwap[];
double BufUpper1[];
double BufLower1[];
double BufUpper2[];
double BufLower2[];

int OnInit()
{
   SetIndexBuffer(0, BufVwap,   INDICATOR_DATA);
   SetIndexBuffer(1, BufUpper1, INDICATOR_DATA);
   SetIndexBuffer(2, BufLower1, INDICATOR_DATA);
   SetIndexBuffer(3, BufUpper2, INDICATOR_DATA);
   SetIndexBuffer(4, BufLower2, INDICATOR_DATA);
   IndicatorSetString(INDICATOR_SHORTNAME, "Session VWAP Bands [Pineify]");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   if(rates_total < 2)
      return(0);

   double cumPV   = 0.0;
   double cumVol  = 0.0;
   double cumPV2  = 0.0;
   int    lastDay = -1;

   for(int i = 0; i < rates_total; i++)
   {
      MqlDateTime dt;
      TimeToStruct(time[i], dt);
      int dayKey = dt.year * 1000 + dt.day_of_year;

      if(dayKey != lastDay)
      {
         cumPV   = 0.0;
         cumVol  = 0.0;
         cumPV2  = 0.0;
         lastDay = dayKey;
      }

      double tp  = (high[i] + low[i] + close[i]) / 3.0;
      double vol = (tick_volume[i] > 0) ? (double)tick_volume[i] : 1.0;

      cumPV  += tp * vol;
      cumVol += vol;
      cumPV2 += tp * tp * vol;

      if(cumVol > 0.0)
      {
         double vwap = cumPV / cumVol;
         double variance = MathMax(0.0, (cumPV2 / cumVol) - vwap * vwap);
         double sd = MathSqrt(variance);

         BufVwap[i]   = vwap;
         BufUpper1[i] = vwap + sd * InpBandMult1;
         BufLower1[i] = vwap - sd * InpBandMult1;
         BufUpper2[i] = vwap + sd * InpBandMult2;
         BufLower2[i] = vwap - sd * InpBandMult2;
      }
      else
      {
         BufVwap[i]   = EMPTY_VALUE;
         BufUpper1[i] = EMPTY_VALUE;
         BufLower1[i] = EMPTY_VALUE;
         BufUpper2[i] = EMPTY_VALUE;
         BufLower2[i] = EMPTY_VALUE;
      }
   }
   return(rates_total);
}
//+------------------------------------------------------------------+
