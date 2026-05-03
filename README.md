#  Christmas Sales Trends — SQL Analysis Project

![SQL](https://img.shields.io/badge/Tool-SQL-blue) ![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL-336791) ![Status](https://img.shields.io/badge/Status-Completed-brightgreen) ![Records](https://img.shields.io/badge/Records-10000-orange) ![Years](https://img.shields.io/badge/Years-2018--2023-red)

##  Project Overview

This project performs a comprehensive analysis of **Christmas season retail sales** using **SQL (PostgreSQL)** on a dataset of **10,000 transactions** spanning **6 years (2018–2023)**. The analysis uncovers insights around revenue trends, customer behavior, event impact, product returns, and payment preferences during the holiday season.

---

##  Objective

To analyze Christmas sales data and extract meaningful business insights such as:
- Which product categories drive the most revenue?
- How do special events like Christmas Market and Black Friday impact sales?
- Which age groups prefer gift wrapping?
- What is the return rate across categories?
- Who are the top spending customers?

---

##  Dataset Details

| Property | Value |
|---|---|
| Total Records | 10,000 transactions |
| Time Period | 2018 – 2023 |
| Categories | Toys, Clothing, Decorations, Food, Electronics |
| Locations | 20 Cities |
| Events | Christmas Market, Black Friday, Normal Days |
| Payment Types | Credit Card, Debit Card, Cash, Online Payment |

---

##  Database Schema

### Table: `christmas_sales`

| Column | Data Type | Description |
|---|---|---|
| `TransactionID` | INT (PK) | Unique transaction identifier |
| `Date` | DATE | Date of the sale |
| `CustomerID` | INT | Unique customer identifier |
| `Age` | INT | Customer age |
| `Gender` | VARCHAR(10) | Customer gender |
| `Location` | VARCHAR(20) | City of the sale |
| `ProductID` | INT | Unique product identifier |
| `Category` | VARCHAR(20) | Product category |
| `Quantity` | INT | Quantity sold |
| `UnitPrice` | FLOAT | Price per unit |
| `PaymentType` | VARCHAR(20) | Payment method used |
| `PromotionApplied` | BOOLEAN | Whether a promotion was applied |
| `DiscountAmount` | FLOAT | Discount given on the transaction |
| `GiftWrap` | BOOLEAN | Whether gift wrap was requested |
| `Event` | VARCHAR(20) | Special event (if any) |
| `CustomerSatisfaction` | INT | Satisfaction score (1–5) |
| `ReturnFlag` | BOOLEAN | Whether the item was returned |

### Schema Setup

```sql
CREATE TABLE christmas_sales
(
    TransactionID        INT PRIMARY KEY,
    Date                 DATE,
    CustomerID           INT,
    Age                  INT,
    Gender               VARCHAR(10),
    Location             VARCHAR(20),
    ProductID            INT,
    Category             VARCHAR(20),
    Quantity             INT,
    UnitPrice            FLOAT,
    PaymentType          VARCHAR(20),
    PromotionApplied     BOOLEAN,
    DiscountAmount       FLOAT,
    GiftWrap             BOOLEAN,
    Event                VARCHAR(20),
    CustomerSatisfaction INT,
    ReturnFlag           BOOLEAN
);
```

---

##  Business Questions & SQL Queries

---

### Q1. Total Revenue & Orders by Category
**Which product category generates the most revenue?**

```sql
SELECT 
    category,
    COUNT(*) AS total_orders,
    SUM(quantity * unit_price) AS total_revenue
FROM christmas_sales
GROUP BY category
ORDER BY total_revenue DESC;
```

---

### Q2. Sales During Events vs Normal Days
**How do sales compare between Christmas Market, Black Friday, and normal days?**

```sql
SELECT 
    COALESCE(event, 'Normal Day') AS event_type,
    COUNT(*) AS total_orders,
    ROUND(SUM(quantity * unit_price)::NUMERIC, 2) AS total_revenue
FROM christmas_sales
GROUP BY 1
ORDER BY total_revenue DESC;
```

---

### Q3. Impact of Promotions on Revenue
**Do promotions actually increase sales?**

```sql
SELECT 
    promotion_applied,
    COUNT(*) AS total_orders,
    ROUND(AVG(quantity * unit_price)::NUMERIC, 2) AS avg_order_value,
    ROUND(SUM(discount_amount)::NUMERIC, 2) AS total_discount_given
FROM christmas_sales
GROUP BY 1;
```

---

### Q4. Return Rate by Category
**Which category has the highest return rate?**

```sql
SELECT 
    category,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN return_flag = TRUE THEN 1 ELSE 0 END) AS total_returns,
    ROUND(
        SUM(CASE WHEN return_flag = TRUE THEN 1 ELSE 0 END)::NUMERIC / COUNT(*) * 100
    , 2) AS return_rate_pct
FROM christmas_sales
GROUP BY 1
ORDER BY return_rate_pct DESC;
```

---

### Q5. Top 5 Locations by Revenue
**Which cities drive the most sales?**

```sql
SELECT 
    location,
    SUM(quantity * unit_price) AS total_revenue,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM christmas_sales
GROUP BY 1
ORDER BY total_revenue DESC
LIMIT 5;
```

---

### Q6. Customer Satisfaction Analysis
**What is the average satisfaction score by category and gender?**

```sql
SELECT 
    category,
    gender,
    ROUND(AVG(customer_satisfaction)::NUMERIC, 2) AS avg_satisfaction
FROM christmas_sales
GROUP BY 1, 2
ORDER BY 1, avg_satisfaction DESC;
```

---

### Q7. Most Popular Payment Method
**Which payment method is most used and generates the most revenue?**

```sql
SELECT 
    payment_type,
    COUNT(*) AS total_transactions,
    ROUND(SUM(quantity * unit_price)::NUMERIC, 2) AS total_revenue
FROM christmas_sales
GROUP BY 1
ORDER BY total_transactions DESC;
```

---

### Q8. Monthly Sales Trend
**How do sales trend month by month across years?**

```sql
SELECT 
    EXTRACT(YEAR FROM TO_DATE(date, 'DD-MM-YYYY'))  AS year,
    EXTRACT(MONTH FROM TO_DATE(date, 'DD-MM-YYYY')) AS month,
    ROUND(SUM(quantity * unit_price)::NUMERIC, 2)   AS monthly_revenue,
    COUNT(*) AS total_orders
FROM christmas_sales
GROUP BY 1, 2
ORDER BY 1, 2;
```

---

### Q9. Gift Wrap Preference by Age Group
**Which age group is most likely to use gift wrapping?**

```sql
SELECT 
    CASE 
        WHEN age < 25 THEN 'Under 25'
        WHEN age BETWEEN 25 AND 40 THEN '25-40'
        WHEN age BETWEEN 41 AND 60 THEN '41-60'
        ELSE 'Above 60'
    END AS age_group,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN gift_wrap = TRUE THEN 1 ELSE 0 END) AS gift_wrap_orders,
    ROUND(
        SUM(CASE WHEN gift_wrap = TRUE THEN 1 ELSE 0 END)::NUMERIC / COUNT(*) * 100
    , 2) AS gift_wrap_pct
FROM christmas_sales
GROUP BY 1
ORDER BY gift_wrap_pct DESC;
```

---

### Q10. Top 5 Customers by Spending
**Who are the highest spending customers?**

```sql
SELECT 
    customer_id,
    COUNT(*) AS total_orders,
    ROUND(SUM(quantity * unit_price)::NUMERIC, 2) AS total_spent,
    ROUND(AVG(customer_satisfaction)::NUMERIC, 2) AS avg_satisfaction
FROM christmas_sales
GROUP BY 1
ORDER BY total_spent DESC
LIMIT 5;
```

---

##  Key SQL Concepts Used

- Aggregate functions: `SUM()`, `COUNT()`, `AVG()`, `ROUND()`
- `GROUP BY` for category, gender, and location-level analysis
- `COALESCE()` for handling NULL values in Event column
- `CASE WHEN` for age group segmentation and return rate calculation
- `EXTRACT()` and `TO_DATE()` for date-based analysis
- `BOOLEAN` filtering for promotions, gift wrap, and returns
- `LIMIT` for top-N queries
- PostgreSQL type casting with `::NUMERIC`
- `COUNT(DISTINCT ...)` for unique customer analysis

---

##  Key Findings

- Dataset contains **10,000 transactions** across **5 categories** and **20 cities**
- Sales data spans **6 years**: 2018 to 2023
- Special events like **Christmas Market** and **Black Friday** are tracked separately
- **Promotions and discounts** impact is measured against normal sales
- **Return rates** analysed per category to identify problem areas
- Customer **satisfaction scores** range from 1 to 5 across gender and category
- **Gift wrap** usage segmented by age group reveals holiday shopping behavior

---

##  Project Structure

```
christmas-sales-sql-analysis/
│
├── christmas_sale_sql.sql             # All SQL queries
├── christmas_sales_trends.csv         # Raw sales dataset
└── README.md                          # Project documentation
```

---

##  Tools Used

- **PostgreSQL** — Database & query execution
- **SQL** — Data analysis and reporting

---

##  How to Run

1. Set up a PostgreSQL database
2. Run the `CREATE TABLE` statement from `christmas_sale_sql.sql`
3. Import `christmas_sales_trends.csv` into the `christmas_sales` table
4. Note: Date format in CSV is `DD-MM-YYYY` — use `TO_DATE(date, 'DD-MM-YYYY')` when needed
5. Execute the analysis queries one by one

---

##  Author

**Ranu Choudhary**  
Data Analyst Trainee  
📧 choudharyranu54@gmail.com | 🔗 [[LinkedIn](https://www.linkedin.com/in/ranu-choudhary-36aa6a325?utm_source=share_via&utm_content=profile&utm_medium=member_android)] | 💻 [https://github.com/ranu-analytics/Data-Analyst-Portfolio]

---

> *This project was built to strengthen SQL skills through real-world holiday season retail data analysis.*
