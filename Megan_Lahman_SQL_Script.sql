--Q1
-- What range of years for baseball games played does the provided database cover? 
SELECT MIN(yearid)
FROM teams;

SELECT MAX(yearid)
FROM teams;
--1871-2016

--Q2
-- Find the name and height of the shortest player in the database. 
-- How many games did he play in? What is the name of the team for which he played?
SELECT namefirst,
	namelast,
	height,
	g_all, name AS team_name
FROM people
	JOIN appearances ON people.playerid = appearances.playerid
	JOIN teams ON appearances.teamid = teams.teamid AND appearances.yearid = teams.yearid
WHERE height = (SELECT MIN(height) FROM people);	
--Eddie Gaedel, 43 inches, 1 game for the St. Louis Browns.

--Q3
-- Find all players in the database who played at Vanderbilt University. 
-- Create a list showing each player’s first and last names as well as the total salary they earned in the major leagues.
-- Sort this list in descending order by the total salary earned. Which Vanderbilt player earned the most money in the majors?
SELECT namefirst,
	namelast,
	SUM(salary) AS total_salary
FROM people
		JOIN collegeplaying ON people.playerid = collegeplaying.playerid
		JOIN schools ON collegeplaying.schoolid = schools.schoolid
		JOIN salaries ON people.playerid = salaries.playerid
WHERE schoolname = 'Vanderbilt University'
GROUP BY namefirst, 
namelast
ORDER BY total_salary DESC;
--David Price

--Q4
-- Using the fielding table, group players into three groups based on their position: label players with position OF as "Outfield", 
-- those with position "SS", "1B", "2B", and "3B" as "Infield", and those with position "P" or "C" as "Battery". 
-- Determine the number of putouts made by each of these three groups in 2016.
SELECT 
		CASE WHEN pos = 'OF' THEN 'Outfield'
		WHEN pos IN ('SS','1B','2B','3B') THEN 'Infield'
		WHEN pos IN ('P','C') THEN 'Battery'
			END AS position_group,
			SUM(po) AS total_putouts
FROM fielding
WHERE yearid = 2016
GROUP BY position_group;
-- Battery 41424, Infield 58934, Outfield 29560

--Q5 
-- Find the average number of strikeouts per game by decade since 1920. 
-- Round the numbers you report to 2 decimal places. Do the same for home runs per game. 
-- Do you see any trends?
SELECT 
	(yearid/10) * 10 AS decade,
	ROUND(CAST(SUM(so) AS NUMERIC)/ SUM(g),2) AS avg_so_per_game,
	ROUND(CAST(SUM(hr) AS NUMERIC)/ SUM(g),2) AS avg_hr_per_game
FROM teams
WHERE yearid >= 1920
GROUP BY decade
ORDER BY decade;
-- increase in SO, increase in HR

--Q6
-- Find the player who had the most success stealing bases in 2016, where __success__ 
-- is measured as the percentage of stolen base attempts which are successful. 
-- (A stolen base attempt results either in a stolen base or being caught stealing.) 
-- Consider only players who attempted _at least_ 20 stolen bases.
SELECT namefirst,
	namelast,
	ROUND(CAST(sb AS NUMERIC)/(sb+cs)*100,2) AS success_pct
FROM batting
JOIN people ON batting.playerid = people.playerid
WHERE batting.yearid = 2016 AND (sb+ cs) >= 20
ORDER BY success_pct DESC
LIMIT 1;
-- Chris Owings, 91.3

--Q7
-- From 1970 – 2016, what is the largest number of wins for a team that did not win the world series?
-- What is the smallest number of wins for a team that did win the world series? Doing this will probably 
-- result in an unusually small number of wins for a world series champion – determine why this is the case. 
-- Then redo your query, excluding the problem year. 
SELECT yearid, 
	teamid, 
	name,
	w
FROM teams
WHERE yearid BETWEEN 1970 AND 2016
AND wswin ='N'
ORDER BY w DESC
LIMIT 1;

SELECT yearid, 
	teamid, 
	name,
	w
FROM teams
WHERE yearid BETWEEN 1970 AND 2016
AND wswin ='Y'
ORDER BY w ASC
LIMIT 1;

