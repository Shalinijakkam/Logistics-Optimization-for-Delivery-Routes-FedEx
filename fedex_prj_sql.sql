create database Fedex;

use Fedex;

select * from fedex_orders;

select * from fedex_routes;

select * from fedex_warehouses;

select * from fedex_delivery_agents;

select * from fedex_shipments;

-- Task 1: Data Cleaning & Preparation

-- Task 1.1 : Identify and delete duplicate Order_ID or Shipment_ID records.

select order_id,count(*) from fedex_orders group by order_id having count(*) > 1;

select shipment_id,count(*) from fedex_shipments group by shipment_id having count(*) > 1;

-- Task 1.2 : Replace null or missing Delay_Hours values in the Shipments Table with the average delay for that Route_ID.

UPDATE fedex_shipments s
JOIN (
    SELECT Route_ID, AVG(delay_hours) AS avg_delay
    FROM fedex_shipments
    WHERE delay_hours IS NOT NULL
    GROUP BY Route_ID
) x ON s.Route_ID = x.Route_ID
SET s.delay_hours = x.avg_delay WHERE s.delay_hours IS NULL;

select * from fedex_shipments where delay_hours is null;

-- Task 1.3 : Convert all date columns (Order_Date, Pickup_Date, Delivery_Date) into YYYY-MM-DD HH:MM:SS format using SQL date functions.

alter table fedex_orders modify column order_date datetime;

alter table fedex_shipments modify column pickup_date datetime;

alter table fedex_shipments modify column delivery_date datetime;

-- Task 1.4 : Ensure that no Delivery_Date occurs before Pickup_Date (flag such records).

select * from fedex_shipments where delivery_date < pickup_date;

-- Task 1.5 : Validate referential integrity between Orders, Routes, Warehouses, and Shipments.

select s.order_id from fedex_shipments s
left join fedex_orders o on s.order_id = o.order_id
where o.order_id is null;

select s.route_id from fedex_shipments s
left join fedex_routes r on s.route_id = r.route_id
where r.route_id is null;

select s.warehouse_id from fedex_shipments s
left join fedex_warehouses w on s.warehouse_id = w.warehouse_id
where w.warehouse_id is null;

select o.route_id from fedex_orders o
left join fedex_routes r on o.route_id = r.route_id
where r.route_id is null;


-- Task 2: Delivery Delay Analysis 
-- Task 2.1 : Calculate delivery delay (in hours) for each shipment using Delivery_Date – Pickup_Date.

select Shipment_ID,TIMESTAMPDIFF(HOUR, Pickup_Date, Delivery_Date) AS Delivery_Delay_Hours
from fedex_Shipments;

-- Task 2.2 : Find the Top 10 delayed routes based on average delay hours.
select round(avg(delay_hours),3) as avg_delay_hrs , route_id 
from fedex_shipments 
group by route_id 
order by avg_delay_hrs desc limit 10;

-- Task 2.3 : Use SQL window functions to rank shipments by delay within each Warehouse_ID.

select warehouse_id, shipment_id, rank() over(partition by warehouse_id order by delay_hours desc) as delay_rank
from fedex_shipments;

-- Task 2.4 : Identify the average delay per Delivery_Type (Express / Standard) to compare service-level efficiency.

select o.delivery_type , round(avg(s.delay_hours), 3) as avg_delay_hrs
from fedex_orders o
join fedex_shipments s
on o.order_id = s.order_id
group by o.delivery_type;

-- Task 3 : Route Optimization Insights
-- Task 3.1 : Average transit time (in hours) across all shipments.
select r.Avg_transit_time_hours, s.shipment_id from fedex_shipments as s
left join fedex_routes as r
on s.route_id = r.route_id;

-- Task 3.2 : Average delay (in hours) per route.

select route_id, round(avg(delay_hours),3) as avg_delay_hours from fedex_shipments group by route_id;

-- Task 3.3 : Distance-to-time efficiency ratio = Distance_KM / Avg_Transit_Time_Hours.


select route_id, distance_km , avg_transit_time_hours,round((distance_km / avg_transit_time_hours),3) as efficiency_ratio
from fedex_routes;

-- Task 3.4 : Identify 3 routes with the worst efficiency ratio (lowest distance-to-time).

select route_id, distance_km , avg_transit_time_hours,round((distance_km / avg_transit_time_hours),3) as efficiency_ratio
from fedex_routes 
order by efficiency_ratio limit 3;

-- Task 3.5 : Find routes with >20% of shipments delayed beyond expected transit time.
SELECT s.route_id
FROM fedex_shipments s
JOIN fedex_routes r ON s.route_id = r.route_id
GROUP BY s.route_id
HAVING SUM(s.delay_hours > r.avg_transit_time_hours) / COUNT(*) > 0.20;

-- Task 4: Warehouse Performance
-- Task 4.1 : Find the top 3 warehouses with the highest average delay in shipments dispatched.

select w.warehouse_id,round(avg(s.delay_hours),3) as avg_delay 
from fedex_shipments s
left join fedex_warehouses w 
on s.warehouse_id = w.warehouse_id
group by warehouse_id
order by avg_delay desc limit 3;

