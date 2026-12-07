# E-Commerce & Product Analytics: Advanced SQL Portfolio

## 📌 Project Overview
A curated collection of analytical **PostgreSQL** queries solving real-world e-commerce and product analytics tasks. The queries cover multi-table relational modeling, SLA monitoring, return-rate diagnostics, customer acquisition segmentation, cumulative LTV tracking, and clickstream event sessionization.

## 🗄 Database Schema
The queries operate across a relational e-commerce & event-tracking database:
* `customers` — customer profiles and geographic location (`customer_id`, `customer_city`)
* `orders` — order headers, timestamps, and statuses (`order_id`, `customer_id`, `order_status`, `order_created_time`, `order_delivered_customer_time`, `order_estimated_delivery_time`)
* `order_items` — line-item order details and pricing (`order_id`, `product_id`, `price`)
* `products` — product catalog metadata (`product_id`, `product_brand`, `product_category_name`)
* `customer_actions` — raw user clickstream logs (`customer_id`, `event_timestamp`)

## 🛠 SQL Techniques Demonstrated
* **Window Functions:** `LAG()`, cumulative `SUM() OVER (PARTITION BY ... ORDER BY ...)`, custom window frames (`ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING`)
* **Common Table Expressions (CTEs):** Multi-stage data transformations (`WITH` clauses)
* **Joins & Filtering:** 4-table `INNER JOIN`s, `USING`, `ILIKE` pattern matching, `INTERVAL` date arithmetic
* **Conditional Aggregations & Null Handling:** `COUNT(CASE WHEN ... END)`, `COALESCE()`, `DATE_TRUNC()`

## 📂 Repository Structure
* `01_ecommerce_sales_and_cohorts.sql` — Delivery SLA filtering, regional brand availability, return rate diagnostics, and customer acquisition segmentation.
* `02_window_functions_and_sessionization.sql` — Cumulative customer spend (LTV), historical prior-month category revenue, and 30-minute timeout user sessionization.
* `README.md` — Database schema overview and SQL techniques summary.

## 📊 Query Output Preview (User Sessionization)
Sample execution output from Redash showing clickstream event grouping into `session_id`s across **126,405 rows** (`3s` runtime):
<img width="1280" height="795" alt="{E5E603DE-3643-4429-BA50-F0C807120FD2}" src="https://github.com/user-attachments/assets/538f7dc8-da3c-4889-85c3-e1233833cfff" />
