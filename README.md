# Nigerian Urban Air Quality: SQL Analysis

**Ten business questions about air pollution in five Nigerian cities, each answered in SQL, from 87,600 hourly sensor readings (May 2021 to April 2023).**

Four cities (Abuja, Lagos, Benin City, Osogbo) are compared against a rural control site (Anyigba). Readings come from PurpleAir low-cost sensors run by the CAR-NASRDA monitoring network. The same record powers my [Sama forecasting app](https://github.com/ibuild-ai/sama-aqi-nigeria); this project looks at it through an analyst's lens.

## Key findings

- **Every city breathes air 5–8× the WHO annual guideline.** Abuja is worst at 39.4 µg/m³ (7.9× WHO), above the WHO daily limit on **99% of valid days**. Even the rural site is 2.3× the guideline. *(Q2)*
- **City air is 2–3.5× dirtier than rural air**, and the gap is widest in the rainy season (3.5×), when rain clears the regional dust and local urban sources dominate. *(Q3)*
- **The Harmattan doubles pollution.** Urban PM2.5 rises from 27.6 to 48.5 µg/m³ from December to February, and Lagos's worst week (Jan 2022) averaged **5.7× the WHO daily limit**. *(Q3, Q9)*
- **Mornings and evenings are the worst times to be outdoors.** Lagos and Benin City peak at 06:00–07:00, during the morning commute and before the air mixes upward, about 30% above their daily average. Midday is cleanest everywhere. *(Q5)*
- **Lagos went 83 days in a row above the WHO limit** (February to April 2022). *(Q7)*
- **Dry air matters more than wind.** At every wind speed, days with humidity below 60% carry roughly twice the PM2.5 of humid days, which is the Harmattan dust signal. *(Q10)*

🗣️ **[Findings briefing (PDF)](deck/Air_Quality_Briefing.pdf)** · [PowerPoint](deck/Air_Quality_Briefing.pptx) · **Every query and its output: [RESULTS.md](RESULTS.md)**

## Data model

```mermaid
erDiagram
    cities ||--o{ readings : "has hourly"
    cities {
        int city_id PK
        text city
        text state
        text setting "Urban / Rural"
        real latitude
        real longitude
    }
    readings {
        int city_id FK
        text reading_ts PK
        real pm25
        real pm10
        real temp_c
        real humidity_pct
        real wind_speed_ms
    }
    who_guidelines {
        text pollutant PK
        text averaging PK
        real limit_ugm3
    }
    aqi_breakpoints {
        text category PK
        real pm25_low
        real pm25_high
        int severity_rank
    }
```

`daily` is a view that applies the standard **75% completeness rule**: a day counts only if at least 18 of its 24 hours have a valid PM2.5 reading.

## The questions

| # | Question | SQL techniques |
|---|---|---|
| 1 | How complete is each city's record? | aggregates, correlated subquery |
| 2 | City league table against WHO guidelines | CTE, `RANK()`, `CROSS JOIN` to reference table |
| 3 | Urban vs rural, by season | `CASE` bucketing, `FILTER` aggregates |
| 4 | Harmattan effect per city | conditional aggregation pivot |
| 5 | Worst and cleanest hour of the day | `ROW_NUMBER()` and `AVG() OVER` partitions |
| 6 | Share of days in each AQI band | range (non-equi) join |
| 7 | Longest pollution episode | gaps-and-islands with window functions |
| 8 | Sharpest month-over-month jumps | `LAG()`, date arithmetic |
| 9 | Worst 7-day stretch | rolling `RANGE` window, named `WINDOW` |
| 10 | Do calm or dry days trap pollution? | `CASE` buckets, `FILTER` |

## Run it

```bash
python scripts/build_db.py path/to/hourly.parquet   # builds air_quality.db (already included)
python scripts/run_queries.py                       # runs sql/*.sql, writes results/ and RESULTS.md
```

Or open `air_quality.db` in DB Browser for SQLite, DBeaver or VS Code and run any file from `sql/`. The queries use standard SQL (CTEs, window functions, `FILTER`) and port to PostgreSQL with minimal changes (date functions).

## Caveats

- Sensor records have gaps, from 66% complete (Anyigba) to 94% (Lagos). Daily figures use only complete days, and a missing day ends an episode in Q7.
- PurpleAir readings are low-cost sensor data, not regulatory-grade measurements.

---
Abduljaleel AbdulSamad · [Portfolio](https://ibuild-ai.github.io/data-portfolio/) · [LinkedIn](https://www.linkedin.com/in/ibuild-ai)
