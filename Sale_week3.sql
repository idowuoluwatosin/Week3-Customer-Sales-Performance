create database Sale_week3;
use Sale_week3;
select * from `sales 3`;

-- Recorded positive sales revenue, refund amount and recorded net revenue.

SELECT
    SUM(CASE
        WHEN `Transaction-type` = 'Sale'
        AND `Revenu_quality` = 'Recorded'
        AND Revenue > 0
        THEN Revenue ELSE 0
    END) AS Positive_Sales_Revenue,

    SUM(CASE
        WHEN `Transaction-type` = 'Refund'
        AND `Revenu_quality` = 'Recorded'
        THEN (Revenue) ELSE 0
    END) AS Refund_Amount,

    SUM(CASE
        WHEN `Revenu_quality` = 'Recorded'
        THEN Revenue ELSE 0
    END) AS Recorded_Net_Revenue

FROM `sales 3`;

-- Recorded net revenue by month.
SELECT
    DATE_FORMAT(
        STR_TO_DATE(`Date`, '%m/%d/%Y'),
        '%Y-%m'
    ) AS Sales_Month,

    SUM(
        CASE
            WHEN Revenu_quality = 'Recorded'
            THEN Revenue
            ELSE 0
        END
    ) AS Recorded_Net_Revenue

FROM `sales 3`

GROUP BY Sales_Month
ORDER BY Sales_Month;  

-- Recorded net revenue by region.
select Region,
  SUM(
        CASE
            WHEN Revenu_quality = 'Recorded'
            THEN Revenue
            ELSE 0
        END
    ) AS Recorded_Net_Revenue
from `sales 3`
group by Region
Order by Recorded_Net_Revenue desc;

-- Recorded net revenue by product.
select Product,
  SUM(
        CASE
            WHEN Revenu_quality = 'Recorded'
            THEN Revenue
            ELSE 0
        END
    ) AS Recorded_Net_Revenue
from `sales 3`
group by Product
Order by Recorded_Net_Revenue desc;

-- Recorded net revenue by customer segment.
SELECT
    c.segment AS Customer_Segment,

    SUM(
        CASE
            WHEN s.`Revenu_quality` = 'Recorded'
            THEN s.Revenue
            ELSE 0
        END
    ) AS Recorded_Net_Revenue

FROM `customer week3` AS c

LEFT JOIN `sales 3` AS s
    ON c.customer_id = s.Customer_id

GROUP BY c.segment

ORDER BY Recorded_Net_Revenue DESC;

-- A list of all customers, including those without transactions.
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    s.Order_id,
    s.Revenue

FROM `customer week3` AS c

LEFT JOIN `sales 3` AS s
    ON c.customer_id = s.Customer_id

ORDER BY c.customer_id;

-- Customers whose recorded net revenue exceeds 15,000.
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,

    SUM(
        CASE
            WHEN s.`Revenu_quality` = 'Recorded'
            THEN s.Revenue
            ELSE 0
        END
    ) AS Recorded_Net_Revenue

FROM `customer week3` AS c

LEFT JOIN `sales 3` AS s
    ON c.customer_id = s.Customer_id

GROUP BY
    c.customer_id,
    c.customer_name,
    c.segment

HAVING Recorded_Net_Revenue > 15000

ORDER BY Recorded_Net_Revenue DESC;


-- Customers without transactions should show zero
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,

    COALESCE(
        SUM(
            CASE
                WHEN s.`Revenu_quality` = 'Recorded'
                THEN s.Revenue
                ELSE 0
            END
        ), 0
    ) AS Recorded_Net_Revenue

FROM `customer week3` AS c

LEFT JOIN `sales 3` AS s
    ON c.customer_id = s.Customer_id

GROUP BY
    c.customer_id,
    c.customer_name,
    c.segment

ORDER BY Recorded_Net_Revenue DESC;

