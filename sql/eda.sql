-- Exploratory Analysis

USE world_layoffs;

# What is the total number of reported layoffs?
SELECT SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2;

# What is the highest number of employees laid off in a single record (top 5)
SELECT company, MAX(total_laid_off) AS highest_layoffs
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC
LIMIT 5;

# Average of laid offs
SELECT
    ROUND(AVG(total_laid_off), 2) AS avg_layoffs
FROM layoffs_staging2;

# No. of companies that laid off 100% of their workforce
SELECT
    COUNT(DISTINCT company) AS companies
FROM layoffs_staging2
WHERE percentage_laid_off = 1;

# Which companies
SELECT
    company,
    industry,
    country,
    total_laid_off,
    percentage_laid_off
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;

# How many employees were laid off each year
SELECT year(`date`) as year, SUM(total_laid_off) AS layoffs
FROM layoffs_staging2
WHERE year(`date`) IS NOT NULL
GROUP BY year(`date`)
ORDER BY year;

# How many employees were laid off per month
SELECT DATE_FORMAT(`date`, '%Y-%m') AS year_and_month, SUM(total_laid_off) AS layoffs
FROM layoffs_staging2
WHERE DATE_FORMAT(`date`, '%Y-%m') IS NOT NULL
GROUP BY DATE_FORMAT(`date`, '%Y-%m')
ORDER BY year_and_month;


# Rolling total
WITH Rolling_Total AS (
SELECT DATE_FORMAT(`date`, '%Y-%m') AS year_and_month, SUM(total_laid_off) AS total_off
FROM layoffs_staging2
WHERE DATE_FORMAT(`date`, '%Y-%m') IS NOT NULL
GROUP BY year_and_month
ORDER BY 1 ASC
)
SELECT year_and_month, total_off
, SUM(total_off) OVER(ORDER BY year_and_month) AS total_off
FROM Rolling_Total;
# Double check the rolling total
SELECT SUM(total_laid_off)
FROM layoffs_staging2
WHERE `date` IS NOT NULL;

# How did layoffs change compared with the previous month
WITH monthly_layoffs AS (
	SELECT 
		DATE_FORMAT(`date`, '%Y-%m-01') AS month,
        SUM(total_laid_off) AS total_layoffs
    FROM layoffs_staging2
    WHERE `date` IS NOT NULL
    GROUP BY DATE_FORMAT(`date`, '%Y-%m-01')
)
SELECT 
	month, 
    total_layoffs,
    LAG(total_layoffs) OVER(
		ORDER BY month
	) AS previous_month
FROM monthly_layoffs;

# Which industtry had the highest layoffs
SELECT 
	industry,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
WHERE industry IS NOT NULL
GROUP BY industry
ORDER BY 2 DESC;

# Which industry had the most layoff records
SELECT
    industry,
    COUNT(*) AS layoff_records
FROM layoffs_staging2
WHERE industry IS NOT NULL
GROUP BY industry
ORDER BY layoff_records DESC;

# Avg number of layoffs per record for each industry
SELECT
    industry,
    ROUND(AVG(total_laid_off), 2) AS avg_layoffs
FROM layoffs_staging2
WHERE industry IS NOT NULL
GROUP BY industry
ORDER BY avg_layoffs DESC;

# Which industries experienced the highest average percentage of workforce reductions?
SELECT
    industry,
    ROUND(AVG(percentage_laid_off) * 100, 2) AS avg_layoff_percentage
FROM layoffs_staging2
WHERE percentage_laid_off IS NOT NULL
GROUP BY industry
ORDER BY avg_layoff_percentage DESC;

# Which countries recorded the highest total layoffs
SELECT 
	country, 
    SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
WHERE country IS NOT NULL 
GROUP BY country
ORDER BY total_layoffs DESC
LIMIT 10;

# Which locations recorded the highest layoffs
SELECT 
	country,
    location,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
WHERE country IS NOT NULL AND location IS NOT NULL
GROUP BY country, location
ORDER BY total_layoffs DESC
LIMIT 10;

# What percentage of total reported layoffs came from each country
SELECT 
	country,
    SUM(total_laid_off) AS total_layoffs,
    ROUND(
		SUM(total_laid_off) * 100.0 /
        (SELECT SUM(total_laid_off)
        FROM layoffs_staging2), 2
    ) AS percentage_of_total
FROM layoffs_staging2
GROUP BY country
ORDER BY total_layoffs DESC
LIMIT 10;

# Which 10 companies recorded the highest total layoffs?
SELECT
    company,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
GROUP BY company
ORDER BY total_layoffs DESC
LIMIT 10;

# Which companies recorded layoffs across multiple dates?
SELECT
    company,
    COUNT(*) AS layoff_records,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
GROUP BY company
HAVING COUNT(*) > 1
ORDER BY layoff_records DESC
LIMIT 10;

# Which companies had the highest percentage of workforce reductions
SELECT
    company,
    industry,
    country,
    MAX(percentage_laid_off)
        AS highest_layoff_percentage
FROM layoffs_staging2
WHERE percentage_laid_off IS NOT NULL
GROUP BY company, industry, country
ORDER BY highest_layoff_percentage DESC
LIMIT 15;

# Which companis had the highest total layoffs in each year
WITH yearly_company_layoffs AS (
    SELECT
        YEAR(date) AS year,
        company,
        SUM(total_laid_off) AS total_layoffs
    FROM layoffs_staging2
    WHERE date IS NOT NULL
    GROUP BY YEAR(date), company
),
ranked_companies AS (
    SELECT *,
        DENSE_RANK() OVER(
            PARTITION BY year
            ORDER BY total_layoffs DESC
        ) AS ranking
    FROM yearly_company_layoffs
)
SELECT *
FROM ranked_companies
WHERE ranking <= 5
ORDER BY year, ranking;

# Which funding stages recorded the highest total layoffs
SELECT
    stage,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
GROUP BY stage
ORDER BY total_layoffs DESC;

# Which funding stages have the most affected comapanies
SELECT
    stage,
    COUNT(DISTINCT company) AS affected_companies
FROM layoffs_staging2
GROUP BY stage
ORDER BY affected_companies DESC;

# Average number of layoffs per funding stage
SELECT
    stage,
    ROUND(AVG(total_laid_off), 2) AS avg_layoffs
FROM layoffs_staging2
GROUP BY stage
ORDER BY avg_layoffs DESC;

# How much funding had companies raised before their reported layoffs
SELECT
    stage,
    ROUND(AVG(funds_raised_millions), 2)
        AS avg_funding,
    ROUND(AVG(total_laid_off), 2)
        AS avg_layoffs
FROM layoffs_staging2
WHERE funds_raised_millions IS NOT NULL
GROUP BY stage
ORDER BY avg_funding DESC;

# Layoff severity 
# How many companies laid off of their workforce categorized by percentage
SELECT
    CASE
        WHEN percentage_laid_off < 0.10
            THEN 'Below 10%'
        WHEN percentage_laid_off < 0.50
            THEN '10% - 49%'
        WHEN percentage_laid_off < 1
            THEN '50% - 99%'
        WHEN percentage_laid_off = 1
            THEN '100%'
    END AS layoff_category,
    COUNT(*) AS total_records
FROM layoffs_staging2
WHERE percentage_laid_off IS NOT NULL
GROUP BY layoff_category
ORDER BY 2 DESC;

# Industry trends over time
SELECT
    YEAR(date) AS year,
    industry,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
WHERE date IS NOT NULL
AND industry IS NOT NULL
GROUP BY YEAR(date), industry
ORDER BY year, total_layoffs DESC


