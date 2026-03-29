select *
from corona_cases.covid_deaths
order by 3,4;

select *
from corona_cases.covid_vaccinations
where continent is not null
order by 3,4;

select location, date, total_cases, new_cases, total_deaths, population
from corona_cases.covid_deaths
where continent is not null
order by 1,2;

select location, date, total_cases, population, (total_cases/population)*100 as Case_percentage
from corona_cases.covid_deaths
where continent is not null
-- where location like 'Pakistan'
order by 1,2;

SELECT 
    location, 
    STR_TO_DATE(date, '%m/%d/%Y') AS formatted_date, -- Converts text to SQL Date
    total_cases
FROM corona_cases.covid_deaths
where continent is not null
ORDER BY location, formatted_date ASC;
SELECT * FROM covid_deaths 
ORDER BY total_cases DESC 
LIMIT 10;

UPDATE covid_deaths 
SET date = STR_TO_DATE(date, '%m/%d/%Y');

select location, population, max(total_cases) as highest_infection_count, max((total_cases/population))*100 as percentage_infected_population
from corona_cases.covid_deaths
where continent is not null
-- where location like 'Pakistan'
group by population, location
order by percentage_infected_population desc;

select location, max(total_deaths) as total_death_count 
from corona_cases.covid_deaths
-- where location like 'Pakistan'
where continent is not null
group by location
order by total_death_count desc
;

select continent, max(total_deaths) as total_death_count 
from corona_cases.covid_deaths
-- where location like 'Pakistan'
where continent is not null
group by continent
order by total_death_count desc
;

select sum(new_deaths) as total_cases, sum(new_cases) as total_deaths, sum(new_deaths)/sum(new_cases)*100 as global_death_percentage  -- , (total_cases/population)*100 as Case_percentage
from corona_cases.covid_deaths
where continent is not null
group by date
-- where location like 'Pakistan'
order by 1,2;

select *
from corona_cases.covid_deaths dea
join corona_cases.covid_vaccinations vacc
     on dea.location = vacc.location
     and dea.date = vacc.date;
     
select dea.continent, dea.location, dea.date, dea.population, vacc.new_vaccinations
 , sum(vacc.new_vaccinations) over (partition by dea.location order by dea.location , dea.date) as rolling_vaccination
from corona_cases.covid_deaths dea
join corona_cases.covid_vaccinations vacc
     on dea.location = vacc.location
     and dea.date = vacc.date
    -- where dea.continent is not null
     order by 2,3;
     
	with PopvsVacc (continent, population, location, date, new_vaccinations, rolling_vaccination)
    as
    (
    select dea.continent, dea.location, dea.date, dea.population, vacc.new_vaccinations
 , sum(vacc.new_vaccinations) over (partition by dea.location order by dea.location , dea.date) as rolling_vaccination
from corona_cases.covid_deaths dea
join corona_cases.covid_vaccinations vacc
     on dea.location = vacc.location
     and dea.date = vacc.date
    where dea.continent is not null
     -- order by 2,3
	
)
SELECT *, (rolling_vaccination / population) * 100 AS percent_vaccinated
FROM PopvsVacc;

DROP TEMPORARY TABLE IF EXISTS percentpopulationvaccinated;

-- 2. Create the table with flexible data types
CREATE TEMPORARY TABLE percentpopulationvaccinated (
    continent VARCHAR(255),
    location VARCHAR(255),
    date TEXT,           -- We use TEXT first to avoid date-format errors
    population BIGINT,
    new_vaccinations BIGINT,
    rolling_vaccination DOUBLE
);

-- 3. Insert the data
INSERT INTO percentpopulationvaccinated
SELECT 
    dea.continent, 
    dea.location, 
    dea.date, 
    dea.population, 
    vacc.new_vaccinations,
    SUM(vacc.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS rolling_vaccination
FROM corona_cases.covid_deaths dea
JOIN corona_cases.covid_vaccinations vacc
     ON dea.location = vacc.location
     AND dea.date = vacc.date
WHERE dea.continent IS NOT NULL;

-- 4. View the results with the calculation
SELECT *, (rolling_vaccination / population) * 100 AS percent_vaccinated
FROM percentpopulationvaccinated;

create view percent_vaccinated as

select dea.continent, dea.location, dea.date, dea.population, vacc.new_vaccinations 
 , sum(vacc.new_vaccinations) over (partition by dea.location order by dea.location , dea.date) as rolling_vaccination
from corona_cases.covid_deaths dea
join corona_cases.covid_vaccinations vacc
     on dea.location = vacc.location
     and dea.date = vacc.date
    where dea.continent is not null
    order by 2,3;
    
select *
    from percent_vaccinated;