-- Task 4.2 : Calculate total shipments vs delayed shipments for each warehouse.

select warehouse_id, count(*) as Total_shipments , sum(delay_hours > 1) as Delayed_shipments
from fedex_shipments
group by warehouse_id;

-- Task 4.3 : Use CTEs to identify warehouses where average delay exceeds the global average delay.

with global_avg as ( select avg(delay_hours) as overall_avg_delay
from fedex_shipments),
warehouse_avg as (select warehouse_id, round(avg(delay_hours),3) as warehouse_avg_delay
from fedex_shipments
group by warehouse_id)
select w.warehouse_id, w.warehouse_avg_delay
from warehouse_avg w
JOIN global_avg g
on w.warehouse_avg_delay > g.overall_avg_delay;

-- Task 4.4 : Rank all warehouses based on on-time delivery percentage.

with warehouse_on_time as (select warehouse_id,
round(sum(case when delay_hours <= 0 then 1 else 0 end) / count(*) * 100, 2) as on_time_percentage
from fedex_shipments
group by warehouse_id)
select warehouse_id,on_time_percentage,rank() over(order by on_time_percentage desc)as warehouse_rk
from warehouse_on_time;

-- Task 5 : Delivery Agent Performance
-- Task 5.1 : Rank delivery agents (per route) by on-time delivery percentage.

with on_time_delivery as (select agent_id,
round(sum(case when delay_hours <= 0 then 1 else 0 end) / count(*) * 100, 2) as on_time_percentage
from fedex_shipments
group by agent_id)
select agent_id,on_time_percentage,rank() over(order by on_time_percentage desc)as Agent_rk
from on_time_delivery;

-- Task 5.2 : Find agents whose on-time % is below 85%.

select agent_id,
ROUND(SUM(delay_hours <= 0) / COUNT(*) * 100, 2) AS on_time_percentage
from fedex_shipments
group by agent_id
having on_time_percentage < 85;

-- Task 5.3 : Compare the average rating and experience (in years) of the top 5 vs bottom 5 agents using subqueries.

(select 'Top 5 Agents' AS agent_group, d.avg_rating, d.experience_years
from fedex_delivery_agents d join( select agent_id from fedex_shipments group by agent_id
order by SUM(delay_hours <= 0) / COUNT(*) desc limit 5) t 
on d.agent_id = t.agent_id)
union all
(select 'Bottom 5 Agents' AS agent_group, d.avg_rating, d.experience_years
from fedex_delivery_agents d
join( select agent_id from fedex_shipments group by agent_id
order by SUM(delay_hours <= 0) / COUNT(*)  limit 5) t 
on d.agent_id = t.agent_id);

-- Task 6 : Shipment Tracking Analytics
-- Task 6.1 : For each shipment, display the latest status (Delivered, In Transit, or Returned) along with the latest Delivery_Date. 

select shipment_id,delivery_status,delivery_date 
from ( select shipment_id,delivery_status,delivery_date,
row_number() over (partition by shipment_id order by delivery_date) as rk
from fedex_shipments) d
where rk = 1;

-- Task 6.2 : Identify routes where the majority of shipments are still “In Transit” or “Returned”.

select route_id ,shipment_id, delivery_status 
from fedex_shipments 
where delivery_status in ('in transit','returned');

-- Task 6.3 : Find the most frequent delay reasons (if available in delay-related columns or flags).

select delay_reason,count(delay_reason) as freq_delay_reason from fedex_shipments
group by delay_reason
order by freq_delay_reason desc;

-- Task 6.4 : Identify orders with exceptionally high delay (>120 hours) to investigate potential bottlenecks.

select order_id , delay_hours ,delay_reason from fedex_shipments where delay_hours>120;

-- Task 7: Advanced KPI Reporting
-- Task 7.1 : Average Delivery Delay per Source_Country.

create table avg_delay_country as
select r.source_country,round(avg(s.delay_hours), 2) as Avg_delivery_delay
from fedex_shipments s 
join fedex_routes r 
on s.route_id = r.route_id
group by r.source_country;
select * from avg_delay_country;

-- Task 7.2 : On-Time Delivery % = (Total On-Time Deliveries / Total Deliveries) * 100.

create table on_time_delivery_percent as
select round(sum(case when delay_hours <= 0 then 1 else 0 end) / count(*) * 100,2) AS on_time_delivery_percentage
FROM fedex_shipments;
select * from on_time_delivery_percent;

-- Task 7.3 : Average Delay (in hours) per Route_ID.

create table avg_delay_by_route as
select route_id,round(avg(delay_hours),2) as Avg_delay_hrs
from fedex_shipments
group by route_id;
select * from avg_delay_by_route;

-- Task 7.4 : Warehouse Utilization % = (Shipments_Handled / Capacity_per_day) * 100.

create table Warehouse_utilization_pert as
select w.warehouse_id ,
round(count(s.shipment_id )/ w.capacity_per_day * 100 , 2) as `Warehouse Utilization %` 
from fedex_shipments s 
join fedex_warehouses w 
on s.warehouse_id = w.warehouse_id
group by w.warehouse_id,w.capacity_per_day;
select * from Warehouse_utilization_pert;


