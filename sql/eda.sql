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
