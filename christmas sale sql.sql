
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

---Q1. Total Revenue & Orders by Category
---Which product category generates the most revenue?

SELECT 
    category,
    COUNT(*) AS total_orders,
    SUM(quantity * unit_price) AS total_revenue
FROM christmas_sales
GROUP BY category
ORDER BY total_revenue DESC;

---Q2. Sales During Events vs Normal Days
---How do sales compare between Christmas Market, Black Friday, and normal days?

SELECT 
    COALESCE(event, 'Normal Day') AS event_type,
    COUNT(*) AS total_orders,
    ROUND(SUM(quantity * unit_price)::NUMERIC, 2) AS total_revenue
FROM christmas_sales
GROUP BY 1
ORDER BY total_revenue DESC;

---Q3. Impact of Promotions on Revenue
---Do promotions actually increase sales?

SELECT 
    promotion_applied,
    COUNT(*) AS total_orders,
    ROUND(AVG(quantity * unit_price)::NUMERIC, 2) AS avg_order_value,
    ROUND(SUM(discount_amount)::NUMERIC, 2) AS total_discount_given
FROM christmas_sales
GROUP BY 1;

---Q4. Return Rate by Category
---Which category has the highest return rate?

SELECT 
    category,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN return_flag = TRUE THEN 1 ELSE 0 END) AS total_returns,
    ROUND(SUM(CASE WHEN return_flag = TRUE THEN 1 ELSE 0 END)::NUMERIC / COUNT(*) * 100, 2) AS return_rate_pct
FROM christmas_sales
GROUP BY 1
ORDER BY return_rate_pct DESC;

---Q5. Top 5 Locations by Revenue
---Which cities drive the most sales?

SELECT 
    location,
    SUM(quantity * unit_price) AS total_revenue,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM christmas_sales
GROUP BY 1
ORDER BY total_revenue DESC
LIMIT 5;

---Q6. Customer Satisfaction Analysis
---What is the average satisfaction score by category and gender?

SELECT 
    category,
    gender,
    ROUND(AVG(customer_satisfaction)::NUMERIC, 2) AS avg_satisfaction
FROM christmas_sales
GROUP BY 1, 2
ORDER BY 1, avg_satisfaction DESC;

---Q7. Most Popular Payment Method
---Which payment method is most used and generates most revenue?

SELECT 
    payment_type,
    COUNT(*) AS total_transactions,
    ROUND(SUM(quantity * unit_price)::NUMERIC, 2) AS total_revenue
FROM christmas_sales
GROUP BY 1
ORDER BY total_transactions DESC;

---Q8. Monthly Sales Trend
---How do sales trend month by month across years?
SELECT 
    EXTRACT(YEAR FROM TO_DATE(date, 'DD-MM-YYYY'))  AS year,
    EXTRACT(MONTH FROM TO_DATE(date, 'DD-MM-YYYY')) AS month,
    ROUND(SUM(quantity * unit_price)::NUMERIC, 2)   AS monthly_revenue,
    COUNT(*) AS total_orders
FROM christmas_sales
GROUP BY 1, 2
ORDER BY 1, 2;

---Q9. Gift Wrap Preference by Age Group
---Which age group is most likely to use gift wrapping?

SELECT 
    CASE 
        WHEN age < 25 THEN 'Under 25'
        WHEN age BETWEEN 25 AND 40 THEN '25-40'
        WHEN age BETWEEN 41 AND 60 THEN '41-60'
        ELSE 'Above 60'
    END AS age_group,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN gift_wrap = TRUE THEN 1 ELSE 0 END) AS gift_wrap_orders,
    ROUND(SUM(CASE WHEN gift_wrap = TRUE THEN 1 ELSE 0 END)::NUMERIC / COUNT(*) * 100, 2) AS gift_wrap_pct
FROM christmas_sales
GROUP BY 1
ORDER BY gift_wrap_pct DESC;

---Q10. Top 5 Customers by Spending
---Who are the highest spending customers?

SELECT 
    customer_id,
    COUNT(*) AS total_orders,
    ROUND(SUM(quantity * unit_price)::NUMERIC, 2) AS total_spent,
    ROUND(AVG(customer_satisfaction)::NUMERIC, 2) AS avg_satisfaction
FROM christmas_sales
GROUP BY 1
ORDER BY total_spent DESC
LIMIT 5;







