# 🇯🇴 Jordan on the World Stage: 150 Years of International Football (SQL Analysis)

**Tools & Skills:** `Google BigQuery` | `Standard SQL` | `Data Modeling` | `Window Functions` | `Sports Analytics`

## 📌 Project Overview
This project analyzes **150+ years of international football history (1872–2026)** using **Google BigQuery**, focusing on the historical performance of the **Jordan National Football Team** ahead of the 2026–27 season. 

Acting as a Data Analyst, I explored historical match results, goal-scoring trends, data completeness, and tournament performance across the **2023 AFC Asian Cup** and the **2026 FIFA World Cup**.

---

## 🗂️ Dataset Structure
The analysis integrates three relational tables loaded into BigQuery under the `football` dataset:
1. **`football.matches`** (`49,807` rows): Complete match history including dates, teams, scores, and tournaments (`1872-11-30` to `2026-09-30`).
2. **`football.goals`** (`47,914` rows): Goal-level records detailing scorers, match minutes, penalties, and own goals.
3. **`football.shootouts`** (`694` rows): Historical penalty shootout outcomes and winners.

---

## 🎯 Business & Analytical Questions Addressed

### Part 1: Data Exploration & Normalization
1. **Dataset Scope:** What are the total row counts across the `matches`, `goals`, and `shootouts` tables, and what date range does the data span?
2. **Team-Level Modeling & Audit:** How can we restructure match-level records into a clean, normalized `team_matches` view (one row per team per match) and verify its integrity?

### Part 2: Jordan's Historical Performance
3. **All-Time Record:** What is Jordan's overall record (matches played, wins, draws, losses, goals scored/conceded, and win percentage)?
4. **Performance Trajectory:** Has Jordan's win rate improved over time when broken down by decade?
5. **Frequent Rivals:** Which opponents has Jordan faced at least 10 times, and what is the head-to-head record against each?
6. **Record Victories:** What are Jordan's top five largest winning margins in international football?

### Part 3: Tournament Deep Dive & Data Quality
7. **2023 AFC Asian Cup Run:** How did Jordan perform match-by-match during the 2023 Asian Cup (played in 2024), and what was their cumulative goal progression?
8. **2026 FIFA World Cup Debut:** What are the full goal-by-goal details (scorers, minutes, penalties, own goals) across all matches played by Jordan at the 2026 World Cup?
9. **Data Completeness Audit:** Can we reliably build an all-time top scorers ranking for Jordan from this dataset, or are historical scorer records missing?

### Part 4: 2026 World Cup Benchmarking & Advanced Analytics
10. **Offensive Benchmarking:** Which teams at the 2026 FIFA World Cup scored more goals per match than the tournament's team average?
11. **Golden Boot Race:** Who finished in the top three scoring ranks at the 2026 World Cup (accounting for ties)?
12. **Annual Scoring Trends (2015–2026):** How many goals has Jordan scored each year since 2015, including year-over-year changes and running totals?
13. **Penalty Shootout Analysis:** What is Jordan's all-time penalty shootout record, and which national team holds the world record for shootout wins?

---

## 🛠️ Key SQL Techniques Applied
* **Data Modeling & Views:** Built a normalized `football.team_matches` view using `UNION ALL` and `CASE` expressions to transform match-level records into team-level rows (`99,614` rows) with full data auditing.
* **Common Table Expressions (CTEs):** Structured multi-step analytical queries for readability and modularity.
* **Window Functions:** Applied `SUM() OVER()`, `LAG()`, and `DENSE_RANK()` alongside `QUALIFY` to compute running totals, year-over-year goal differences, and tournament top-scorer rankings.
* **Joins & Data Quality Auditing:** Used `INNER JOIN` and `LEFT JOIN` to combine match and goal datasets and identify missing historical scorer records.
* **Aggregations & Subqueries:** Leveraged conditional aggregation (`COUNTIF`), `HAVING` filters, and scalar subqueries for benchmarking.

---

## 📊 Key Analytical Insights

### 1. Jordan's All-Time Performance
* **Overall Record:** Across **494 international matches**, Jordan achieved **181 wins, 136 draws, and 177 losses** (**36.6% win rate**), scoring **630 goals** and conceding **559**.
* **Historical Growth:** Jordan's win rate improved significantly over the decades—rising from **7.7% in the 1960s** to consistently **over 35% since the 1990s**.
* **Biggest Victories:** Jordan's largest margin of victory was a **9–0 win against Nepal** (2011 World Cup Qualification), followed by an **8–0 victory over Bangladesh** (2016).
* **Top Rivalries:** Jordan has faced **14 nations at least 10 times**, with **Iraq** being the most frequent opponent (48 matches).

### 2. Major Tournaments (2023 Asian Cup & 2026 World Cup)
* **2023 AFC Asian Cup (Played in 2024):** Tracked Jordan's historic run to the final across **7 matches**, scoring a cumulative total of **13 goals**.
* **2026 FIFA World Cup:** Analyzed all **11 goals** scored across Jordan's three debut World Cup group-stage matches, and benchmarked all 48 participating nations—identifying **22 teams** that scored above the tournament's average goals-per-match rate (led by Germany and the Netherlands at **2.75 goals/match**).

### 3. Data Completeness Audit
* **Scorer Coverage Limitation:** Out of **321 matches** in which Jordan scored at least one goal, **240 matches** lack individual scorer records in the `goals` table. Consequently, building a reliable all-time top scorers ranking from this dataset alone is not recommended without external data enrichment.

---

## 📁 Repository Files
* [`jordan_football_analysis.sql`](./jordan_football_analysis.sql): Complete, end-to-end executable BigQuery SQL script covering data modeling, integrity audits, historical performance, and window-function analytics.

---

## 👩‍💻 Author
**Amal Alkilany**  
Data Analyst | SQL & BigQuery | Power BI | Machine Learning  
* [GitHub Profile](https://github.com/amal-alkilany)

 
