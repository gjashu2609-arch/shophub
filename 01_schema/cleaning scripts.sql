use shophub ;

-- duplicates 

SELECT customer_unique_id, COUNT(*) as count
FROM customers
GROUP BY customer_unique_id
HAVING COUNT(*) > 1
LIMIT 10;

-- we have duplicates lets remove

DELETE c1
FROM customers c1
INNER JOIN customers c2
WHERE
    c1.customer_unique_id = c2.customer_unique_id
    AND c1.customer_id < c2.customer_id;
    