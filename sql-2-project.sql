use airports_db;

## Problem Statement 1 : Analysis an seasonal trends in travel
-- Find out least and most count of flights across multiple year. 

select * from airports_dataset limit 5;

with year_cte as 
(
select 
Origin_airport,
Destination_airport,
year(Fly_date) as fly_year,
count(Flights) as total_flights
from airports_dataset
group by Fly_date,
Origin_airport,
Destination_airport
)
select Origin_airport,Destination_airport,fly_year,total_flights
from year_cte
order by total_flights desc;

## Problem Statement 2 : Trending route
-- consistent growth
-- groth in percentage

-- Q.  find out year to year growth(flight)
-- Flight summary (count)
-- Flight growth(lag)
-- growth rate
-- Final result

with flight_summary as 
(
select 
Origin_airport,
Destination_airport,
year(Fly_date) as fly_year,
count(Flights) as total_flights
from airports_dataset
group by 
Fly_date,
Origin_airport,
Destination_airport
),
flight_growth as 
(
select Origin_airport,Destination_airport,fly_year,total_flights,
lag(total_flights) over(partition by Origin_airport,Destination_airport order by fly_year)
as prvious_year_flights
from flight_summary
order by total_flights desc
),

growth_rate as 
(
select Origin_airport,Destination_airport,fly_year,total_flights,
case 
    when prvious_year_flights is not null and total_flights>0 then
    ((total_flights-prvious_year_flights)*100.0/prvious_year_flights)
    else null
    end as growth_rate,
case 
    when prvious_year_flights is not null and total_flights>prvious_year_flights then
     1
    else 0
    end as growth_indicator
    
    from flight_growth
)
select  Origin_airport,Destination_airport,
min(growth_rate) as min_growth_rate,
max(growth_rate) as max_growth_rate
from growth_rate
where growth_indicator=1
group by Origin_airport,Destination_airport
having min(growth_indicator)=1
order by  Origin_airport,Destination_airport;

## Problem Statement 3 :
-- 1. passengers to seats good ratio
-- 2. based on total no. of flights
select * from airports_dataset limit 5;


WITH Utilization_Ratio AS (
    -- Step 1: Calculate the passenger-to-seats ratio for each flight
    SELECT 
        Origin_airport, 
        SUM(Passengers) AS Total_Passengers, 
        SUM(Seats) AS Total_Seats, 
        COUNT(Flights) AS Total_Flights,
        SUM(Passengers) * 1.0 / SUM(Seats) AS Passenger_Seat_Ratio
    FROM 
        airports_dataset
    GROUP BY 
        Origin_airport
),

Weighted_Utilization AS (
    -- Step 2: Calculate the weighted utilization by flights for each origin airport
    SELECT 
        Origin_airport, 
        Total_Passengers, 
        Total_Seats, 
        Total_Flights,
        Passenger_Seat_Ratio, 
        -- Weight the passenger-to-seat ratio by the total number of flights
        (Passenger_Seat_Ratio * Total_Flights) / SUM(Total_Flights) OVER () AS Weighted_Utilization
    FROM 
        Utilization_Ratio
)

-- Step 3: Select the top 3 airports by weighted utilization
SELECT 
    Origin_airport, 
    Total_Passengers, 
    Total_Seats, 
    Total_Flights, 
    Weighted_Utilization
FROM 
    Weighted_Utilization
ORDER BY 
    Weighted_Utilization DESC
limit 3;


## Problem Statement 4 : find out seasonal(month) travel patterns on specific city. 

-- kis seasonal(month) me kis city se jyda passengers tyravel kr rahe hai,flight fly krti hai ----

select Origin_city,
year(fly_date) as year_fly_date,
month(fly_date) as month_fly_date, 
sum(passengers) as total_passengers,
count(flights) as total_flights
from airports_dataset
group by origin_city,year_fly_date,month_fly_date;

-- peak(max) passengers per city --------------------

with month_passengers as 
(
select Origin_city,
year(fly_date) as year_fly_date,
month(fly_date) as month_fly_date, 
sum(passengers) as total_passengers,
count(flights) as total_flights
from airports_dataset
group by origin_city,year_fly_date,month_fly_date
)
select Origin_city, 
max(total_passengers) as peak_passengers
from month_passengers
group by Origin_city;


## Problem Statement 5 : Find out routes  which demand reduced
-- pin point ------

-- Identify routes that have experianced lagest decline in passenger year over year.----

-- yearly_passenger count ---
-- yearly_decline with the help of yearly_passenger count self join
--  % 

-- yearly_passenger count ---
with yearly_passenger_count as 
(
select Origin_airport,Destination_airport,
year(fly_date) as year_fly_date,
sum(passengers) as total_passengers
from airports_dataset
group by Origin_airport,Destination_airport,year(fly_date)
),
-- yearly_passenger count ---
yearly_decline as
(
select
y1.Origin_airport,
y1.Destination_airport,
y1.year_fly_date as year1,
y1.total_passengers as total_passengers1,
y2.year_fly_date as year2,
y2.total_passengers as total_passengers2,
((y2.total_passengers - y1.total_passengers)/nullif(y1.total_passengers,0))*100 as perc_change
from yearly_passenger_count y1
join yearly_passenger_count y2
on y1.Origin_airport =y2.Origin_airport
and y1.Destination_airport=y2.Destination_airport
and y1.year_fly_date=y2.year_fly_date+1
)
select Origin_airport,Destination_airport,year1,total_passengers1,year2,total_passengers2,perc_change
from yearly_decline
where perc_change < 0            -- only decline routes
order by perc_change ;

## Problem Statement 6 : Highlight underperforming routes. (atleast 10 flights  -- seat utilization < 50%)
-- flight are fly but seats are not proper use -----------

-- flights statistics ---- total_flights,total_passengers,total_seats
-- calculate avg.seat utilization  ------ p/s
-- avg.seat utilization change into %
-- total_flights > 10 and seat_utilization < 50%

with flights_stats as 
(
select Origin_airport,Destination_airport,
count(flights) as total_flights,
sum(passengers) as total_passengers,
sum(seats) as total_seats,
(sum(passengers)/nullif(sum(seats),0)) avg_seat_utilization
from airports_dataset
group by Origin_airport,Destination_airport
)

select Origin_airport,Destination_airport,total_flights,total_passengers,total_seats,
round((avg_seat_utilization*100),2) as avg_seat_utilization_percentage
from flights_stats
where total_flights >= 10 and round((avg_seat_utilization*100),2) <50
order by avg_seat_utilization_percentage;

## Problem Statement 7: Longest avg distance route

select Origin_airport,Destination_airport,
avg(distance) as avg_distance
from airports_dataset
group by Origin_airport,Destination_airport
order by avg_distance desc;


##  Problem Statement 7 : Top 5 busy route
-- find out route-distance
-- weighted routes ----weighted distance = total_flights * total_distance
-- filter ------

-- find out route-distance ----
with route_distance as 
(
select 
Origin_airport,
Destination_airport,
sum(distance) as total_distance,
sum(Flights) as total_flights
from airports_dataset
group by
Origin_airport,
Destination_airport
),
-- weighted distance = total_flights * total_distance --------
weighted_route as 
(
select 
Origin_airport,
Destination_airport,total_distance,total_flights,
(total_distance*total_flights) as weighted_distance
from route_distance
)
select Origin_airport,
Destination_airport,total_distance,total_flights,weighted_distance
from weighted_route
order by weighted_distance desc 
limit 5;




