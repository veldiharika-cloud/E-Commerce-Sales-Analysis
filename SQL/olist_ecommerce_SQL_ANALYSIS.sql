                    -- ============================================
                    -- ANALYSIS 1: ORDER & DELIVERY PERFORMANCE
                    -- ============================================

-- ============================================
-- 1. TOTAL NUMBER OF ORDERS
-- ============================================
SELECT COUNT(order_id) AS total_orders
FROM olist_orders_dataset;

-- ============================================
-- 2. ORDER STATUS DISTRIBUTION
-- ============================================
SELECT
order_status,
COUNT(order_id) AS total_orders
FROM olist_orders_dataset
GROUP BY order_status
ORDER BY total_orders DESC;

-- ============================================
-- 3. ORDER STATUS PERCENTAGE DISTRIBUTION
-- ============================================
SELECT
order_status,
COUNT(order_id) AS total_orders,
ROUND(
COUNT(order_id) * 100.0 /(SELECT COUNT(*) FROM dbo.olist_orders_dataset),2) AS order_percentage
FROM dbo.olist_orders_dataset
GROUP BY order_status
ORDER BY total_orders DESC;

-- ============================================
-- 4. DELIVERED VS UNDELIVERED ORDERS
-- ============================================
SELECT 
CASE WHEN order_status = 'delivered' THEN 'Delivered'
ELSE 'Undelivered'
END AS delivery_status,
COUNT(order_id) AS total_orders
FROM dbo.olist_orders_dataset
GROUP BY 
CASE WHEN order_status = 'delivered' THEN 'Delivered'
ELSE 'Undelivered'
END;

-- ============================================
-- 5. OVERALL DELIVERY SUCCESS RATE
-- ============================================
SELECT
ROUND(SUM(CASE WHEN order_status = 'delivered' THEN 1 ELSE 0 END)
* 100.0 / COUNT(order_id),2) AS delivery_success_rate
FROM dbo.olist_orders_dataset;

-- ============================================
-- 6. AVERAGE DELIVERY TIME
-- ============================================
SELECT
    ROUND(
        AVG(
            CAST(
                DATEDIFF(
                    DAY,
                    order_purchase_timestamp,
                    order_delivered_customer_date
                ) AS FLOAT
            )
        ),
        2
    ) AS avg_delivery_time_days
FROM dbo.olist_orders_dataset
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;

-- ============================================
-- 7. ON-TIME VS LATE DELIVERIES
-- ============================================
SELECT
CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 'late'
ELSE 'on-time'
END AS delivery_status,
COUNT(order_id) AS total_orders
FROM dbo.olist_orders_dataset
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
GROUP BY 
CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 'late'
ELSE 'on-time'
END;

-- ============================================
-- 8. AVERAGE DELIVERY DELAY IN DAYS
-- ============================================

SELECT
    ROUND(
        AVG(
            CAST(
                DATEDIFF(
                    DAY,
                    order_estimated_delivery_date,
                    order_delivered_customer_date
                ) AS FLOAT
            )
        ),
        2
    ) AS avg_delivery_delay_days
FROM dbo.olist_orders_dataset
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
AND order_delivered_customer_date > order_estimated_delivery_date;

-- ============================================
-- 9. MAXIMUM DELIVERY TIME
-- ============================================
SELECT
     MAX(
         DATEDIFF(
                  DAY,
                   order_purchase_timestamp,
                  order_delivered_customer_date
                    )
                ) AS max_delivery_time
FROM dbo.olist_orders_dataset
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;

-- ============================================
-- 10. LATE DELIVERY PERCENTAGE
-- ============================================
SELECT
ROUND(
SUM(
CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0
END)*100.0/COUNT(order_id), 2) AS late_delivery_percentage
FROM dbo.olist_orders_dataset
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;
 
 -- ============================================
