-- =============================================================================
-- Project: Jordan on the World Stage: 150 Years of International Football
-- Author: Amal Alkilany
-- Tool / Dialect: Google BigQuery (Standard SQL)
-- Description: End-to-end exploratory, historical, and tournament performance 
--              analysis of the Jordan National Football Team (1872–2026).
-- =============================================================================

-- =============================================================================
-- Part 1. Data Exploration & Normalization
-- =============================================================================

-- 1. Dataset Overview: Row counts across tables and historical date range
SELECT
  (SELECT COUNT(*) FROM football.matches) AS matches,
  (SELECT COUNT(*) FROM football.goals) AS goals,
  (SELECT COUNT(*) FROM football.shootouts) AS shootouts,
  (SELECT MIN(match_date) FROM football.matches) AS first_match,
  (SELECT MAX(match_date) FROM football.matches) AS last_match;
-- Rows: 1
-- Insight: The dataset contains 49,807 matches, 47,914 goals, and 694 shootouts spanning from 1872-11-30 to 2026-09-30.

-- 2. Data Modeling: Create normalized team-level view (one row per team per match)
CREATE OR REPLACE VIEW football.team_matches AS
WITH both_sides AS (
  SELECT
    match_id,
    match_date,
    tournament,
    home_team AS team,
    away_team AS opponent,
    home_score AS goals_for,
    away_score AS goals_against
  FROM football.matches
  UNION ALL
  SELECT
    match_id,
    match_date,
    tournament,
    away_team AS team,
    home_team AS opponent,
    away_score AS goals_for,
    home_score AS goals_against
  FROM football.matches
)
SELECT
  match_id,
  match_date,
  tournament,
  team,
  opponent,
  goals_for,
  goals_against,
  CASE
    WHEN goals_for > goals_against THEN 'win'
    WHEN goals_for = goals_against THEN 'draw'
    ELSE 'loss'
  END AS result
FROM both_sides;

-- 2b. Data Integrity Audit: Verify row counts and win/loss symmetry
SELECT
  COUNT(*) AS team_rows,
  COUNT(DISTINCT match_id) AS different_matches,
  COUNTIF(result = 'win') AS wins,
  COUNTIF(result = 'loss') AS losses,
  COUNTIF(result = 'draw') AS draws
FROM football.team_matches;
-- Rows: 1
-- Insight: The audit confirms 99,614 team rows across 49,807 unique matches (exactly double), with wins equal to losses (38,498 each) and 22,618 draw rows.

-- =============================================================================
-- Part 2. Jordan National Team Historical Performance
-- =============================================================================

-- 3. All-Time Record: Overall matches, results, goals, and win percentage
SELECT
  COUNT(*) AS matches,
  COUNTIF(result = 'win') AS wins,
  COUNTIF(result = 'draw') AS draws,
  COUNTIF(result = 'loss') AS losses,
  SUM(goals_for) AS goals_for,
  SUM(goals_against) AS goals_against,
  ROUND(COUNTIF(result = 'win') * 100.0 / COUNT(*), 1) AS win_pct
FROM football.team_matches
WHERE team = 'Jordan';
-- Rows: 1
-- Insight: Jordan has played 494 international matches overall, recording 181 wins, 136 draws, and 177 losses (a 36.6% win rate), while scoring 630 goals and conceding 559.

-- 4. Performance Trajectory: Win rate progression across decades
SELECT
  DIV(EXTRACT(YEAR FROM match_date), 10) * 10 AS decade,
  COUNT(*) AS matches,
  ROUND(COUNTIF(result = 'win') * 100.0 / COUNT(*), 1) AS win_pct
FROM football.team_matches
WHERE team = 'Jordan'
GROUP BY decade
ORDER BY decade ASC;
-- Rows: 7
-- Insight: Jordan's win percentage has steadily improved from 7.7% in the 1960s to over 35% since the 1990s (noting that the 2020s decade is still incomplete as data ends on 30 September 2026).

