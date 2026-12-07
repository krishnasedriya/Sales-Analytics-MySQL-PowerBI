# SalesAnalytics Pro — End-to-End Sales & Profitability Analytics

![MySQL](https://img.shields.io/badge/Database-MySQL%208.0-blue)
![Power BI](https://img.shields.io/badge/BI%20Tool-Power%20BI-yellow)
![SQL](https://img.shields.io/badge/Language-SQL%20(Procedures%20%26%20Views)-orange)

## 📌 Project Overview
**SalesAnalytics Pro** is an end-to-end Business Intelligence (BI) and Data Analytics solution built using **MySQL** and **Microsoft Power BI**. It models a normalized retail e-commerce database, automates synthetic transactional data generation using Stored Procedures, enforces referential and financial data integrity, exposes pre-aggregated SQL Views, and visualizes executive KPIs in an interactive two-page Power BI dashboard.

---

## 🏗️ System Architecture
```text
MySQL Relational Schema (5 Normalized Tables)
       │
       ▼
Stored Procedures (Synthetic Data Generation & Integrity Reconciliation)
       │
       ▼
Analytical SQL Views (vw_Sales_Analysis & vw_Sales_KPI)
       │
       ▼
Power BI Data Model & Interactive Dashboard (2 Pages)
```

---

## 📊 Key Verified Business Metrics (KPIs)
*(Computed strictly on fulfilled orders: `Shipped` and `Delivered`)*

| Metric | Value |
| :--- | :--- |
| **Total Customers** | 200 |
| **Total Products** | 100 |
| **Total Orders** | 500 |
| **Realized Revenue** | ₹3,60,22,669.40 |
| **Realized Profit** | ₹1,19,90,687.47 |
| **Profit Margin** | ~33.29% |

---

## 🗄️ Database Schema (`SalesAnalytics_Pro`)
1. **`Customers`**: Customer demographics (`customer_id`, `customer_name`, `gender`, `age`, `email`, `phone`, `city`, `state`, `registration_date`).
2. **`Products`**: Product catalog with retail pricing and cost (`product_id`, `product_name`, `category`, `brand`, `price`, `cost_price`, `stock_quantity`).
3. **`Orders`**: Order headers (`order_id`, `customer_id`, `order_date`, `order_status`, `total_amount`).
4. **`Order_Details`**: Line-item product quantities and unit prices (`detail_id`, `order_id`, `product_id`, `quantity`, `unit_price`).
5. **`Payments`**: Payment transactions and statuses (`payment_id`, `order_id`, `payment_date`, `payment_method`, `payment_status`).

---

## 📁 Repository Structure
```text
SalesAnalytics-Pro/
├── README.md                                 # Project documentation & business insights
├── sql/
│   └── SalesAnalytics_Pro.sql                # Complete DDL, Stored Procedures, Views & KPI queries
├── dashboard/
│   └── salesAnalytics_pro.pbix               # Power BI Desktop dashboard file
└── assets/
    ├── dashboard_sales_analysis.png          # Page 1: Executive KPIs, City & Monthly Revenue
    └── dashboard_overview.png                # Page 2: Payment Methods & Product Revenue Breakdown
```

---

## 📈 Dashboard Preview
### Page 1: Sales Analysis
![Sales Analysis Dashboard](assets/dashboard_sales_analysis.png)

### Page 2: Product & Payment Overview
![Overview Dashboard](assets/dashboard_overview.png)

---

## 🚀 How to Run This Project
1. **Database Setup:**
   - Open MySQL Workbench or MySQL CLI.
   - Run `sql/SalesAnalytics_Pro.sql` to create the `SalesAnalytics_Pro` database, populate 500 orders across 200 customers and 100 products, reconcile order totals, and create analytical views (`vw_Sales_Analysis`, `vw_Sales_KPI`).
2. **Power BI Visualization:**
   - Open `dashboard/salesAnalytics_pro.pbix` in **Power BI Desktop**.
   - Update the MySQL server connection credentials if refreshing live data, or explore the pre-loaded model directly.

---

## 👤 Author
**Krishna Sedriya**  
Department of Computer Science & Engineering  
Shri Yogindra Sagar Institute of Technology and Science, Ratlam (RGPV)