-- 11. AVERAGE DELIVERY TIME BY ORDER STATUS
-- ============================================
SELECT
    order_status,
    ROUND(
        AVG(
            CAST(
                DATEDIFF(
                    DAY,
                    order_purchase_timestamp,
                    order_delivered_customer_date
                ) AS FLOAT
            )
        ),
        2
    ) AS avg_delivery_time_days
FROM dbo.olist_orders_dataset
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
GROUP BY order_status;

-- ============================================
-- 12. AVERAGE DELIVERY TIME BY MONTH
-- ============================================
SELECT
    FORMAT(order_purchase_timestamp, 'yyyy-MM') AS order_month,
    ROUND(
        AVG(
            CAST(
                DATEDIFF(
                    DAY,
                    order_purchase_timestamp,
                    order_delivered_customer_date
                ) AS FLOAT
            )
        ),
        2
    ) AS avg_delivery_time_days
FROM dbo.olist_orders_dataset
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
GROUP BY FORMAT(order_purchase_timestamp, 'yyyy-MM')
ORDER BY order_month;

-- ============================================
-- 13. DELIVERY PERFORMANCE BY MONTH
-- ============================================
SELECT
FORMAT(order_purchase_timestamp, 'yyyy-MM') AS order_month,
CASE
WHEN order_delivered_customer_date > order_estimated_delivery_date
THEN 'Late'
ELSE 'On Time'
END AS delivery_status,
COUNT(order_id) AS total_orders
FROM dbo.olist_orders_dataset
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
GROUP BY
FORMAT(order_purchase_timestamp, 'yyyy-MM'),
CASE
WHEN order_delivered_customer_date > order_estimated_delivery_date
THEN 'Late'
ELSE 'On Time'
END
ORDER BY order_month;

 -- ============================================
-- 14. MONTHLY LATE DELIVERY PERCENTAGE
-- ============================================

SELECT
FORMAT(order_purchase_timestamp, 'yyyy-MM') AS order_month,
ROUND(
SUM(
CASE
WHEN order_delivered_customer_date > order_estimated_delivery_date
THEN 1
ELSE 0
ENd) * 100.0 / COUNT(order_id),2) AS late_delivery_percentage
FROM dbo.olist_orders_dataset
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
GROUP BY FORMAT(order_purchase_timestamp, 'yyyy-MM')
ORDER BY order_month;

-- ============================================
-- 15. DELIVERY PERFORMANCE BY CUSTOMER STATE
-- ============================================
SELECT
c.customer_state,
COUNT(o.order_id) AS total_delivered_orders,
ROUND(
AVG(
CAST(
DATEDIFF(
DAY,
o.order_purchase_timestamp,
o.order_delivered_customer_date
) AS FLOAT
)
),2 ) AS avg_delivery_time_days
FROM dbo.olist_orders_dataset o
LEFT JOIN dbo.olist_customers_dataset c
ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY total_delivered_orders DESC;

                        -- ============================================
                        -- ANALYSIS 2: SALES & REVENUE ANALYSIS
                        -- ============================================
-- ============================================
-- 1. TOTAL SALES REVENUE FROM DELIVERED ORDERS
-- ============================================
SELECT
SUM(i.price) AS total_revenue
FROM dbo.olist_orders_dataset o
LEFT JOIN dbo.olist_order_items_dataset i
ON o.order_id = i.order_id
WHERE o.order_status = 'delivered';

-- ============================================
-- 2. TOTAL FREIGHT VALUE FROM DELIVERED ORDERS
-- ============================================
SELECT
SUM(i.freight_value) AS total_freight
FROM dbo.olist_orders_dataset o
LEFT JOIN dbo.olist_order_items_dataset i
ON o.order_id = i.order_id
WHERE o.order_status = 'delivered';

-- ============================================
-- 3. TOTAL SALES VALUE INCLUDING FREIGHT
-- ============================================
SELECT
SUM(i.price + i.freight_value) AS total_sales_value
FROM dbo.olist_orders_dataset o
LEFT JOIN dbo.olist_order_items_dataset i
ON o.order_id = i.order_id
WHERE o.order_status = 'delivered';

