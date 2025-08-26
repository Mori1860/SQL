SELECT TOP (1000) [show_id]
      ,[type]
      ,[title]
      ,[director]
      ,[cast]
      ,[country]
      ,[date_added]
      ,[release_year]
      ,[rating]
      ,[duration]
      ,[listed_in]
      ,[description]
  FROM [PortfolioProject].[dbo].[netflixTitles]

SELECT * from netflixTitles

-- 
SELECT DISTINCT type
from netflixTitles


-- 1. Count the number of Movies vs TV Shows
SELECT type, COUNT(*) as Count_type
FROM netflixTitles
GROUP by type

-- Count the number of Movies & TV Shows vs release year
SELECT release_year, type, COUNT(type) Count_type
FROM netflixTitles
group by release_year, type
order by release_year


-- 2. Find the most common rating for movies and TV shows
SELECT * from netflixTitles

-- using window function
SELECT type, rating, count_rate, rank
FROM (
    SELECT type, rating, count(rating) count_rate
      , RANK() OVER(partition by type order by count(rating) desc) rank
    FROM netflixTitles
    GROUP BY type, rating
) ranked_data  -- we need to save 
WHERE rank <= 2 

-- using CTE
with RateRank as 
(
SELECT type, rating, count(rating) count_rate
, RANK() OVER(partition by type order by count(rating) desc) rank
FROM netflixTitles
GROUP BY type, rating
)
SELECT type, rating, count_rate, rank
FROM RateRank
WHERE rank < 2


-- 3. List all movies released in a specific year (e.g., 2020)

SELECT type, title , release_year
from netflixTitles
where release_year = '2020' and type = 'Movie'


-- 4. Find the top 5 countries with the most content on Netflix
SELECT * from netflixTitles

WITH CountryData AS (
    SELECT
        CASE 
            WHEN CHARINDEX(',', country) > 0 
            THEN SUBSTRING(country, 1, CHARINDEX(',', country) - 1)
            ELSE country
        END AS primary_country,
        COUNT(show_id) AS content_count
    FROM netflixTitles
    WHERE country IS NOT NULL
    GROUP BY 
        CASE 
            WHEN CHARINDEX(',', country) > 0 
            THEN SUBSTRING(country, 1, CHARINDEX(',', country) - 1)
            ELSE country
        END
)
SELECT TOP 5
    primary_country,
    content_count
FROM CountryData
ORDER BY content_count DESC;


-- 5. Identify the longest movie
SELECT * from netflixTitles

SELECT *
from netflixTitles
WHERE 
  type = 'Movie'
  And
  duration = (select MAX(duration) FROM netflixTitles)

 
-- 6. Find content added in the last 5 years
SELECT * from netflixTitles

SELECT title, CONVERT(date, date_added ) Date
FROM netflixTitles
WHERE release_year > '2016'
AND date_added is not null
ORDER by date_added


-- 7. Find all the movies/TV shows by director 'Suhas Kadav'!
SELECT type, director, title
FROM netflixTitles 
WHERE director like '%Suhas%'
GROUP by type, director


-- 8. List all TV shows with more than 5 seasons
SELECT *
FROM netflixTitles
WHERE type = 'TV Show'
AND
duration > '5 season'

-- OR using substring 
SELECT *, 
  SUBSTRING(duration, 1, CHARINDEX(' ', duration)-1) duraa
from netflixTitles
WHERE type = 'TV Show'
AND
duration > '5'
ORDER by duraa DESC


-- 9. Count the number of content items in each genre
SELECT * from netflixTitles