-- 5. Frequent Opponents: Head-to-head record against teams faced 10+ times
SELECT
  opponent,
  COUNT(*) AS matches,
  COUNTIF(result = 'win') AS wins,
  COUNTIF(result = 'draw') AS draws,
  COUNTIF(result = 'loss') AS losses
FROM football.team_matches
WHERE team = 'Jordan'
GROUP BY opponent
HAVING COUNT(*) >= 10
ORDER BY matches DESC, opponent ASC;
-- Rows: 14
-- Insight: Jordan has faced 14 opponents at least 10 times, playing Iraq most frequently (48 matches: 10 wins, 13 draws, 25 losses), followed by Syria (30 matches).

-- 6. Record Victories: Jordan's top five largest winning margins
SELECT
  match_date,
  opponent,
  tournament,
  goals_for,
  goals_against,
  (goals_for - goals_against) AS margin
FROM football.team_matches
WHERE team = 'Jordan'
  AND result = 'win'
ORDER BY margin DESC, match_date ASC
LIMIT 5;
-- Rows: 5
-- Insight: Jordan's biggest international victory was a 9-0 win against Nepal on 2011-07-23 during FIFA World Cup qualification, followed by an 8-0 win over Bangladesh in 2016.

-- =============================================================================
-- Part 3. Tournament Deep Dive & Data Quality Assessment
-- =============================================================================

-- 7. 2023 AFC Asian Cup Run: Match-by-match results and cumulative goals
SELECT
  match_date,
  opponent,
  goals_for,
  goals_against,
  result,
  SUM(goals_for) OVER (ORDER BY match_date ASC) AS goals_so_far
FROM football.team_matches
WHERE team = 'Jordan'
  AND tournament = 'AFC Asian Cup'
  AND match_date BETWEEN '2024-01-12' AND '2024-02-10'
ORDER BY match_date ASC;
-- Rows: 7
-- Insight: Across their seven matches in the 2023 AFC Asian Cup (played in early 2024), Jordan scored a cumulative total of 13 goals on their historic run to the final.

-- 8. 2026 FIFA World Cup Debut: Complete log of goals in Jordan's matches
SELECT
  m.match_date,
  m.home_team,
  m.away_team,
  g.minute,
  g.team,
  g.scorer,
  g.own_goal,
  g.penalty
FROM football.matches AS m
INNER JOIN football.goals AS g
  ON m.match_id = g.match_id
WHERE m.tournament = 'FIFA World Cup'
  AND m.match_date BETWEEN '2026-06-01' AND '2026-07-31'
  AND (m.home_team = 'Jordan' OR m.away_team = 'Jordan')
ORDER BY m.match_date ASC, g.minute ASC;
-- Rows: 11
-- Insight: A total of 11 goals were scored across Jordan's three group-stage matches at the 2026 FIFA World Cup (by both Jordan and their opponents), starting with Austria vs. Jordan on 2026-06-16.

-- 9. Data Completeness Audit: Evaluating scorer coverage for Jordan's scoring matches
WITH jordan_recorded_goals AS (
  SELECT DISTINCT match_id
  FROM football.goals
  WHERE team = 'Jordan'
)
SELECT
  COUNT(tm.match_id) AS scoring_matches,
  COUNTIF(jrg.match_id IS NULL) AS no_scorer_recorded
FROM football.team_matches AS tm
LEFT JOIN jordan_recorded_goals AS jrg
  ON tm.match_id = jrg.match_id
WHERE tm.team = 'Jordan'
  AND tm.goals_for > 0;
-- Rows: 1
-- Insight: An all-time top scorers ranking cannot be reliably constructed from this dataset alone because out of 321 matches where Jordan scored at least one goal, 240 matches lack individual scorer records in the goals table.

-- =============================================================================
-- Part 4. 2026 FIFA World Cup Benchmarking & Advanced Analytics
-- =============================================================================