-- ============================================
-- 4. TOTAL NUMBER OF PRODUCTS SOLD
-- ============================================
SELECT
SUM(i.order_item_id) AS total_products_sold
FROM dbo.olist_orders_dataset o
LEFT JOIN dbo.olist_order_items_dataset i
ON o.order_id = i.order_id
WHERE o.order_status = 'delivered';

-- ============================================
-- 5. AVERAGE PRODUCT SELLING PRICE
-- ============================================
SELECT
AVG(i.price) AS average_product_price
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
ON o.order_id = i.order_id
WHERE o.order_status = 'delivered';

-- ============================================
-- 6. TOTAL DELIVERED ORDERS WITH PRODUCTS
-- ============================================
SELECT
COUNT(DISTINCT o.order_id) AS total_delivered_orders
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
ON o.order_id = i.order_id
WHERE o.order_status = 'delivered';

-- ============================================
-- 7. MONTHLY SALES REVENUE
-- ============================================
SELECT
FORMAT(o.order_purchase_timestamp, 'yyyy-MM') AS order_month,
SUM(i.price) AS monthly_revenue
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY FORMAT(o.order_purchase_timestamp, 'yyyy-MM')
ORDER BY order_month;

-- ============================================
-- 8. AVERAGE ORDER VALUE
-- ============================================
WITH order_revenue AS
(
SELECT
o.order_id,
SUM(i.price) AS order_value
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY o.order_id
)
SELECT
    AVG(order_value) AS average_order_value
FROM order_revenue;

-- ============================================
-- 9. REVENUE BY PRODUCT CATEGORY
-- ============================================
SELECT
    p.product_category_name,
    SUM(i.price) AS category_revenue
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
INNER JOIN dbo.olist_products_dataset p
    ON i.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY category_revenue DESC;

-- ============================================
-- 10. TOP 10 PRODUCTS BY REVENUE
-- ============================================
SELECT TOP 10
    i.product_id,
    SUM(i.price) AS total_revenue
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY i.product_id
ORDER BY total_revenue DESC;

                    -- ============================================
                    -- ANALYSIS 3: PRODUCT & CATEGORY PERFORMANCE
                    -- ============================================
-- ============================================
-- 1. TOTAL NUMBER OF UNIQUE PRODUCTS SOLD
-- ============================================
SELECT
    COUNT(DISTINCT i.product_id) AS unique_products_sold
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered';

-- ============================================
-- 2. PRODUCT QUANTITY SOLD BY CATEGORY
-- ============================================
SELECT
    p.product_category_name,
    COUNT(i.order_item_id) AS total_quantity_sold
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
INNER JOIN dbo.olist_products_dataset p
    ON i.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY total_quantity_sold DESC;

-- ============================================
-- 3. TOP 10 CATEGORIES BY QUANTITY SOLD
-- ============================================
SELECT TOP 10
    p.product_category_name,
    COUNT(i.order_item_id) AS total_quantity_sold
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
INNER JOIN dbo.olist_products_dataset p
    ON i.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY total_quantity_sold DESC;

-- ============================================
-- 4. AVERAGE SELLING PRICE BY CATEGORY
-- ============================================
SELECT
    p.product_category_name,
    AVG(i.price) AS average_selling_price
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
INNER JOIN dbo.olist_products_dataset p
    ON i.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY average_selling_price DESC;

-- ============================================
-- 5. TOP 10 PRODUCTS BY QUANTITY SOLD
-- ============================================
SELECT TOP 10
    i.product_id,
    COUNT(i.order_item_id) AS total_quantity_sold
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY i.product_id
ORDER BY total_quantity_sold DESC;

