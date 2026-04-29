# Logistics Optimization for Delivery Routes – FedEx 🚚

## Project Overview
A data analytics project using SQL and Power BI to analyze FedEx shipment and delivery data, identify delay patterns, calculate performance KPIs, and provide data-driven recommendations to improve delivery efficiency.

## Business Problem
Late deliveries hurt customer satisfaction and increase operational costs. This project identifies the root causes of delivery delays across regions and shipment types to help optimize routing and improve on-time delivery performance.

## Tools & Technologies
- **SQL** — MySQL (Joins, Subqueries, Aggregations, Group By, Window Functions)
- **Power BI** — Charts, Dashboards, KPI Visualization
- **Dataset** — FedEx shipment and delivery data

---

## Project Workflow

### Data Extraction & Analysis (SQL)
- Extracted and filtered shipment data using SQL queries
- Used JOINs to combine shipment, region, and traffic condition tables
- Used GROUP BY and aggregations to calculate region-wise and shipment-type-wise metrics
- Used subqueries to identify underperforming routes

### KPIs Calculated
| KPI | Description |
|---|---|
| Average Delivery Time | Mean time from pickup to delivery per region |
| Delay Percentage | % of shipments delivered late per region |
| Region-wise Throughput | Number of shipments processed per region |
| On-Time Delivery Rate | % of shipments delivered within SLA |

### Key Findings
- **Traffic congestion** identified as the primary driver of delivery delays — responsible for 35%+ of late deliveries in high-density corridors
- Certain regions consistently underperformed on delivery time metrics
- Shipment type and route combination significantly impacted delay rates

### Recommendations
- Reroute high-density corridor shipments during peak traffic hours
- Prioritize time-sensitive shipments on low-congestion routes
- Focus operational improvements on underperforming regions identified in analysis

### Visualization (Power BI)
- Bar charts comparing on-time vs delayed deliveries by region
- Line charts showing delivery time trends
- KPI cards for average delivery time and delay percentage
- Regional performance heatmap

---

## Author
**Shalini Jakkam**
- LinkedIn: https://www.linkedin.com/in/shalini-jakkam-815046308/
- GitHub: https://github.com/Shalinijakkam
