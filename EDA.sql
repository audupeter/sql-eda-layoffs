-- Exploaratory Data Analysis 

SELECT *
FROM layoffs_staging2; 

SELECT MAX(total_laid_off), MIN(total_laid_off), MAX(percentage_laid_off), MIN(percentage_laid_off) 
FROM layoffs_staging2;

SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY funds_raised_millions DESC; 

-- total layoffs by company 
SELECT company, SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;

-- date with the higest and lowest layoffs 
SELECT MAX(`date`), MIN(`date`)
FROM layoffs_staging2;

-- Total layoffs by industry 
SELECT industry, SUM(total_laid_off) AS total_layoffs 
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC;

-- Total layoffs by country
SELECT country, SUM(total_laid_off) AS total_layoffs 
FROM layoffs_staging2
GROUP BY country 
ORDER BY 2 DESC;

-- Year with the most layoffs 
SELECT YEAR (`date`) AS 'YEAR', SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
GROUP BY YEAR (`date`)
ORDER BY 2 DESC;

-- How layoffs changes over time (rolling total by month)

SELECT SUBSTRING(`DATE`, 1,7) AS `MONTH`, SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
WHERE SUBSTRING(`DATE`, 1,7) IS NOT NULL
GROUP BY  SUBSTRING(`DATE`, 1,7)
ORDER BY 1 ASC;

WITH Rolling_total AS
(SELECT SUBSTRING(`DATE`, 1,7) AS `MONTH`, SUM(total_laid_off) as total_layoffs
FROM layoffs_staging2
WHERE SUBSTRING(`DATE`, 1,7) IS NOT NULL
GROUP BY  SUBSTRING(`DATE`, 1,7)
ORDER BY 1 ASC
)
SELECT `MONTH`, total_layoffs,
SUM(total_layoffs) OVER(ORDER BY `MONTH`) AS rolling_total
FROM Rolling_total; 

-- Total layoffs by company for each year 
SELECT company, YEAR (`date`) AS `YEAR`, SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
WHERE total_laid_off IS NOT NULL
GROUP BY company, YEAR (`date`)
ORDER BY company ASC;

-- companies with the most layoffs by year

WITH Company_year (company, years, total_laid_off) AS 
(SELECT company, YEAR (`date`) AS `YEAR`, SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
WHERE total_laid_off IS NOT NULL
GROUP BY company, YEAR (`date`)
ORDER BY company ASC
), 
Company_year_rank AS
(SELECT *, DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS `rank`
FROM Company_year
WHERE years IS NOT NULL
)

-- top 5 companies with the most layoffs by year
SELECT *
FROM Company_year_rank
WHERE `rank` <= 5;