-- 10. Offensive Benchmarking: Teams exceeding the 2026 World Cup average goals per match
WITH wc_2026_teams AS (
  SELECT
    team,
    COUNT(*) AS matches,
    SUM(goals_for) AS goals,
    ROUND(SUM(goals_for) * 1.0 / COUNT(*), 2) AS goals_per_match
  FROM football.team_matches
  WHERE tournament = 'FIFA World Cup'
    AND match_date BETWEEN '2026-06-01' AND '2026-07-31'
  GROUP BY team
)
SELECT
  team,
  matches,
  goals,
  goals_per_match
FROM wc_2026_teams
WHERE goals_per_match > (SELECT AVG(goals_per_match) FROM wc_2026_teams)
ORDER BY goals_per_match DESC, team ASC;
-- Rows: 22
-- Insight: Out of the 48 teams at the 2026 World Cup, 22 teams averaged more goals per match than the tournament team average, led by Germany and the Netherlands at 2.75 goals per match.

-- 11. Golden Boot Standings: Top three scoring ranks at the 2026 FIFA World Cup
WITH wc_2026_scorers AS (
  SELECT
    g.scorer,
    g.team,
    COUNT(*) AS goals
  FROM football.goals AS g
  INNER JOIN football.matches AS m
    ON g.match_id = m.match_id
  WHERE m.tournament = 'FIFA World Cup'
    AND m.match_date BETWEEN '2026-06-01' AND '2026-07-31'
    AND g.own_goal = FALSE
  GROUP BY g.scorer, g.team
)
SELECT
  scorer,
  team,
  goals,
  DENSE_RANK() OVER (ORDER BY goals DESC) AS goal_rank
FROM wc_2026_scorers
QUALIFY goal_rank <= 3
ORDER BY goal_rank ASC, goals DESC, scorer ASC;
-- Rows: 4
-- Insight: Kylian Mbappé won the 2026 World Cup Golden Boot with 10 goals, followed by Lionel Messi (8 goals), while Erling Haaland and Jude Bellingham tied for third place with 7 goals each.

-- 12. Annual Scoring Trends (2015–2026): Year-over-year change and cumulative goals
WITH jordan_yearly_goals AS (
  SELECT
    EXTRACT(YEAR FROM match_date) AS year,
    COUNT(*) AS matches,
    SUM(goals_for) AS goals
  FROM football.team_matches
  WHERE team = 'Jordan'
    AND EXTRACT(YEAR FROM match_date) >= 2015
  GROUP BY year
)
SELECT
  year,
  matches,
  goals,
  goals - LAG(goals) OVER (ORDER BY year ASC) AS change_on_last_year,
  SUM(goals) OVER (ORDER BY year ASC) AS running_goals
FROM jordan_yearly_goals
ORDER BY year ASC;
-- Rows: 12
-- Insight: Since 2015, Jordan's annual goal tally has fluctuated notably—peaking at 42 goals in 2024 and dropping to 1 goal in 2020—reaching a cumulative total of 243 goals across the 12-year period.

-- 13. Penalty Shootout Analysis: Jordan's record vs. all-time world leader
-- 13a. Jordan's penalty shootout record
SELECT
  COUNT(*) AS jordan_shootouts,
  COUNTIF(s.winner = 'Jordan') AS jordan_shootout_wins
FROM football.shootouts AS s
INNER JOIN football.matches AS m
  ON s.match_id = m.match_id
WHERE m.home_team = 'Jordan'
   OR m.away_team = 'Jordan';

 -- 13b. All-time penalty shootout wins leader
SELECT
  winner AS team,
  COUNT(*) AS shootout_wins
FROM football.shootouts
GROUP BY winner
ORDER BY shootout_wins DESC
LIMIT 1;
-- Rows: 2 queries (1 row each)
-- Insight: Jordan has lost all 5 of its all-time penalty shootouts (0 wins), while Egypt holds the all-time world record with 16 penalty shootout victories.

