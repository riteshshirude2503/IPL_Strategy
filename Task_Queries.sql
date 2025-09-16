--1. List the different dtypes of columns in table “ball_by_ball” (using information schema)
SELECT table_name, column_name, data_type FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'ball_by_ball'

--2. What is the total number of run scored in 1st season by RCB (bonus : also include the extra runs using the extra runs table
WITH cte_first_season AS(
	SELECT season_id
	FROM season 
	WHERE season_year = (SELECT MIN(season_year) FROM season)
)
SELECT t.team_name,
	s.season_year,
	SUM(b.runs_scored) AS total_runs_scored,
	SUM(er.extra_runs) AS total_extra_runs,
	SUM(b.runs_scored + er.extra_runs) AS total_runs
FROM team t 
	INNER JOIN matches m ON t.team_id = m.team_1 OR t.team_id = m.team_2
	INNER JOIN season s ON m.season_id = s.season_id
	INNER JOIN ball_by_ball b ON m.match_id = b.match_id AND t.team_id = b.team_batting
	LEFT OUTER JOIN extra_runs er ON er.match_id = m.match_id 
			AND er.innings_no = b.innings_no AND er.over_id = b.over_id
WHERE --m.season_id = (SELECT season_id FROM cte_first_season) AND
	 t.team_name = 'Royal Challengers Bangalore' 
GROUP BY t.team_name, s.season_year

--3. How many players were more than the age of 25 during season 2014?
--SELECT COUNT(DISTINCT p.player_id) AS player_above_25_in_2014
--FROM player p
--	INNER JOIN player_match pm ON p.player_id = pm.player_id
--	INNER JOIN matches m ON pm.match_id = m.match_id
--	INNER JOIN season s ON m.season_id = s.season_id
--WHERE s.season_year = 2014 
--	AND DATEDIFF(year, p.dob, '2014-01-01') > 25


--4. How many matches did RCB win in season 2013 ? 
--SELECT COUNT(m.match_id) AS RCB_Total_Wins_In_2013
--FROM team t
--	INNER JOIN matches m ON m.match_winner = t.team_id
--	INNER JOIN season s ON m.season_id = s.season_id
--WHERE t.team_name = 'Royal Challengers Bangalore' AND s.season_year = 2013


--5. List top 10 players according to their strike rate in last 4 seasons
--WITH cte_last_4_seasons AS(
--	SELECT TOP 4 season_id
--	FROM season 
--	ORDER BY season_year DESC
--),
--cte_qualified_matches AS(
--	SELECT m.*
--	FROM matches m 
--		INNER JOIN cte_last_4_seasons s ON m.season_id = s.season_id
--),
--cte_player_stats AS(
--	SELECT 
--		b.striker AS player_id, 
--		SUM(b.runs_scored) AS runs_scored,
--		COUNT(*) AS balls_faced
--	FROM ball_by_ball b
--		INNER JOIN cte_qualified_matches m ON b.match_id = m.match_id
--	GROUP BY b.striker
--)
--SELECT TOP 10
--	p1.player_id, 
--	p1.Player_Name,
--	p.runs_scored,
--	p.balls_faced,
--	CAST(ROUND((runs_scored * 100.00 / balls_faced), 2) AS DECIMAL(5, 2)) AS strike_rate 
--FROM cte_player_stats p
--	INNER JOIN player p1 ON p.player_id = p1.Player_Id
--ORDER BY strike_rate DESC


--6. What is the average runs scored by each batsman considering all the seasons?
--SELECT 
--	p.player_id, 
--	p.Player_Name,
--	COALESCE(SUM(b.Runs_Scored), 0) AS runs_scored,
--	COALESCE(COUNT(DISTINCT b.Match_Id), 0) AS matches_played,
--	COALESCE(CAST(SUM(b.Runs_Scored) * 1.0 / COUNT(DISTINCT b.Match_Id) AS DECIMAL(5, 2)), 0) AS avg_run_scored
--FROM player p 
--	LEFT OUTER JOIN Ball_by_Ball b ON p.Player_Id = b.Striker
--GROUP BY p.Player_Id, p.Player_Name
--ORDER BY avg_run_scored DESC

--7. What are the average wickets taken by each bowler considering all the seasons?
--SELECT 
--	b.Bowler,
--	p.player_name,
--	COUNT(DISTINCT b.match_id) AS matches_played,
--	SUM(CASE WHEN w.Match_Id IS NOT NULL AND w.Innings_No IS NOT NULL AND w.Over_Id IS NOT NULL AND w.Ball_Id IS NOT NULL THEN 1 ELSE 0
--		END) AS wicket_count,
--	CAST(SUM(CASE WHEN w.Match_Id IS NOT NULL AND w.Innings_No IS NOT NULL AND w.Over_Id IS NOT NULL AND w.Ball_Id IS NOT NULL THEN 1 ELSE 0
--		END) * 100.00 / COUNT(DISTINCT b.match_id) AS DECIMAL(10, 2)) AS average_wicket_taken
--FROM Ball_by_Ball b
--	LEFT OUTER JOIN Wicket_Taken w ON b.Match_Id = w.Match_Id AND b.Innings_No = w.Innings_No
--		AND b.Over_Id = w.Over_Id AND b.Ball_Id = w.Ball_Id 
--	INNER JOIN player p ON b.Bowler = p.player_id
--GROUP BY b.Bowler, p.Player_Name
--ORDER BY average_wicket_taken DESC


--8. List all the players who have average runs scored greater than overall average and who have taken wickets greater than overall average
--WITH cte_player_batting_average AS(
--	SELECT 
--		b.Striker AS player_id,
--		SUM(b.Runs_Scored) AS total_runs_scored,
--		COALESCE(result.no_of_dismissal, 0) AS no_of_dismissal,
--		CAST(CASE
--			WHEN COALESCE(result.no_of_dismissal, 0) > 0 THEN SUM(b.Runs_Scored) * 1.0 / COALESCE(result.no_of_dismissal, 0)
--			ELSE NULL
--		END AS DECIMAL(10, 2)) AS player_batting_average
--	FROM Ball_by_Ball b
--		LEFT OUTER JOIN (
--			SELECT Player_Out,
--				COUNT(*) AS no_of_dismissal
--			FROM Wicket_Taken
--			GROUP BY Player_Out
--		) AS result ON result.Player_Out = b.Striker
--	GROUP BY b.Striker, result.no_of_dismissal
--),
--cte_batting_average AS(
--	SELECT
--		AVG(player_batting_average) AS batting_average
--	FROM cte_player_batting_average
--),
--cte_extra_runs AS(
--	SELECT er.*, et.Extra_Name
--	FROM Extra_Runs er 
--		INNER JOIN Extra_Type et ON er.Extra_Type_Id = et.Extra_Id
--	WHERE et.Extra_Name IN ('wides', 'noballs')
--),
--cte_player_bowling_average AS(
--	SELECT 
--		b.bowler AS player_id,
--		SUM(CASE 
--			WHEN w.Match_Id IS NOT NULL AND w.Innings_No IS NOT NULL 
--				AND w.Over_Id IS NOT NULL AND w.Ball_Id IS NOT NULL THEN 1 
--			ELSE 0 END)
--		AS total_wickets,
--		SUM(COALESCE(b.Runs_Scored, 0) + COALESCE(er.extra_runs, 0)) AS runs_conceded,
--		CAST((CASE 
--			WHEN SUM(CASE 
--				WHEN w.Match_Id IS NOT NULL AND w.Innings_No IS NOT NULL 
--					AND w.Over_Id IS NOT NULL AND w.Ball_Id IS NOT NULL THEN 1 
--				ELSE 0 END) > 0 THEN SUM(COALESCE(b.Runs_Scored, 0) + COALESCE(er.extra_runs, 0)) / SUM(CASE 
--				WHEN w.Match_Id IS NOT NULL AND w.Innings_No IS NOT NULL 
--					AND w.Over_Id IS NOT NULL AND w.Ball_Id IS NOT NULL THEN 1 
--				ELSE 0 END) 
--			ELSE NULL
--		END) AS DECIMAL(10, 2)) AS player_bowling_average
--	FROM Ball_by_Ball b
--		LEFT OUTER JOIN Wicket_Taken w ON b.Match_Id = w.Match_Id AND b.Innings_No = w.Innings_No
--			AND b.Over_Id = w.Over_Id AND b.Ball_Id = w.Ball_Id 
--		LEFT OUTER JOIN cte_extra_runs er ON b.Match_Id = er.Match_Id AND b.Innings_No = er.Innings_No 
--			 AND b.Over_Id = er.Over_Id AND b.Ball_Id = er.Ball_Id
--	--WHERE b.match_id = 598003 --AND b.Innings_No = 1 --AND b.Bowler = 66
--	GROUP BY b.Bowler
--),
--cte_bowling_average AS(	
--	SELECT 
--		AVG(player_bowling_average) AS bowling_average
--	FROM cte_player_bowling_average
--)
--SELECT a.player_id, p.Player_Name, a.player_batting_average, d.batting_average, b.player_bowling_average, c.bowling_average
--FROM cte_player_batting_average a
--	LEFT OUTER JOIN cte_player_bowling_average b ON a.player_id = b.player_id
--	LEFT OUTER JOIN cte_bowling_average c ON 1 = 1
--	LEFT OUTER JOIN cte_batting_average d ON 1 = 1
--	INNER JOIN player p ON a.player_id = p.player_id
--WHERE COALESCE(a.player_batting_average, 0) > d.batting_average 
--	AND COALESCE(b.player_bowling_average, 0) > c.bowling_average 

--9. Create a table rcb_record table that shows wins and losses of RCB in an individual venue.
--SELECT 
--	v.Venue_Name,t.Team_Name, 
--	SUM(CASE WHEN t.Team_Id = m.Match_Winner THEN 1 ELSE 0 END) AS wins,
--	SUM(CASE WHEN t.Team_Id <> m.Match_Winner THEN 1 ELSE 0 END) AS losses
--INTO rcb_record
--FROM Matches m
--	INNER JOIN Team t ON m.Team_1 = t.Team_Id OR m.Team_2 = t.Team_Id
--	INNER JOIN Venue v ON m.Venue_Id = v.Venue_Id
--WHERE t.Team_Name = 'Royal Challengers Bangalore'
--GROUP BY v.Venue_Name, t.Team_Name
--ORDER BY wins, losses


--10. What is the impact of bowling style on wickets taken.
--SELECT bs.Bowling_skill,
--	COUNT(*) AS wickets_taken
--FROM Ball_by_Ball b 
--	INNER JOIN Wicket_Taken w ON b.Match_Id = w.Match_Id AND b.Innings_No = w.Innings_No
--		AND b.Over_Id = w.Over_Id AND b.Ball_Id = w.Ball_Id
--	INNER JOIN player p ON b.Bowler = p.player_id
--	INNER JOIN Bowling_Style bs ON p.Bowling_skill = bs.Bowling_Id
--GROUP BY bs.Bowling_skill

--11. Write the sql query to provide a status of whether the performance of the team better than the previous year performance on the basis of number of runs scored by the team in the season and number of wickets taken 
--WITH cte_total_team_runs AS(
--SELECT
--	s.Season_Year,
--	t.Team_Name,
--	SUM(b.Runs_Scored + COALESCE(er.extra_runs, 0)) AS Total_Run_Scored
--FROM Ball_by_Ball b
--	LEFT OUTER JOIN Extra_Runs er ON b.Match_Id = er.Match_Id AND b.Innings_No = er.Innings_No 
--		AND b.Over_Id = er.Over_Id AND b.Ball_Id = er.Ball_Id
--	INNER JOIN Matches m ON m.Match_Id = b.Match_Id
--	INNER JOIN Season s ON m.Season_Id = s.Season_id
--	INNER JOIN Team t ON b.Team_Batting = t.Team_Id
--GROUP BY s.Season_Year, t.Team_Name
--),
--cte_total_team_wickets AS(
--	SELECT 
--		 s.Season_Year, t.team_name,  
--		 COUNT(*) AS total_wicket_taken
-- 	FROM Ball_by_Ball b 
--		INNER JOIN Wicket_Taken w ON b.Match_Id = w.Match_Id AND b.Innings_No = w.Innings_No
--			AND b.Over_Id = w.Over_Id AND b.Ball_Id = w.Ball_Id
--		INNER JOIN matches m ON b.Match_Id = m.Match_Id
--		INNER JOIN team t ON t.Team_Id = b.Team_Bowling
--		INNER JOIN Season s ON m.Season_Id = s.Season_Id
--	GROUP BY b.Team_Bowling, t.team_name, s.Season_Year
--)
--SELECT 
--	Season_Year, Team_Name, Total_Run_Scored, prev_year_run_scored, Total_Wicket_Taken, prev_year_wicket_taken,
--	CASE 
--		WHEN prev_year_run_scored IS NULL AND prev_year_wicket_taken IS NULL THEN 'No Data'
--		WHEN total_wicket_taken > COALESCE(prev_year_wicket_taken, 0) AND Total_Run_Scored > COALESCE(prev_year_run_scored, 0) THEN 'Improved'
--		WHEN total_wicket_taken < COALESCE(prev_year_wicket_taken, 0) AND Total_Run_Scored < COALESCE(prev_year_run_scored, 0) THEN 'Declined'
--		ELSE 'Mixed'
--	END AS Performance_Status
--FROM (
--	SELECT 
--		w.Season_Year,
--		r.Team_Name,
--		w.total_wicket_taken,
--		r.Total_Run_Scored,
--		LAG(w.total_wicket_taken) OVER(PARTITION BY r.team_Name ORDER BY w.season_year ASC) AS prev_year_wicket_taken,
--		LAG(r.Total_Run_Scored) OVER(PARTITION BY r.team_Name ORDER BY w.season_year ASC) AS prev_year_run_scored
--	FROM cte_total_team_wickets w
--		FULL OUTER JOIN cte_total_team_runs r ON w.Season_Year = r.Season_Year AND w.Team_Name = r.Team_Name
--) AS result
--ORDER BY Team_Name, Season_Year


--13. Using SQL, write a query to find out average wickets taken by each bowler in each venue. Also rank the gender according to the average value.
WITH cte_wicket_average AS(
	SELECT 
		p.Player_Name,
		v.Venue_Name,
		SUM(
			CASE WHEN w.Match_Id IS NOT NULL AND w.Innings_No IS NOT NULL AND w.Over_Id IS NOT NULL AND w.Ball_Id IS NOT NULL THEN 1 
			ELSE 0 END) AS wicket_count
	FROM Ball_by_Ball b
		INNER JOIN Wicket_Taken w ON b.Match_Id =  w.Match_Id AND b.Innings_No = w.Innings_No
			AND b.Over_Id = w.Over_Id AND b.Ball_Id = w.Ball_Id
		INNER JOIN player p ON b.Bowler = p.Player_Id
		INNER JOIN Matches m ON b.match_id = m.Match_Id
		INNER JOIN Venue v ON v.venue_id = m.Venue_Id
	GROUP BY p.Player_Name, v.Venue_Name
)
SELECT * FROM cte_wicket_average
ORDER BY Player_Name, wicket_count DESC



--14. Which of the given players have consistently performed well in past seasons? (will you use any visualisation to solve the problem)
-- Ans: I calculated standard deviation for all the players. as it will give a variation of dispersion in the data points which helps in understanding how spread 
--	 out tthe values in dataset are. 
-- Batting consistency: R Dravid with avg runs 26.17. 
-- Bowling consistency: RV Uthappa withh avg wickets per match 1.05

--15. Are there players whose performance is more suited to specific venues or conditions? (how would you present this using charts?) 
--Ans.This can be presented using heatmap visualization. In this venue average and player average will be calculated 
-- compare the values. 