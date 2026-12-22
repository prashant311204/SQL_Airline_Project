# Airline Data Analysis Using SQL

## Project Overview
This project explores airline traffic data using SQL in a Jupyter Notebook. It analyzes passenger demand, route activity, seat utilization, and travel trends across airports and cities.

## Project Objectives
- Compare passenger totals across origin and destination routes.
- Find busy routes and active origin airports.
- Analyze monthly and yearly flight and passenger trends.
- Calculate seat utilization and identify underperforming routes.
- Examine year-over-year flight growth and passenger declines.
- Compare route distances.

## Tools and Technologies
- SQL (MySQL)
- Jupyter Notebook

## Repository Contents
- `sql- project (airports_dataset).sql` — airline dataset analysis queries
- `sql-2-project.sql` — route, utilization, and travel trend queries
- `README.md` — project overview and instructions

## Dataset
The analysis uses an airline dataset with fields such as origin airport, destination airport, origin city, flight date, flights, passengers, seats, and distance.

The notebook expects the data to be available in a MySQL database named `airports_db`, in a table named `airports_dataset`. The dataset itself is not included in this repository.

## How to Run

1. Open either SQL file in MySQL Workbench or another MySQL client.
2. Make sure the `airports_dataset` table is available in the `airports_db` database.
3. Run the queries to explore airline routes, passenger traffic, seat utilization, and travel trends.

## SQL Concepts Used
- Aggregate functions and `GROUP BY`
- Common table expressions (CTEs)
- Window functions such as `LAG()`
- Date functions
- Conditional logic and null handling