-- ============================================
-- 6. BOTTOM 10 PRODUCTS BY QUANTITY SOLD
-- ============================================
SELECT TOP 10
    i.product_id,
    COUNT(i.order_item_id) AS total_quantity_sold
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY i.product_id
ORDER BY total_quantity_sold ASC;

-- ============================================
-- 7. AVERAGE FREIGHT CHARGES BY CATEGORY
-- ============================================
SELECT
    p.product_category_name,
    AVG(i.freight_value) AS average_freight
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
INNER JOIN dbo.olist_products_dataset p
    ON i.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY average_freight DESC;

-- ============================================
-- 8. SALES DISTRIBUTION BY PRODUCT CATEGORY
-- ============================================
SELECT
    p.product_category_name,
    SUM(i.price) AS category_revenue,
    ROUND(
        SUM(i.price) * 100.0 /
        SUM(SUM(i.price)) OVER (), 2
    ) AS revenue_percentage
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
INNER JOIN dbo.olist_products_dataset p
    ON i.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY category_revenue DESC;

                        -- ============================================
                        -- ANALYSIS 4: CUSTOMER ANALYSIS
                        -- ============================================
-- ============================================
-- 1. TOTAL NUMBER OF UNIQUE CUSTOMERS
-- ============================================
SELECT
    COUNT(DISTINCT c.customer_unique_id) AS total_unique_customers
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_customers_dataset c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered';

-- ============================================
-- 2. TOTAL CUSTOMERS BY STATE
-- ============================================
SELECT
    c.customer_state,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_customers_dataset c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_customers DESC;

-- ============================================
-- 3. TOP 10 STATES BY CUSTOMER COUNT
-- ============================================
SELECT TOP 10
    c.customer_state,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_customers_dataset c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_customers DESC;

-- ============================================
-- 4. TOP 10 CITIES BY CUSTOMER COUNT
-- ============================================
SELECT TOP 10
    c.customer_city,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_customers_dataset c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_city
ORDER BY total_customers DESC;

-- ============================================
-- 5. NUMBER OF REPEAT CUSTOMERS
-- ============================================
SELECT
    COUNT(*) AS repeat_customers
FROM
(
    SELECT
        c.customer_unique_id
    FROM dbo.olist_orders_dataset o
    INNER JOIN dbo.olist_customers_dataset c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
    HAVING COUNT(DISTINCT o.order_id) > 1
) AS repeat_customer_list;

-- ============================================
-- 6. PERCENTAGE OF REPEAT CUSTOMERS
-- ============================================
WITH customer_orders AS
(
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM dbo.olist_orders_dataset o
    INNER JOIN dbo.olist_customers_dataset c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    ROUND(
        SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) * 100.0
        / COUNT(*), 2
    ) AS repeat_customer_percentage
FROM customer_orders;

