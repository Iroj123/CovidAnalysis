select * from CovidAnalysis ..CovidDeaths$
where continent is not null
order by 3,4

--select * from CovidAnalysis ..CovidVaccinations$
--order by 3,4


select location, date, total_cases, total_deaths, population
from CovidAnalysis ..CovidDeaths$
order by 1,2

--looking at total cases vs total deaths
select location, date,total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from CovidAnalysis ..CovidDeaths$
where location like '%nepal%'
order by 1,2

--looking at total cases vs population
select location, date,total_cases, population, (total_cases/population)*100 as CovidPopulation
from CovidAnalysis ..CovidDeaths$
where location like '%nepal%'
order by 1,2

--looking at countries with hghest infection rate compare to population
select location, population, max(total_cases) as HighestInfectionCount, max(total_cases/population)*100 as HIghestpopulationInfected
from CovidAnalysis ..CovidDeaths$
--where location like '%nepal%'
Group by location,population
order by HIghestpopulationInfected desc

-- showing countries with highest death count per population
select location, max(cast(total_deaths as int)) as TotalDeathCount
from CovidAnalysis ..CovidDeaths$
where continent is not null
--where location like '%nepal%'
Group by location
order by TotalDeathCount desc

--showing the continents with highest deathcount
select continent, max(cast(total_deaths as int)) as TotalDeathCount
from CovidAnalysis ..CovidDeaths$
where continent is not null
--where location like '%nepal%'
Group by continent
order by TotalDeathCount desc


--global numbers
select sum(new_cases) as total_cases,sum(cast(new_deaths as int))as total_deaths,(sum(cast(new_deaths as int))/sum(new_cases))*100 as DeathPercentage 
from CovidAnalysis ..CovidDeaths$
--where location like '%nepal%'
where continent is  not null

order by 1,2

-- loking at total population vs vaccination
--use CTE
with PopvsVac(Continent, Location,Date ,Population,New_vaccinations,RollingPeopleVaccinated)
as
(
select dea.continent, dea.location,dea.date, dea.population,vac.new_vaccinations,
sum(cast(vac.new_vaccinations as int )) over(partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated

from CovidAnalysis ..CovidDeaths$ dea
join  CovidAnalysis ..CovidVaccinations$ vac
 on dea.location=vac.location
 and dea.date=vac.date
 where dea.continent is not null
--order by 2,3
)
select *,(RollingPeopleVaccinated/Population)*100
from PopvsVac

--use Temp Table
drop table if exists #PercentPopulationVaccinated
create table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)
insert into #PercentPopulationVaccinated
select dea.continent, dea.location,dea.date, dea.population,vac.new_vaccinations,
sum(cast(vac.new_vaccinations as int )) over(partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated

from CovidAnalysis ..CovidDeaths$ dea
join  CovidAnalysis ..CovidVaccinations$ vac
 on dea.location=vac.location
 and dea.date=vac.date
 where dea.continent is not null
--order by 2,3
select *,(RollingPeopleVaccinated/Population)*100
from #PercentPopulationVaccinated

--creating view to store data for later visualiation
DROP VIEW IF EXISTS dbo.PercentPopulationVAccinated;

CREATE VIEW dbo.PercentPopulationVaccinated AS
SELECT dea.continent, 
       dea.location,
       dea.date, 
       dea.population,
       vac.new_vaccinations,
       SUM(CAST(vac.new_vaccinations AS int)) 
           OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated,
       (CAST(SUM(CAST(vac.new_vaccinations AS int)) 
           OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS float) / dea.population) * 100 
           AS PercentVaccinated
FROM CovidAnalysis..CovidDeaths$ dea
JOIN CovidAnalysis..CovidVaccinations$ vac
     ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

SELECT name, type_desc 
FROM sys.objects 
WHERE name LIKE 'PercentPopulationVaccinated';