-- using PARSENAME
with Genre_table (show_id, Title, Listed_In, Counted_Genre, Genre) as 
(
SELECT 
  show_id,
  title, 
  listed_in,
  COUNT(listed_in) counted_genre,
  case 
      when
      CHARINDEX(',', listed_in) > 0 then
      trim(PARSENAME(REPLACE(listed_in, ',', '.'), 1 ))
      when
      CHARINDEX(',' , listed_in) = 2 then
      trim(PARSENAME( REPLACE(listed_in,',' , '.' ) , 2))
      when
      CHARINDEX(',' , listed_in) = 3 then
      trim(PARSENAME( REPLACE(listed_in, ',' , '.') ,3))
      when 
      CHARINDEX(',' , listed_in) = 4 then
      trim(PARSENAME(REPLACE(listed_in, ',', '.'), 4) )
      else listed_in
  end as Genre
FROM netflixTitles 
GROUP BY show_id, title, listed_in,
  case 
    when
      CHARINDEX(',', listed_in) > 0 then
      trim(PARSENAME(REPLACE(listed_in, ',', '.'), 1 ))
      when
      CHARINDEX(',' , listed_in) = 2 then
      trim(PARSENAME( REPLACE(listed_in,',' , '.' ) , 2))
      when
      CHARINDEX(',' , listed_in) = 3 then
      trim(PARSENAME( REPLACE(listed_in, ',' , '.') ,3))
      when 
      CHARINDEX(',' , listed_in) = 4 then
      trim(PARSENAME(REPLACE(listed_in, ',', '.'), 4) )
      else listed_in
  end
--WHERE Genre is not null
)
SELECT  Genre , COUNT(Genre) Agg_Genre
FROM Genre_table
group by Genre 
--WHERE Genre is not null
ORDER BY Agg_Genre DESC

-- using STRING_SPLIT
WITH SplitGenres AS (
    SELECT 
        show_id,
        title,
        TRIM(value) AS single_genre
    FROM netflixTitles
    CROSS APPLY STRING_SPLIT(listed_in, ',')
    WHERE listed_in IS NOT NULL
)
SELECT 
    single_genre AS Genre,
    COUNT(*) AS Genre_Count
FROM SplitGenres
GROUP BY single_genre
ORDER BY Genre_Count DESC;


-- 10.Find each year and the average numbers of content release in India on netflix. 
SELECT * from netflixTitles

-- return top 5 year with highest avg content release!
WITH SplitCountries AS (
    SELECT 
        release_year,
        title,
        TRIM(value) AS single_country
    FROM netflixTitles
    CROSS APPLY STRING_SPLIT(country, ',')
    WHERE country IS NOT NULL
),
CountryCounts AS (
    SELECT 
        release_year,
        single_country,
        COUNT(title) AS title_count
    FROM SplitCountries
    GROUP BY release_year, single_country
)
SELECT top 5 
    single_country AS one_Country,
    AVG(title_count) AS avg_titles_per_year, release_year
FROM CountryCounts
GROUP BY single_country , release_year
HAVING single_country like '%United States%' 
ORDER BY avg_titles_per_year DESC;



-- 11. List all movies that are documentaries
SELECT * from netflixTitles

SELECT 
    show_id,
    type,
    title,
    country,
    listed_in
FROM netflixTitles
WHERE listed_in LIKE '%Documentaries%'


-- 12. Find all content without a director and count NULL amounts vs type
SELECT * from netflixTitles

WITH NULL_director as (
SELECT 
    type,
    country,
    director
FROM netflixTitles
GROUP by type, country, director
)
SELECT type , director, COUNT(*) as Count_director
FROM NULL_director
WHERE director is NULL
GROUP BY type , director


-- 13. Find how many movies actor 'Salman Khan' appeared in last 10 years!
SELECT type, release_year ,COUNT(*)
FROM netflixTitles
WHERE release_year > 2011
And 
cast LIKE '%Salman Khan%'
GROUP by type, release_year


-- 14. Find the top 10 actors who have appeared in the highest number of movies produced in the US.

WITH cast_split as (
    SELECT show_id , TRIM(value) actor_name
    FROM netflixTitles
    cross APPLY string_split(cast , ',')
    WHERE cast is not NULL
    And type = 'Movie'
    And country LIKE '%india%'
) ,
actor_count AS(
    SELECT
       actor_name,
        count(distinct(show_id)) as movie_count
    FROM cast_split
    group by actor_name
)
SELECT top 10
    actor_name,
    movie_count
FROM actor_count
order BY movie_count DESC;


-- 15.
-- Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
-- the description field. Label content containing these keywords as 'Bad' and all other 
-- content as 'Good'. Count how many items fall into each category.
with content_category as(
    SELECT 
        Case 
            when description like '%kill%'  or
            description like '%violence%' then 'Bad Content' 
            else 'Good Content'
        end as content_Categories ,
        Case 
            when description like '%kill%'  then 'Kill'
            when description like '%violence%' then 'Violence' 
            else 'Others'
        end as content_name
    FROM netflixTitles
)
SELECT content_Categories, content_name , COUNT(content_name) count_category
FROM content_category
GROUP BY content_Categories , content_name
ORDER BY count_category desc;

