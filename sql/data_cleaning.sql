-- Data Cleaning

-- Remove Duplicates
-- Standardize the Data
-- Check for Null/Blanks
-- Remove any Irrelivant Columns


# Create a duplicate of the table/database you're going to work with
USE world_layoffs;

SELECT * 
FROM layoffs_staging;

CREATE TABLE layoffs_staging
LIKE layoffs; 

INSERT layoffs_staging
SELECT *
FROM layoffs;


SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, 'date') AS row_num	
FROM layoffs_staging;

WITH duplicate_cte AS (
	SELECT *,
	ROW_NUMBER() OVER(
	PARTITION BY company, location, industry, 
    total_laid_off, percentage_laid_off, 'date', stage, country, funds_raised_millions
    ) AS row_num	
	FROM layoffs_staging
) 
SELECT * 
FROM duplicate_cte
WHERE row_num > 1;


CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` bigint DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row-num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


DELETE 
FROM layoffs_staging2
WHERE row_num > 1;

INSERT INTO layoffs_staging2 
SELECT *,
	ROW_NUMBER() OVER(
	PARTITION BY company, location, industry, 
    total_laid_off, percentage_laid_off, 'date', stage, country, funds_raised_millions
    ) AS row_num	
	FROM layoffs_staging
;


-- Standardizing data

# Trim
SELECT company, TRIM(company)
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET company	= TRIM(company);

# Diff name, same purpose
SELECT *
FROM layoffs_staging2;

SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY 1;

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

# Trailing
SELECT DISTINCT country
FROM layoffs_staging2;

SELECT DISTINCT country, TRIM(TRAILING '.' FROM country)
FROM layoffs_staging2
ORDER BY 1;

SELECT stage, company
FROM layoffs_staging2
ORDER BY 1;

# Change format (date)
SELECT `date`, 
str_to_date(`date`, '%m/%d/%Y')
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET `date` = str_to_date(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

SELECT *
FROM layoffs_staging2;

# Null / Blanks

SELECT * 
FROM layoffs_staging2
WHERE industry IS NULL
OR industry = '';

SELECT *
FROM layoffs_staging2
WHERE company LIKE 'Ball%';

SELECT *
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
WHERE (t1.industry is NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;
