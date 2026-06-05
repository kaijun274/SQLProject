SELECT COUNT(*) FROM project.covid_deaths;
SELECT COUNT(*) FROM project.covid_vaccine;


-- Show likelihood of dying if contract with covid in a country
SELECT location, date, total_cases, total_deaths, (total_deaths /total_cases)*100 as DeathPercentage                                             
FROM project.covid_deaths
WHERE location LIKE '%malaysia%'
ORDER BY 1, STR_TO_DATE(date, '%d/%m/%Y')


-- Show percentage of population that got covid in a country
SELECT location, date, total_cases, population, (total_cases /population)*100 as InfectionRate                                             
FROM project.covid_deaths
WHERE location LIKE '%malaysia%'
ORDER BY 1, STR_TO_DATE(date, '%d/%m/%Y')


-- Look at contries with highest infection rate 
SELECT location, MAX(total_cases) as TotalInfectionCount, population, MAX((total_cases /population))*100 as InfectionRate                                            
FROM project.covid_deaths
GROUP BY location, population
ORDER BY InfectionRate DESC


-- Show countries with highest death count
SELECT location, MAX(total_deaths) as TotalDeathCount
FROM project.covid_deaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY TotalDeathCount DESC


-- Show continent with the highest death count
SELECT continent, MAX(total_deaths) as TotalDeathCount
FROM project.covid_deaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC


-- Death percentage around the globe over time
SELECT date, SUM(new_cases) as total_cases, SUM(new_deaths) as total_deaths, (SUM(new_deaths) / SUM(new_cases)) * 100 as DeathPercentage
FROM project.covid_deaths
WHERE continent IS NOT NULL
GROUP BY date
ORDER BY STR_TO_DATE(date, '%d/%m/%Y')



-- Calculated vaccinated percentage over time using CTE
WITH PopvsVac AS
(
    SELECT 
    dea.continent, 
    dea.location, 
    dea.date, 
    dea.population,
    vac.new_vaccinations, 
    SUM(CAST(IFNULL(vac.new_vaccinations, 0) AS SIGNED)) OVER (
        PARTITION BY dea.location 
        ORDER BY dea.location, STR_TO_DATE(dea.date, '%d/%m/%Y')
    ) AS RollingVaccinated
    FROM project.covid_deaths dea
        JOIN project.covid_vaccine vac
            ON dea.location = vac.location
            AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
    ORDER BY 2, STR_TO_DATE(dea.date, '%d/%m/%Y')
)
SELECT *, (RollingVaccinated/Population)*100 AS VaccinatedPercentage
FROM PopvsVac;



-- Calculated vaccinated percentage over time using temporary table
DROP  TEMPORARY TABLE IF EXISTS PercentVaccinated;
CREATE TEMPORARY TABLE PercentVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingVaccinated numeric
);
INSERT INTO PercentVaccinated
SELECT 
    dea.continent, 
    dea.location, 
    STR_TO_DATE(dea.date, '%d/%m/%Y'),
    dea.population,
    vac.new_vaccinations, 
    SUM(CAST(IFNULL(vac.new_vaccinations, 0) AS SIGNED)) OVER (
        PARTITION BY dea.location 
        ORDER BY dea.location, STR_TO_DATE(dea.date, '%d/%m/%Y')
    ) AS RollingVaccinated
FROM project.covid_deaths dea
    JOIN project.covid_vaccine vac
        ON dea.location = vac.location
        AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
ORDER BY 2, STR_TO_DATE(dea.date, '%d/%m/%Y');

SELECT *, (RollingVaccinated/Population)*100 AS VaccinatedPercentage
FROM PercentVaccinated;


CREATE VIEW PercentVaccinated AS
SELECT 
    dea.continent, 
    dea.location, 
    STR_TO_DATE(dea.date, '%d/%m/%Y'),
    dea.population,
    vac.new_vaccinations, 
    SUM(CAST(IFNULL(vac.new_vaccinations, 0) AS SIGNED)) OVER (
        PARTITION BY dea.location 
        ORDER BY dea.location, STR_TO_DATE(dea.date, '%d/%m/%Y')
    ) AS RollingVaccinated
FROM project.covid_deaths dea
    JOIN project.covid_vaccine vac
        ON dea.location = vac.location
        AND dea.date = vac.date
WHERE dea.continent IS NOT NULL



