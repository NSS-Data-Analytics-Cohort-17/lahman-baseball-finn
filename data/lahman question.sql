SELECT *
FROM people


SELECT *
FROM appearances


SELECT *
FROM TEAMS

---Q1

SELECT 
	MIN(yearid) AS first_teams,
	MAX(yearid) AS last_teams
FROM public.teams;




--Q2


SELECT 
	namefirst,
	namelast,
	height
FROM public.people
WHERE height = (SELECT MIN(height) FROM public.people);

	




SELECT people.namefirst,
		people.namelast,
		appearances.g_all AS total_games
FROM public.people
JOIN appearances ON people.playerid = appearances.playerid
WHERE people.namelast = 'Gaedel' AND people.namefirst = 'Eddie';





SELECT 
	people.namefirst,
	people.namelast,
	teams.name AS team_name
FROM people
JOIN appearances ON people.playerid = appearances.playerid
JOIN teams ON appearances.teamid = teams.teamid AND appearances.yearid = teams.yearid
WHERE people.namelast = 'Gaedel' AND people.namefirst = 'Eddie';






--------------combined the above queries


SELECT 
	people.namefirst,
	people.namelast,
	people.height,
	appearances.g_all AS total_games,
	teams.name AS team_name
FROM people
JOIN appearances ON people.playerid = appearances.playerid
JOIN teams ON appearances.teamid = teams.teamid AND appearances.yearid = teams.yearid
WHERE people.height = (SELECT min(height) FROM people);






--Q3

SELECT 
	people.namefirst,
	people.namelast,
	SUM(salaries.salary) AS total_salary
FROM people
JOIN collegeplaying ON people.playerid = collegeplaying.playerid
JOIN schools ON collegeplaying.schoolid = schools.schoolid
JOIN salaries ON people.playerid = salaries.playerid
WHERE  schools.schoolname ILIKE '%Vanderbilt%'
GROUP BY people.playerid, people.namefirst, people.namelast
ORDER BY total_salary DESC;







--Q4

SELECT 
	CASE 
		WHEN pos = 'OF' THEN 'Outfield'
		WHEN pos IN ('SS', '1B,', '2B', '3B') THEN 'Infield'
		WHEN pos IN ('P', 'C') THEN 'Battery'
		END AS position_group,
		SUM(po) AS total_putouts
FROM fielding
WHERE yearid = 2016
GROUP BY position_group
ORDER BY total_putouts DESC;



----Q5


SELECT 
	(yearid / 10) * 10 AS decade,
	ROUND(CAST(SUM(so) AS NUMERIC) / (SUM(g) / 2.0), 2) AS avg_so_per_game,
	ROUND(CAST(SUM(hr) AS NUMERIC) / (SUM(g) / 2.0), 2) AS avg_hr_per_game
FROM teams
WHERE yearid >= 1920
GROUP BY decade
ORDER BY decade;


---Q6


SELECT 
    p.namefirst, 
    p.namelast, 
    ROUND(CAST(SUM(b.sb) AS NUMERIC) / (SUM(b.sb) + SUM(b.cs)) * 100, 2) AS success_percentage,
    SUM(b.sb) AS stolen_bases,
    SUM(b.cs) AS caught_stealing
FROM public.people p
JOIN public.batting b ON p.playerid = b.playerid
WHERE b.yearid = 2016
GROUP BY p.playerid, p.namefirst, p.namelast
HAVING (SUM(b.sb) + SUM(b.cs)) >= 20
ORDER BY success_percentage DESC
LIMIT 1;




---Q7

--------Largest--------
SELECT name, yearid, w 
FROM public.teams 
WHERE yearid BETWEEN 1970 AND 2016 
  AND wswin = 'N' 
ORDER BY w DESC 
LIMIT 1;


-----------Smallest------------

SELECT name, yearid, w 
FROM public.teams 
WHERE yearid BETWEEN 1970 AND 2016 
  AND wswin = 'Y' 
ORDER BY w ASC 
LIMIT 1;



---------Redo-------- Percentage 26.09%


SELECT name, yearid, w 
FROM public.teams 
WHERE yearid BETWEEN 1970 AND 2016 
  AND wswin = 'Y' 
  AND yearid <> 1981
ORDER BY w ASC 
LIMIT 1;



------Percentage---


WITH bestteams AS (
    SELECT yearid
    FROM public.teams
    WHERE yearid BETWEEN 1970 AND 2016
      AND wswin = 'Y'
      AND (yearid, w) IN (
          SELECT yearid, MAX(w)
          FROM public.teams
          GROUP BY yearid
      )
)
SELECT 
    COUNT(*) AS frequency, 
    ROUND(COUNT(*) * 100.0 / 46, 2) AS winpct
FROM bestteams;
	
	
	
--------Q8
SELECT 
    p.park_name, 
    t.name AS team_name, 
    ROUND(CAST(hg.attendance AS NUMERIC) / hg.games, 2) AS avg_attendance
FROM public.homegames hg
JOIN public.parks p ON hg.park = p.park
JOIN public.teams t ON hg.team = t.teamid AND hg.year = t.yearid
WHERE hg.year = 2016 
  AND hg.games >= 10
ORDER BY avg_attendance DESC
LIMIT 5;



SELECT 
    p.park_name, 
    t.name AS team_name, 
    ROUND(CAST(hg.attendance AS NUMERIC) / hg.games, 2) AS avg_attendance
FROM public.homegames hg
JOIN public.parks p ON hg.park = p.park
JOIN public.teams t ON hg.team = t.teamid AND hg.year = t.yearid
WHERE hg.year = 2016 
  AND hg.games >= 10
ORDER BY avg_attendance ASC
LIMIT 5;



-----Q9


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


WITH yearly_batting AS (
    SELECT playerid, yearid, SUM(hr) as total_hr
    FROM public.batting
    GROUP BY playerid, yearid
),
career_stats AS (
    SELECT 
        playerid, 
        MAX(total_hr) as career_high_hr,
        COUNT(DISTINCT yearid) as years_in_league
    FROM yearly_batting
    GROUP BY playerid
)
SELECT 
    p.namefirst, 
    p.namelast, 
    yb.total_hr AS hr_2016
FROM yearly_batting yb
JOIN career_stats cs ON yb.playerid = cs.playerid
JOIN public.people p ON yb.playerid = p.playerid
WHERE yb.yearid = 2016
  AND yb.total_hr > 0
  AND cs.years_in_league >= 10
  AND yb.total_hr = cs.career_high_hr
ORDER BY hr_2016 DESC;