-- Do not describe a customer with unknown transaction
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,

    COUNT(s.Order_id) AS Total_Transactions,

    SUM(
        CASE
            WHEN s.`Revenu_quality` = 'Recorded'
            THEN s.Revenue
            ELSE 0
        END
    ) AS Recorded_Net_Revenue,

    SUM(
        CASE
            WHEN s.Order_id IS NOT NULL
             AND s.`Revenu_quality` = 'Missing'
            THEN 1
            ELSE 0
        END
    ) AS Missing_Revenue_Count,

    CASE

        WHEN COUNT(s.Order_id) = 0
            THEN 'No Transactions'
        WHEN SUM(
            CASE
                WHEN s.`Revenu_quality` = 'Missing'
                THEN 1 ELSE 0
            END
        ) > 0
            THEN 'Incomplete'
        ELSE 'Complete'
    END AS Revenue_Completeness
    FROM `customer week3` AS c

LEFT JOIN `sales 3` AS s
    ON c.customer_id = s.Customer_id

GROUP BY
    c.customer_id,
    c.customer_name,
    c.segment

ORDER BY c.customer_id;



SELECT
    c.customer_id,
    c.customer_name,
    c.segment,

    COUNT(s.Order_id) AS Total_Transactions,

    COALESCE(
        SUM(
            CASE
                WHEN s.`Revenu_quality` = 'Recorded'
                 AND s.`Transaction-type` = 'Sale'
                 AND s.Revenue > 0
                THEN s.Revenue
                ELSE 0
            END
        ), 0
    ) AS Positive_Sales_Revenue,

    COALESCE(
        SUM(
            CASE
                WHEN s.`Revenu_quality` = 'Recorded'
                 AND s.`Transaction-type` = 'Refund'
                THEN ABS(s.Revenue)
                ELSE 0
            END
        ), 0
    ) AS Refund_Amount,

    COALESCE(
        SUM(
            CASE
                WHEN s.`Revenu_quality` = 'Recorded'
                THEN s.Revenue
                ELSE 0
            END
        ), 0
    ) AS Recorded_Net_Revenue,

    SUM(
        CASE
            WHEN s.Order_id IS NOT NULL
             AND (
                 s.`Revenu_quality` = 'Missing'
                 OR s.Revenue IS NULL
             )
            THEN 1
            ELSE 0
        END
    ) AS Missing_Revenue_Count,

    CASE
        WHEN COUNT(s.Order_id) = 0
            THEN 'No Transactions'

        WHEN SUM(
            CASE
                WHEN s.`Revenu_quality` = 'Missing'
                  OR s.Revenue IS NULL
                THEN 1
                ELSE 0
            END
        ) > 0
            THEN 'Incomplete'

        ELSE 'Complete'
    END AS Revenue_Completeness

FROM `customer_week3` AS c

LEFT JOIN `sales 3` AS s
    ON c.customer_id = s.Customer_id

GROUP BY
    c.customer_id,
    c.customer_name,
    c.segment

ORDER BY
    Recorded_Net_Revenue DESC;

-- Revenue as having a fully known total. Include a missing-revenue count or completeness flag.

SELECT
    c.customer_id,
    c.customer_name,
    c.segment,

    COUNT(s.Order_id) AS Total_Transactions,

    COALESCE(
        SUM(
            CASE
                WHEN s.`Revenu_quality` = 'Recorded'
                THEN s.Revenue
                ELSE 0
            END
        ), 0
    ) AS Recorded_Net_Revenue,

    SUM(
        CASE
            WHEN s.Order_id IS NOT NULL
             AND (
                 s.`Revenu_quality` = 'Missing'
                 OR s.Revenue IS NULL
             )
            THEN 1
            ELSE 0
        END
    ) AS Missing_Revenue_Count,

    CASE
        WHEN COUNT(s.Order_id) = 0
            THEN 'No Transactions'

        WHEN SUM(
            CASE
                WHEN s.`Revenu_quality` = 'Missing'
                  OR s.Revenue IS NULL
                THEN 1
                ELSE 0
            END
        ) > 0
            THEN 'Incomplete'

        ELSE 'Complete'
    END AS Revenue_Completeness

FROM `customer week3` AS c

LEFT JOIN `sales 3` AS s
    ON c.customer_id = s.Customer_id

GROUP BY
    c.customer_id,
    c.customer_name,
    c.segment

ORDER BY c.customer_id;