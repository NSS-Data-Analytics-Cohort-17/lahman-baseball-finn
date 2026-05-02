--Q1

SELECT MIN(year) AS start_year, MAX(year) AS end_year
FROM homegames;

--1871 to 2016

--Q2

SELECT namefirst, namelast, height, g_all, teams.name
FROM people
INNER JOIN batting USING (playerid)
INNER JOIN teams USING (teamid)
INNER JOIN appearances USING (playerid)
ORDER BY height ASC
LIMIT 1;

--Eddie Gaedel, 43, 1 game, St Louis Browns

--Q3

SELECT playerid, namefirst, namelast, SUM(salary) AS total_salary
FROM people
INNER JOIN collegeplaying USING (playerid)
INNER JOIN salaries USING (playerid)
WHERE schoolid = 'vandy'
GROUP BY playerid
ORDER BY total_salary DESC
LIMIT 1;

--David Price

--Q4

SELECT 
	CASE
		WHEN pos = 'OF' THEN 'Outfield'
		WHEN pos IN ('SS', '1B', '2B', '3B') THEN 'Infield'
		WHEN pos IN ('P', 'C') THEN 'Battery'
	END AS position_group, SUM(po) AS total_putouts
FROM fielding
WHERE yearid = 2016
GROUP BY position_group;

--Q5

SELECT (yearid/10 *10) AS decade,
		ROUND(SUM(so)::numeric / SUM(g)::numeric, 2) AS avg_so,
		ROUND(SUM(hr)::numeric / SUM(g)::numeric, 2) AS avg_hr
FROM teams
GROUP BY decade
ORDER BY decade;

--more so than hr across the board

--Q6

SELECT namefirst, namelast, ROUND(sb::numeric / (sb + cs) * 100, 2) AS percent_success
FROM batting
INNER JOIN people USING (playerid)
WHERE yearid = 2016 AND (sb + cs) >= 20
ORDER BY percent_success DESC
LIMIT 1;

--Chris Owings

--Q7

SELECT yearid, name, w
FROM teams
WHERE yearid BETWEEN 1970 AND 2016
AND wswin = 'N'
ORDER BY w DESC
LIMIT 1;

--Seattle Mariners 116 wins

SELECT yearid, name, w
FROM teams
WHERE yearid BETWEEN 1970 AND 2016
AND yearid <> 1981
AND wswin = 'Y'
ORDER BY w ASC
LIMIT 1;

--St Louis Cardinals 83 wins

--Q8

SELECT park_name, teams.name, (homegames.attendance / homegames.games) AS avg_attendance
FROM homegames
INNER JOIN parks ON homegames.park = parks.park
INNER JOIN teams ON homegames.team = teams.teamid AND homegames.year = teams.yearid
WHERE homegames.year = 2016 AND homegames.games >= 10
ORDER BY avg_attendance DESC
LIMIT 5;

SELECT park_name, teams.name, (homegames.attendance / homegames.games) AS avg_attendance
FROM homegames
INNER JOIN parks ON homegames.park = parks.park
INNER JOIN teams ON homegames.team = teams.teamid AND homegames.year = teams.yearid
WHERE homegames.year = 2016 AND homegames.games >= 10
ORDER BY avg_attendance ASC
LIMIT 5;

--Q9

WITH manager_of_year AS
(SELECT playerid, lgid, yearid
FROM awardsmanagers
WHERE awardid = 'TSN Manager of the Year')
SELECT DISTINCT people.namefirst, people.namelast
FROM people
INNER JOIN manager_of_year m1 ON people.playerid = m1.playerid AND m1.lgid = 'NL'
INNER JOIN manager_of_year m2 ON people.playerid = m2.playerid AND m2.lgid = 'AL';

--Q10

WITH hr_stats AS
(SELECT playerid, MAX(hr) AS max_homeruns
FROM batting
GROUP BY playerid
HAVING COUNT(DISTINCT yearid) >= 10)
SELECT people.namefirst, people.namelast, batting.hr AS homerun_2016
FROM batting
INNER JOIN hr_stats ON batting.playerid = hr_stats.playerid AND batting.hr = hr_stats.max_homeruns
INNER JOIN people ON batting.playerid = people.playerid
WHERE batting.yearid = 2016 AND batting.hr >=1;