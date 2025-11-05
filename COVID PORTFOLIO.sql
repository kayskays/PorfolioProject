select location,date,total_cases,new_cases,total_deaths,population
from pp..CovidDeaths order by 1,2


-- looking at total cases vs total deaths
select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as death_percentage 
from pp..CovidDeaths 
where location ='united states' 
order by 1,2 

--total cases vs population 
select location, date, total_cases, population,(total_cases/population)*100 as inffection_percentage  
from pp..CovidDeaths 
where location ='turkey' 
order by 1,2
use pp;
--countries with infection rate 
select location, population, MAX(total_cases) as highest_infection_count,max(total_cases/population)*100 as infection_percentage  
from pp..CovidDeaths  
group by location,population
order by infection_percentage desc

--break things down by continent  
select location , max(cast(total_deaths as int ) ) as total_death_count
from pp..CovidDeaths
where continent is null
group by  location
order by total_death_count desc


select * from CovidDeaths

--GLOBAL NUMBERS 
select  date,  max(total_deaths) as max_of_total_deaths --(total_deaths/total_cases)*100 as death_percentage 
from pp..CovidDeaths 
where continent is not null
group by date
order by 1,2 

select location, max(total_deaths) as max_of_total_deaths
from CovidDeaths
--where location ='africa'
group by location
order by max_of_total_deaths
use pp


--
select  sum( new_cases )as total_cases ,sum( cast(new_deaths as int )) as total_deaths,(sum( cast(new_deaths as int )) /sum( new_cases ))*100 as death_percentage
from CovidDeaths
where continent is not null 
order by 1,2

--join 

--total population vs total vaccinations () temp table  // CTE \\ 

with popvsVac (location,continent,date,population,new_vaccination,rollingpepolevaccsinated)
as
(
select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
sum(convert (int,vac.new_vaccinations)) over (partition by dea.location order by dea.location ,dea.date)
as rollingpepolevaccsinated
from CovidDeaths dea
join CovidVaccinations vac
on dea.location=vac.location 
and  dea.date=vac.date
where dea.continent is not null
)
 


--tem table 
drop table if exists #percentvaccinationpupolation

create table #percentvaccinationpupolation(
continent nvarchar(55),
location nvarchar(55),
date datetime, 
population numeric,
new_vaccination numeric,
rollingpepolevaccsinated numeric
)


insert into #percentvaccinationpupolation
select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
sum(convert (int,vac.new_vaccinations)) over (partition by dea.location order by dea.location ,dea.date)
as rollingpepolevaccsinated
from CovidDeaths dea
join CovidVaccinations vac
on dea.location=vac.location 
and  dea.date=vac.date
--where dea.continent is not null

select * ,(rollingpepolevaccsinated/population)*100 as vaccitation_percentage
from #percentvaccinationpupolation




--vaccination 
select d.location,sum(d.total_cases) as total_cases ,sum(cast(v.total_tests as float )) as total_tests
from CovidDeaths d
join CovidVaccinations v
on v.location=d.location and v.date=d.date
group by d.location 
order by d.location
 


 --creating view for storing data laer for data visuilasation

 create view   percentvaccinationpupolation  as
 select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
sum(convert (int,vac.new_vaccinations)) over (partition by dea.location order by dea.location ,dea.date)
as rollingpepolevaccsinated
from CovidDeaths dea
join CovidVaccinations vac
on dea.location=vac.location 
and  dea.date=vac.date
where dea.continent is not null
--order by 1,2
select * from percentvaccinationpupolation