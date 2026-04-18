use shophub ;


DELIMITER $$

CREATE PROCEDURE calculate_discount(
    IN  p_order_id      VARCHAR(50),
    OUT p_discount_pct  DECIMAL(5,2),
    OUT p_discount_type VARCHAR(50),
    OUT p_final_price   DECIMAL(10,2)
)
BEGIN
    DECLARE v_order_value      DECIMAL(10,2);
    DECLARE v_previous_orders  INT;
    DECLARE v_customer_id      VARCHAR(50);
    DECLARE v_unique_id        VARCHAR(50);

    -- get order value
    SELECT
        ROUND(SUM(payment_value), 2)
    INTO v_order_value
    FROM order_payments
    WHERE order_id = p_order_id;

    -- get customer info
    SELECT
        o.customer_id,
        c.customer_unique_id
    INTO v_customer_id, v_unique_id
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_id = p_order_id;

    -- count previous orders by this customer
    SELECT COUNT(*) - 1
    INTO v_previous_orders
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE c.customer_unique_id = v_unique_id
        AND o.order_status = 'delivered';

    -- apply discount rules (maximum one discount)
    IF v_previous_orders = 0 THEN
        -- new customer: 15% off
        SET p_discount_pct  = 15.00;
        SET p_discount_type = 'New Customer - 15% off';

    ELSEIF v_order_value > 500 THEN
        -- high value order: 10% off
        SET p_discount_pct  = 10.00;
        SET p_discount_type = 'High Value Order - 10% off';

    ELSEIF v_previous_orders >= 5 THEN
        -- loyal customer: 5% off
        SET p_discount_pct  = 5.00;
        SET p_discount_type = 'Loyal Customer - 5% off';

    ELSE
        -- no discount
        SET p_discount_pct  = 0.00;
        SET p_discount_type = 'No Discount';
    END IF;

    -- calculate final price
    SET p_final_price = ROUND(
        v_order_value * (1 - p_discount_pct / 100),
        2
    );

END$$

DELIMITER ;

-- test with a real order
SET @discount_pct  = 0;
SET @discount_type = '';
SET @final_price   = 0;

CALL calculate_discount(
    (SELECT order_id FROM orders LIMIT 1),
    @discount_pct,
    @discount_type,
    @final_price
);

SELECT
    @discount_pct   AS discount_percentage,
    @discount_type  AS discount_reason,
    @final_price    AS final_price;
    