-- ============================================
-- 7. AVERAGE ORDERS PER CUSTOMER
-- ============================================
WITH customer_orders AS
(
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM dbo.olist_orders_dataset o
    INNER JOIN dbo.olist_customers_dataset c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    AVG(CAST(total_orders AS FLOAT)) AS average_orders_per_customer
FROM customer_orders;

-- ============================================
-- 8. TOP 10 CUSTOMERS BY NUMBER OF ORDERS
-- ============================================
SELECT TOP 10
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_customers_dataset c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY total_orders DESC;

-- ============================================
-- 9. TOTAL SALES REVENUE BY CUSTOMER STATE
-- ============================================
SELECT
    c.customer_state,
    SUM(i.price) AS total_revenue
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_customers_dataset c
    ON o.customer_id = c.customer_id
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_revenue DESC;

-- ============================================
-- 10. AVERAGE ORDER VALUE BY CUSTOMER STATE
-- ============================================
WITH order_values AS
(
    SELECT
        o.order_id,
        c.customer_state,
        SUM(i.price) AS order_value
    FROM dbo.olist_orders_dataset o
    INNER JOIN dbo.olist_customers_dataset c
        ON o.customer_id = c.customer_id
    INNER JOIN dbo.olist_order_items_dataset i
        ON o.order_id = i.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.order_id, c.customer_state
)
SELECT
    customer_state,
    AVG(order_value) AS average_order_value
FROM order_values
GROUP BY customer_state
ORDER BY average_order_value DESC;

                                -- ============================================
                                -- ANALYSIS 5: SELLER PERFORMANCE
                                -- ============================================
-- ============================================
-- ANALYSIS 5: SELLER PERFORMANCE
-- ============================================


-- ============================================
-- 1. TOTAL NUMBER OF ACTIVE SELLERS
-- ============================================
SELECT
    COUNT(DISTINCT i.seller_id) AS total_active_sellers
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered';


-- ============================================
-- 2. TOTAL REVENUE BY SELLER
-- ============================================
SELECT
    i.seller_id,
    SUM(i.price) AS total_revenue
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY i.seller_id
ORDER BY total_revenue DESC;


-- ============================================
-- 3. TOP 10 SELLERS BY REVENUE
-- ============================================
SELECT TOP 10
    i.seller_id,
    SUM(i.price) AS total_revenue
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY i.seller_id
ORDER BY total_revenue DESC;


-- ============================================
-- 4. BOTTOM 10 SELLERS BY REVENUE
-- ============================================
SELECT TOP 10
    i.seller_id,
    SUM(i.price) AS total_revenue
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY i.seller_id
ORDER BY total_revenue ASC;


-- ============================================
-- 5. TOTAL PRODUCTS SOLD BY SELLER
-- ============================================
SELECT
    i.seller_id,
    COUNT(i.order_item_id) AS total_products_sold
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY i.seller_id
ORDER BY total_products_sold DESC;


-- ============================================
-- 6. TOP 10 SELLERS BY QUANTITY SOLD
-- ============================================
SELECT TOP 10
    i.seller_id,
    COUNT(i.order_item_id) AS total_products_sold
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY i.seller_id
ORDER BY total_products_sold DESC;


-- ============================================
-- 7. AVERAGE PRODUCT PRICE BY SELLER
-- ============================================
SELECT
    i.seller_id,
    AVG(i.price) AS average_product_price
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY i.seller_id
ORDER BY average_product_price DESC;


-- ============================================
-- 8. AVERAGE FREIGHT CHARGES BY SELLER
-- ============================================
SELECT
    i.seller_id,
    AVG(i.freight_value) AS average_freight
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY i.seller_id
ORDER BY average_freight DESC;


-- ============================================
-- 9. NUMBER OF ORDERS HANDLED BY EACH SELLER
-- ============================================
SELECT
    i.seller_id,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY i.seller_id
ORDER BY total_orders DESC;


-- ============================================
-- 10. SELLER PERFORMANCE BY STATE
-- ============================================
SELECT
    s.seller_state,
    COUNT(DISTINCT i.seller_id) AS total_sellers,
    COUNT(i.order_item_id) AS total_products_sold,
    SUM(i.price) AS total_revenue
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_items_dataset i
    ON o.order_id = i.order_id
INNER JOIN dbo.olist_sellers_dataset s
    ON i.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_state
ORDER BY total_revenue DESC;

                    -- ============================================
                    -- ANALYSIS 6: PAYMENT ANALYSIS
                    -- ============================================
-- ============================================
-- ANALYSIS 6: PAYMENT ANALYSIS
-- ============================================


-- ============================================
-- 1. TOTAL PAYMENT AMOUNT
-- ============================================
SELECT
    SUM(payment_value) AS total_payment_amount
FROM dbo.olist_order_payments_dataset;


-- ============================================
-- 2. TOTAL NUMBER OF PAYMENT TRANSACTIONS
-- ============================================
SELECT
    COUNT(*) AS total_payment_transactions
FROM dbo.olist_order_payments_dataset;


-- ============================================
-- 3. PAYMENT DISTRIBUTION BY PAYMENT TYPE
-- ============================================
SELECT
    payment_type,
    COUNT(*) AS total_transactions
FROM dbo.olist_order_payments_dataset
GROUP BY payment_type
ORDER BY total_transactions DESC;


-- ============================================
-- 4. TOTAL PAYMENT AMOUNT BY PAYMENT TYPE
-- ============================================
SELECT
    payment_type,
    SUM(payment_value) AS total_payment_amount
FROM dbo.olist_order_payments_dataset
GROUP BY payment_type
ORDER BY total_payment_amount DESC;


-- ============================================
-- 5. AVERAGE PAYMENT VALUE BY PAYMENT TYPE
-- ============================================
SELECT
    payment_type,
    AVG(payment_value) AS average_payment_value
FROM dbo.olist_order_payments_dataset
GROUP BY payment_type
ORDER BY average_payment_value DESC;


-- ============================================
-- 6. MOST PREFERRED PAYMENT METHOD
-- ============================================
SELECT TOP 1
    payment_type,
    COUNT(*) AS total_transactions
FROM dbo.olist_order_payments_dataset
GROUP BY payment_type
ORDER BY total_transactions DESC;


-- ============================================
-- 7. PAYMENT INSTALLMENT DISTRIBUTION
-- ============================================
SELECT
    payment_installments,
    COUNT(*) AS total_transactions
FROM dbo.olist_order_payments_dataset
GROUP BY payment_installments
ORDER BY payment_installments;


-- ============================================
-- 8. AVERAGE NUMBER OF INSTALLMENTS
-- ============================================
SELECT
    AVG(CAST(payment_installments AS FLOAT)) AS average_installments
FROM dbo.olist_order_payments_dataset;


-- ============================================
-- 9. MAXIMUM PAYMENT VALUE
-- ============================================
SELECT
    MAX(payment_value) AS maximum_payment_value
FROM dbo.olist_order_payments_dataset;


-- ============================================
-- 10. PAYMENT METHOD USAGE BY ORDER STATUS
-- ============================================
SELECT
    o.order_status,
    p.payment_type,
    COUNT(*) AS total_transactions,
    SUM(p.payment_value) AS total_payment_amount
FROM dbo.olist_orders_dataset o
INNER JOIN dbo.olist_order_payments_dataset p
    ON o.order_id = p.order_id
GROUP BY
    o.order_status,
    p.payment_type
ORDER BY
    o.order_status,
    total_payment_amount DESC;

                            -- ============================================
                            -- ANALYSIS 7: CUSTOMER REVIEW & SATISFACTION
                            -- ============================================
-- ============================================
-- ANALYSIS 7: CUSTOMER REVIEW & SATISFACTION
-- ============================================


-- ============================================
-- 1. TOTAL NUMBER OF CUSTOMER REVIEWS
-- ============================================
SELECT
    COUNT(*) AS total_reviews
FROM dbo.olist_order_reviews_dataset;


-- ============================================
-- 2. AVERAGE CUSTOMER REVIEW SCORE
-- ============================================
SELECT
    AVG(CAST(review_score AS FLOAT)) AS average_review_score
FROM dbo.olist_order_reviews_dataset;


-- ============================================
-- 3. REVIEW SCORE DISTRIBUTION
-- ============================================
SELECT
    review_score,
    COUNT(*) AS total_reviews
FROM dbo.olist_order_reviews_dataset
GROUP BY review_score
ORDER BY review_score;


-- ============================================
-- 4. POSITIVE, NEUTRAL AND NEGATIVE REVIEWS
-- ============================================
SELECT
    SUM(CASE WHEN review_score IN (4, 5) THEN 1 ELSE 0 END) AS positive_reviews,
    SUM(CASE WHEN review_score = 3 THEN 1 ELSE 0 END) AS neutral_reviews,
    SUM(CASE WHEN review_score IN (1, 2) THEN 1 ELSE 0 END) AS negative_reviews
FROM dbo.olist_order_reviews_dataset;


-- ============================================
-- 5. PERCENTAGE OF POSITIVE REVIEWS
-- ============================================
SELECT
    ROUND(
        SUM(CASE WHEN review_score IN (4, 5) THEN 1 ELSE 0 END) * 100.0
        / COUNT(*), 2
    ) AS positive_review_percentage
FROM dbo.olist_order_reviews_dataset;


-- ============================================
-- 6. PERCENTAGE OF NEGATIVE REVIEWS
-- ============================================
SELECT
    ROUND(
        SUM(CASE WHEN review_score IN (1, 2) THEN 1 ELSE 0 END) * 100.0
        / COUNT(*), 2
    ) AS negative_review_percentage
FROM dbo.olist_order_reviews_dataset;


-- ============================================
-- 7. AVERAGE REVIEW SCORE BY CUSTOMER STATE
-- ============================================
SELECT
    c.customer_state,
    AVG(CAST(r.review_score AS FLOAT)) AS average_review_score,
    COUNT(*) AS total_reviews
FROM dbo.olist_order_reviews_dataset r
INNER JOIN dbo.olist_orders_dataset o
    ON r.order_id = o.order_id
INNER JOIN dbo.olist_customers_dataset c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY average_review_score DESC;


-- ============================================
-- 8. MONTHLY CUSTOMER REVIEW TREND
-- ============================================
SELECT
    FORMAT(review_creation_date, 'yyyy-MM') AS review_month,
    COUNT(*) AS total_reviews
FROM dbo.olist_order_reviews_dataset
GROUP BY FORMAT(review_creation_date, 'yyyy-MM')
ORDER BY review_month;


-- ============================================
-- 9. REVIEW SCORE DISTRIBUTION BY ORDER STATUS
-- ============================================
SELECT
    o.order_status,
    r.review_score,
    COUNT(*) AS total_reviews
FROM dbo.olist_order_reviews_dataset r
INNER JOIN dbo.olist_orders_dataset o
    ON r.order_id = o.order_id
GROUP BY
    o.order_status,
    r.review_score
ORDER BY
    o.order_status,
    r.review_score;


-- ============================================
-- 10. REVIEW SCORE DISTRIBUTION BY YEAR
-- ============================================
SELECT
    YEAR(review_creation_date) AS review_year,
    review_score,
    COUNT(*) AS total_reviews
FROM dbo.olist_order_reviews_dataset
GROUP BY
    YEAR(review_creation_date),
    review_score
ORDER BY
    review_year,
    review_score;

    -- ============================================
-- FINAL VALIDATION 1: DUPLICATE REVIEW IDS
-- ============================================
SELECT
    review_id,
    COUNT(*) AS duplicate_count
FROM dbo.olist_order_reviews_dataset
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- ============================================
-- FINAL VALIDATION 1.1: DUPLICATE REVIEW SUMMARY
-- ============================================
SELECT
    COUNT(*) AS duplicate_review_ids,
    SUM(duplicate_count) AS total_rows_with_duplicate_ids
FROM
(
    SELECT
        review_id,
        COUNT(*) AS duplicate_count
    FROM dbo.olist_order_reviews_dataset
    GROUP BY review_id
    HAVING COUNT(*) > 1
) AS duplicates;

-- ============================================
-- FINAL VALIDATION 1.2: REVIEW ID DUPLICATE INVESTIGATION
-- ============================================
SELECT TOP 20
    review_id,
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_id) AS unique_orders
FROM dbo.olist_order_reviews_dataset
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY total_records DESC;

-- ============================================
-- FINAL VALIDATION 1.3: INSPECT REPEATED REVIEW ID
-- ============================================
SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
FROM dbo.olist_order_reviews_dataset
WHERE review_id = '08528f70f579f0c830189efc523d2182';
