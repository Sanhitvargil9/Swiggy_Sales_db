






-- Create Swiggy restaurant table

DROP TABLE IF EXISTS public.swiggy;

CREATE TABLE public.swiggy (
    id INTEGER PRIMARY KEY,
    area VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    restaurant VARCHAR(150) NOT NULL,
    price NUMERIC(8,2),
    avg_ratings NUMERIC(2,1),
    total_ratings INTEGER,
    food_type VARCHAR(300),
    address VARCHAR(200),
    delivery_time INTEGER
);


--- write a query to fetch first five rows of swiggy

SELECT *
FROM public.swiggy;

--- total records
SELECT COUNT(*) AS total_records
FROM public.swiggy;

---Number of cities
SELECT COUNT(DISTINCT city) AS total_cities
FROM public.swiggy;

---Number of areas
SELECT COUNT(DISTINCT area) AS total_areas
FROM public.swiggy;

---Display first 10 records
SELECT *
FROM public.swiggy
ORDER BY id
LIMIT 10;

----Check missing values
SELECT COUNT(*) AS missing_records
FROM public.swiggy
WHERE area IS NULL
   OR city IS NULL
   OR restaurant IS NULL
   OR price IS NULL
   OR avg_ratings IS NULL
   OR total_ratings IS NULL;

----1. How many cities does Swiggy operate in?
SELECT COUNT(DISTINCT city) AS total_cities
FROM swiggy;

---2.How many restaurants are registered with Swiggy?
SELECT
    COUNT(*) AS total_restaurant_records,
    COUNT(DISTINCT restaurant) AS unique_restaurant_names
FROM swiggy;
---3. Calculate the overall average price, rounded to 2 decimal places.
SELECT ROUND(AVG(price), 2) AS average_price
FROM swiggy;

---4. Calculate the average price for each city.
SELECT
    city,
    ROUND(AVG(price), 2) AS average_price
FROM swiggy
GROUP BY city
ORDER BY average_price DESC;

---5.Select the top 20 highest-priced restaurants.
SELECT
    city,
    restaurant,
    price,
    avg_ratings
FROM swiggy
ORDER BY price DESC
LIMIT 20;

---6.Which are the top 3 restaurants in each city?
WITH restaurant_rank AS (
    SELECT
        city,
        restaurant,
        avg_ratings,
        total_ratings,
        DENSE_RANK() OVER (
            PARTITION BY city
            ORDER BY avg_ratings DESC,
                     total_ratings DESC
        ) AS restaurant_rank
    FROM swiggy
)
SELECT *
FROM restaurant_rank
WHERE restaurant_rank <= 3
ORDER BY city, restaurant_rank;
---7. Which restaurants outperform their city average ratings?
SELECT
    city,
    restaurant,
    avg_ratings
FROM swiggy s
WHERE avg_ratings > (
    SELECT AVG(s2.avg_ratings)
    FROM swiggy s2
    WHERE s2.city = s.city
)
ORDER BY city, avg_ratings DESC;

---8.Which cuisines are most preferred across cities?
SELECT
    TRIM(cuisine) AS cuisine,
    COUNT(*) AS restaurant_count,
    SUM(total_ratings) AS customer_engagement
FROM swiggy,
LATERAL UNNEST(STRING_TO_ARRAY(food_type, ',')) AS cuisine
GROUP BY TRIM(cuisine)
ORDER BY customer_engagement DESC;

---9. Do higher-priced restaurants receive better ratings?
SELECT
    ROUND(
        CORR(price, avg_ratings)::NUMERIC,
        3
    ) AS price_rating_correlation
FROM swiggy;

---10. Which areas have the highest customer demand?
SELECT
    city,
    area,
    SUM(total_ratings) AS total_customer_engagement
FROM swiggy
GROUP BY city, area
ORDER BY total_customer_engagement DESC
LIMIT 20;
--- 11. Which restaurants provide the best value for money?
SELECT
    city,
    restaurant,
    price,
    avg_ratings,
    ROUND(
        (avg_ratings / NULLIF(price, 0) * 100)::NUMERIC,
        2
    ) AS value_for_money_score
FROM swiggy
WHERE price > 0
ORDER BY value_for_money_score DESC
LIMIT 20;

----12. Which restaurants are hidden gems?
WITH rating_threshold AS (
    SELECT
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY total_ratings) AS median_ratings
    FROM swiggy
)
SELECT
    city,
    restaurant,
    avg_ratings,
    total_ratings,
    price
FROM swiggy, rating_threshold
WHERE avg_ratings >= 4.2
  AND total_ratings < median_ratings
ORDER BY avg_ratings DESC, total_ratings DESC;

---13. How does delivery time impact customer satisfaction?
SELECT
    CASE
        WHEN delivery_time <= 30 THEN '0-30 Minutes'
        WHEN delivery_time <= 45 THEN '31-45 Minutes'
        WHEN delivery_time <= 60 THEN '46-60 Minutes'
        ELSE 'Above 60 Minutes'
    END AS delivery_category,
    COUNT(*) AS restaurant_count,
    ROUND(AVG(avg_ratings), 2) AS average_rating
FROM swiggy
GROUP BY delivery_category
ORDER BY MIN(delivery_time);

---14. Which cities contribute the most to total customer engagement?
SELECT
    city,
    SUM(total_ratings) AS total_engagement
FROM swiggy
GROUP BY city
ORDER BY total_engagement DESC;

-----15. Which restaurants belong to the top 20% by popularity?
WITH popularity AS (
    SELECT
        city,
        restaurant,
        total_ratings,
        NTILE(5) OVER (
            ORDER BY total_ratings DESC
        ) AS popularity_group
    FROM swiggy
)
SELECT
    city,
    restaurant,
    total_ratings
FROM popularity
WHERE popularity_group = 1
ORDER BY total_ratings DESC;