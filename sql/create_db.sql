# Create Database
CREATE DATABASE IF NOT EXISTS world_layoffs;

USE world_layoffs;

# Create Raw Data Table
CREATE TABLE IF NOT EXISTS layoffs (
    company VARCHAR(255),
    location VARCHAR(255),
    industry VARCHAR(255),
    total_laid_off INT,
    percentage_laid_off DECIMAL(5,4),
    `date` VARCHAR(50),
    stage VARCHAR(100),
    country VARCHAR(255),
    funds_raised_millions DECIMAL(15,2)
);

# Verify Table Structure
DESCRIBE layoffs_raw;
# Verify DB Tables
SHOW TABLES;

# Initial Data Validation
SELECT COUNT(*) AS total_records
FROM layoffs_raw;

SELECT *
FROM layoffs_raw
LIMIT 10;

SELECT DISTINCT `date`
FROM layoffs_raw
LIMIT 10;