-- Most wins by non champion, 116 Seattle Mariners
-- Fewest wins by champion, 63 Los Angeles Dodgers
-- In 1981 there was a mid season strike which resulted in one third of the season being cancelled.

SELECT yearid,
name,
teamid,
W
FROM teams
WHERE yearid BETWEEN 1970 AND 2016
AND yearid !=1981
AND wswin = 'Y'
ORDER BY w ASC
LIMIT 1;
-- 83 St. Louis Cardinals

-- How often from 1970 – 2016 was it the case that a team with the most wins also won the world series?
-- What percentage of the time?

WITH yearlymaxwins AS (
    SELECT yearid, MAX(w) AS maxwins
    FROM teams
    WHERE yearid BETWEEN 1970 AND 2016
    GROUP BY yearid
),
bestteams AS (
    SELECT t.yearid, t.wswin
    FROM teams t
    JOIN yearlymaxwins y
      ON t.yearid = y.yearid
     AND t.w = y.maxwins
    WHERE t.yearid != 1994
)
SELECT 
    COUNT(DISTINCT yearid) AS totalyears,
    SUM(CASE WHEN wswin = 'Y' THEN 1 ELSE 0 END) AS bestrecordwswins,
    ROUND(
        100.0 * SUM(CASE WHEN wswin = 'Y' THEN 1 ELSE 0 END)
        / COUNT(DISTINCT yearid),
        2
    ) AS winpct
FROM bestteams;
-- 26.09%

--Q8
-- Using the attendance figures from the homegames table, 
-- find the teams and parks which had the top 5 average attendance per game in 2016 (where average attendance is defined 
-- as total attendance divided by number of games). Only consider parks where there were at least 10 games played. 
-- Report the park name, team name, and average attendance. Repeat for the lowest 5 average attendance.

SELECT 
    p.park_name,
    t.name,
    SUM(h.attendance) * 1.0 / SUM(h.games) AS avg_attendance
FROM homegames h
JOIN parks p 
    ON h.park = p.park
JOIN teams t 
    ON h.team = t.teamid 
   AND h.year = t.yearid
WHERE h.year = 2016 
  AND h.games >= 10
GROUP BY 
    p.park_name,
    t.name
ORDER BY avg_attendance DESC;

--Q9
-- Which managers have won the TSN Manager of the Year award in both the National League (NL) and the American League (AL)? 
-- Give their full name and the teams that they were managing when they won the award.

SELECT 
    p.namefirst || ' ' || p.namelast AS manager_name,
    am.yearid AS award_year,
    am.lgid AS league,
    t.name AS team_managed
FROM public.awardsmanagers am
JOIN public.people p ON am.playerid = p.playerid
JOIN public.managers m ON am.playerid = m.playerid AND am.yearid = m.yearid
JOIN public.teams t ON m.teamid = t.teamid AND m.yearid = t.yearid
WHERE am.awardid = 'TSN Manager of the Year'
AND am.playerid IN (
    SELECT playerid 
    FROM public.awardsmanagers 
    WHERE awardid = 'TSN Manager of the Year' AND lgid = 'AL'
)
AND am.playerid IN (
    SELECT playerid 
    FROM public.awardsmanagers 
    WHERE awardid = 'TSN Manager of the Year' AND lgid = 'NL'
)
ORDER BY manager_name, am.yearid;


--Q10
-- Find all players who hit their career highest number of home runs in 2016. Consider only players who have played in the league
-- for at least 10 years, and who hit at least one home run in 2016. Report the players' first and last names and the number of 
-- home runs they hit in 2016.

WITH player_career AS (
    SELECT playerid, MAX(hr) as max_hr, COUNT(DISTINCT yearid) as years_played
    FROM public.batting
    GROUP BY playerid
    HAVING COUNT(DISTINCT yearid) >= 10
)
SELECT p.namefirst, p.namelast, b.hr AS hr_2016
FROM public.batting b
JOIN player_career pc ON b.playerid = pc.playerid
JOIN public.people p ON b.playerid = p.playerid
WHERE b.yearid = 2016 
  AND b.hr = pc.max_hr 
  AND b.hr > 0
  AND NOT EXISTS (
      SELECT 1 FROM public.batting b2 
      WHERE b2.playerid = b.playerid AND b2.hr >= b.hr AND b2.yearid < 2016
  );