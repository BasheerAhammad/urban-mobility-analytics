# Excel Dashboard — Build Instructions
## Urban Mobility Intelligence: City Bike-Share Analytics

---

## SETUP STEPS

### Step 1: Load & Transform Data
1. Open Excel → Data tab → Get Data → From Text/CSV
2. Load `bike_share_trips_cleaned.csv`
3. In Power Query:
   - Change `start_time` and `end_time` to DateTime type
   - Add column: `trip_duration_min = trip_duration_sec / 60`
   - Add column: `start_hour = Hour([start_time])`
   - Add column: `month_num = Month([start_time])`
   - Add column: `is_weekend = IF([day_of_week] IN {"Saturday","Sunday"}, 1, 0)`
   - Close & Load to Data Model

---

### Step 2: Create Pivot Tables (separate sheets)

#### PT1 — Monthly Trips + Avg Duration
- Rows: month_name (sort by month_num)
- Values: Count of trip_id | Average of trip_duration_min
- Chart: Combo (Bar + Line)

#### PT2 — Hourly Demand by User Type
- Rows: start_hour
- Columns: user_type
- Values: Count of trip_id
- Chart: Line chart with markers

#### PT3 — Weather Impact
- Rows: weather_condition
- Values: Count of trip_id | Average of trip_duration_min | Average of temperature_c
- Chart: Clustered bar

#### PT4 — Station Net Flow
- Rows: start_station_name (for departures)
- Values: Count of trip_id
- Then separate PT for arrivals by end_station_name
- Merge with VLOOKUP/XLOOKUP → manual net flow column
- Chart: Horizontal bar (conditional colours)

#### PT5 — User Type Comparison
- Rows: user_type
- Values: Count, Avg Duration, % of Weekend trips
- Chart: Grouped column

#### PT6 — Day × Hour Heatmap
- Rows: day_of_week
- Columns: start_hour
- Values: Count of trip_id
- Apply Conditional Formatting → Colour Scale (White → Orange → Red)

---

### Step 3: Build Dashboard Sheet

**Tab name:** 🏙️ Dashboard

**Layout:**

```
Row 1 (height 60):  [Title Banner] "🚲 Urban Mobility Intelligence | 2023"
Row 2–5:            [5 KPI Cards using named ranges + COUNTIFS/AVERAGEIF formulas]
Row 6–20:           Monthly Trend Chart (left) + User Type Donut (right)
Row 21–35:          Weather Impact Chart (left) + Hourly Demand Chart (right)
Row 36–50:          Day×Hour Heatmap (full width)
```

**KPI Formulas (cells):**
```excel
=COUNTA(data[trip_id])                              → Total Trips
=AVERAGE(data[trip_duration_min])                   → Avg Duration
=COUNTIF(data[user_type],"Subscriber")/COUNTA(data[trip_id]) → Subscriber %
=INDEX(data[start_station_name],MATCH(MAX(COUNTIF(data[start_station_name],data[start_station_name])),COUNTIF(data[start_station_name],data[start_station_name]),0))  → Top Station
=INDEX(data[day_of_week],MATCH(MAX(COUNTIF(data[day_of_week],data[day_of_week])),COUNTIF(data[day_of_week],data[day_of_week]),0))  → Busiest Day
```

---

### Step 4: Add Slicers

1. Click any Pivot Table → Insert → Slicer
2. Add slicers for: `month_name`, `user_type`, `weather_condition`, `is_holiday`
3. Right-click each slicer → Report Connections → connect to ALL pivot tables
4. Style slicers: Slicer Styles → match brand colors

---

### Step 5: Formatting

**Colours:**
- Primary Blue: `#2563EB`
- Success Green: `#22C55E`
- Orange: `#F97316`
- Red: `#EF4444`
- Background: `#F8FAFC`
- Text: `#1E293B`

**Fonts:**
- Title: Calibri 18 Bold, Dark Navy
- Subtitles: Calibri 12, Gray
- Data: Calibri 11, Black

**Chart formatting:**
- Remove gridlines → subtle horizontal only
- Remove chart borders
- White chart area
- Bold axis titles
- Add data labels on KPI cards

---

### Tab Structure
```
Tabs:
📥 Raw Data
🧹 Cleaned Data
📊 Pivot_Monthly
📊 Pivot_Hourly
📊 Pivot_Weather
📊 Pivot_Station
📊 Pivot_UserType
📊 Pivot_Heatmap
🏙️ Dashboard          ← Main dashboard tab
📋 Insights           ← Bullet-point findings
```
