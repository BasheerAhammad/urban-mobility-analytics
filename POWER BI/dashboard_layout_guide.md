# Power BI Report Layout Guide
## Urban Mobility Intelligence Dashboard

---

## PAGE 1 — Executive Overview

### Layout (1280 × 720px canvas)

```
┌─────────────────────────────────────────────────────────────────────────┐
│  🚲 Urban Mobility Intelligence  |  2023 Annual Report    [Filters: ▼] │
├──────────────┬──────────────┬──────────────┬──────────────┬─────────────┤
│ Total Trips  │ Avg Duration │ Subscriber % │  Top Station │ Busiest Day │
│  100,000+    │   18.5 min   │    68.2%     │  Central St  │   Monday    │
│  [KPI Card]  │  [KPI Card]  │  [KPI Card]  │  [KPI Card]  │  [KPI Card] │
├──────────────┴──────────────┴──────────────┼─────────────────────────────┤
│                                            │                             │
│   Monthly Trip Volume (Bar + Line)         │  User Type Donut Chart      │
│   Blue bars = trips, Red line = avg temp   │  Subscriber vs Customer     │
│                                            │                             │
│                                            │                             │
├────────────────────────────────────────────┴─────────────────────────────┤
│                                                                          │
│         Day × Hour Demand Heatmap (Yellow → Red scale)                  │
│         Rows: Mon-Sun   |   Columns: 0–23 hours                         │
│                                                                          │
└──────────────────────────────────────────────────────────────────────────┘

SLICERS: Month | Season | User Type | Weather Condition | Is Holiday
```

---

## PAGE 2 — Weather & Environmental Analysis

```
┌──────────────────────────────────────────────────────────────────────────┐
│  Weather Intelligence Panel                            [Weather Slicer ▼]│
├──────────────────────────────┬───────────────────────────────────────────┤
│  Trips by Weather (Clustered │   Temperature vs. Duration Scatter Plot   │
│  Bar — Clear/Cloudy/Rain/    │   X-axis: Temp °C                         │
│  Snow) + Avg Duration overlay│   Y-axis: Duration (min)                  │
│                              │   Color: User Type                        │
│                              │   Trend line enabled                      │
├──────────────────────────────┼───────────────────────────────────────────┤
│  Weather × User Type Matrix  │   Humidity Impact on Duration             │
│  (Stacked % Bar)             │   (Line chart with humidity bins)         │
│                              │                                           │
└──────────────────────────────┴───────────────────────────────────────────┘
```

---

## PAGE 3 — Station Operations

```
┌──────────────────────────────────────────────────────────────────────────┐
│  Station Intelligence & Rebalancing Alerts                               │
├─────────────────────────────────┬────────────────────────────────────────┤
│  Map Visual (Lat/Long bubbles)  │   Station Net Flow Bar (Horizontal)    │
│  Bubble size = trip volume      │   Green = surplus, Red = deficit       │
│  Color = rebalancing status     │   With threshold reference line at 0   │
├─────────────────────────────────┼────────────────────────────────────────┤
│  Top Origin-Destination Table   │   Station Utilisation Ranking          │
│  (Origin | Dest | Trips | Mins) │   (Sorted bar chart)                   │
└─────────────────────────────────┴────────────────────────────────────────┘
```

---

## PAGE 4 — Rider Segmentation

```
┌──────────────────────────────────────────────────────────────────────────┐
│  Rider Profile Analysis                           [Age Group Slicer ▼]   │
├──────────────────────────────────┬───────────────────────────────────────┤
│  Age Group × User Type           │   Gender Distribution Donut           │
│  (Clustered Column)              │   Male / Female / Unknown             │
├──────────────────────────────────┼───────────────────────────────────────┤
│  Weekday vs Weekend Comparison   │   Holiday Effect Table                │
│  (Side-by-side bar per user type)│   Day Type | User | Trips | Dur       │
└──────────────────────────────────┴───────────────────────────────────────┘
```

---

## DAX Measures to Create

```dax
-- Total Trips
Total Trips = COUNTROWS(bike_share_trips)

-- Average Duration (minutes)
Avg Duration Min = AVERAGE(bike_share_trips[trip_duration_sec]) / 60

-- Subscriber Percentage
Subscriber % = 
DIVIDE(
    CALCULATE(COUNTROWS(bike_share_trips), bike_share_trips[user_type] = "Subscriber"),
    COUNTROWS(bike_share_trips)
) * 100

-- Weekend Trip Flag
Is Weekend = IF(bike_share_trips[day_of_week] IN {"Saturday","Sunday"}, 1, 0)

-- Rider Age
Rider Age = 2023 - bike_share_trips[birth_year]

-- Weather Sensitivity Index (trips vs clear day baseline)
Weather Sensitivity = 
VAR ClearTrips = CALCULATE(COUNTROWS(bike_share_trips), bike_share_trips[weather_condition] = "Clear")
VAR CurrentTrips = COUNTROWS(bike_share_trips)
RETURN DIVIDE(CurrentTrips, ClearTrips) * 100

-- Net Station Flow
Net Flow = [Arrivals] - [Departures]

-- Rolling 4-Week Average (requires date table)
Rolling 4W Trips = 
CALCULATE(
    [Total Trips],
    DATESINPERIOD('Date'[Date], LASTDATE('Date'[Date]), -28, DAY)
)
```

---

## Theme Colors (JSON for Power BI)

```json
{
  "name": "Urban Mobility",
  "dataColors": ["#2563EB","#22C55E","#F97316","#EF4444","#6366F1","#0EA5E9","#84CC16","#F59E0B"],
  "background": "#FFFFFF",
  "foreground": "#1E293B",
  "tableAccent": "#2563EB",
  "good": "#22C55E",
  "neutral": "#94A3B8",
  "bad": "#EF4444"
}
```
