create database airports_db;
use airports_db;
select * from airports_dataset limit 5;

## Problem Statement 1 : The objective is to calculate the total number of passengers for each pair of origin and destination airports..

select  Origin_airport,Destination_airport,sum(Passengers) as total_Passengers
from airports_dataset
group by Origin_airport,Destination_airport
order by total_Passengers desc;

## Problem Statement 2 : The objective is to determine must frequent route.
-- optimizen flight capacity.
-- improving operational efficiency.

-- seats unoccupied -----

select *,(seats - passengers) as seats_unoccupied 
from airports_dataset
order by seats_unoccupied  desc;

select *,(seats - passengers) as seats_unoccupied 
from airports_dataset
order by seats_unoccupied  asc;

-- ---- avg seats --------

select Origin_airport,Destination_airport,avg(seats) as avg_seats
from airports_dataset
group by Origin_airport,Destination_airport
order by avg_seats desc;

-- seat utilization ----------- (passengers/ seats)

select Origin_airport,Destination_airport,
((passengers)/ (seats)) * 100 as _seats_occunacy_percentage
from airports_dataset
order by _seats_occunacy_percentage desc;


-- calculate avg seat utilization for each flight. 

-- Method 1 -----
with seat_utilization as (
select 
Origin_airport,Destination_airport,
((passengers)/ (seats))* 100  as seats_occunacy_percentage
from airports_dataset
)
select Origin_airport,Destination_airport,
concat(round(avg(seats_occunacy_percentage),2),'%')  as avg_seat_utilization_percantage
from seat_utilization
group by Origin_airport,Destination_airport
order by avg_seat_utilization_percantage desc;

-- Method 2 ----
select Origin_airport,Destination_airport,
concat
(
round((avg(cast(passengers as float)/ nullif(seats,0)) * 100),2),
'%'
) as _seats_occunacy_percentage  # nullif(seats,0)) seat ka value null rahega to uske jagah par 0 se divide krega.
from airports_dataset
group by Origin_airport,Destination_airport
order by _seats_occunacy_percentage  desc;


## Problem Statement 3 :find the activity level at various origin city. 
-- ek jagah se kitne flight jaa raha hai.
-- kitne Passengers jaa rahe hai
select * from airports_dataset limit 2;

select origin_city,
count(flights) as count_flights,
sum(Passengers) as total_Passengers 
from airports_dataset
group by origin_city 
order by  total_Passengers desc;

## Problem Statement 4 : Most active airport
-- kis origin_airport se jada flights jaa raha hai -----------

select 
origin_airport,
count(flights) as count_flights
from airports_dataset
group by origin_airport 
order by count_flights  desc;

## Problem Statement 5 : find out the seasonal trends
-- kon se months me log jada fligh kr rahe hai
-- kon sa season me log jada fligh kr rahe hai
select * from airports_dataset limit 5;
--  No of flights
--  No of passengers

--  Only_fly_month ------------

select month(Fly_date) as fly_month
from airports_dataset
group by Fly_date;

-- kis month me kitna flight udha hai -------------

with month_cte as 
(
select 
Origin_airport,
Destination_airport,
month(Fly_date) as fly_month,
count(Flights) as count_Flights
from airports_dataset
group by Fly_date,
Origin_airport,
Destination_airport
)
select Origin_airport,Destination_airport,fly_month,count_Flights
from month_cte
order by count_Flights desc;


-- MDW Origin_airport se kitna flight udha hai har month---------------------

with month_cte as 
(
select 
Origin_airport,
Destination_airport,
month(Fly_date) as fly_month,
count(Flights) as count_Flights
from airports_dataset
group by Fly_date,
Origin_airport,
Destination_airport
)
select Origin_airport,Destination_airport,fly_month,count_Flights
from month_cte
where Origin_airport = 'MDW'
order by count_Flights desc
;


-- kis year, month me kitna passengers travel kar rahe hai -------------

with year_month_cte as 
(
select 
Origin_airport,
Destination_airport,
year(Fly_date) as fly_year,
month(Fly_date) as fly_month,
sum(passengers) as total_passengers
from airports_dataset
group by Fly_date,
Origin_airport,
Destination_airport
)
select Origin_airport,Destination_airport,fly_year,fly_month,total_passengers
from year_month_cte
order by total_passengers desc;

select * from airports_dataset limit 5;

# Problem Statement 5 :
-- koi ek city se kitne passengers travel kar rahe hai,kitne flights status

with cte as 
(
select 
Origin_airport,
Destination_airport,
Origin_city,
sum(passengers) as total_passengers,
count(Flights) as count_Flights
from airports_dataset
group by Origin_city,
passengers,
Origin_airport,
Destination_airport
)
select Origin_airport,Destination_airport,Origin_city,total_passengers,count_Flights
from cte
where Origin_city= 'Chicago, IL'
order by total_passengers desc
;

## Problem Statement 6:  Max extensive travel connection

-- Flight which travel max distance--------


select Origin_airport,Destination_airport,Origin_city,
max(distance) as max_dist_travel
from airports_dataset
group by Origin_airport,Destination_airport,Origin_city
order by max_dist_travel desc;














