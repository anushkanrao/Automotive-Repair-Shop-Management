create database order_repairs;
use order_repairs;

CREATE TABLE customers(
    id          INT PRIMARY KEY,
    first_name  VARCHAR(50)  NOT NULL,
    last_name   VARCHAR(50)  NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE,
    phone       VARCHAR(20),
    city        VARCHAR(50)
);
select * from customers;

CREATE TABLE mechanics (
    id           INT PRIMARY KEY,
    first_name   VARCHAR(50) NOT NULL,
    last_name    VARCHAR(50) NOT NULL,
    workshop     VARCHAR(30),
    grade        VARCHAR(20),
    hourly_rate  INT
);
select * from mechanics;

CREATE TABLE parts (
    id          INT PRIMARY KEY,
    part_no     VARCHAR(20) NOT NULL UNIQUE,
    catalogue   VARCHAR(30),
    name        VARCHAR(100) NOT NULL,
    unit_price  DECIMAL(8,2) NOT NULL
);
select * from parts;


CREATE TABLE vehicles (
    id                  INT PRIMARY KEY,
    customer_id         INT NOT NULL,
    make_model          VARCHAR(50),
    plate               VARCHAR(15) UNIQUE,
    vin                 CHAR(17)    UNIQUE,
    model_year          INT,
    fuel                VARCHAR(20),
    first_seen_on       DATE,
    km_at_registration  INT,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);
select * from vehicles;

CREATE TABLE repair_orders (
    id                     INT PRIMARY KEY,
    vehicle_id             INT NOT NULL,
    customer_id            INT NOT NULL,
    mechanic_id            INT NOT NULL,
    opened_on              DATE NOT NULL,
    closed_on              DATE,
    work_type              VARCHAR(30),
    km_since_registration  INT,
    odometer_km            INT,
    labour_hours           DECIMAL(4,1),
    labour_rate            INT,
    labour_charge          DECIMAL(8,2),
    FOREIGN KEY (vehicle_id)  REFERENCES vehicles(id),
    FOREIGN KEY (customer_id) REFERENCES customers(id),
    FOREIGN KEY (mechanic_id) REFERENCES mechanics(id)
);
select * from repair_orders;

CREATE TABLE invoices(
    id               INT PRIMARY KEY,
    repair_order_id  INT NOT NULL UNIQUE,
    invoice_no       VARCHAR(20) NOT NULL UNIQUE,
    issued_on        DATE NOT NULL,
    labour_charge    DECIMAL(8,2),
    vat_rate         DECIMAL(3,2),
    status           VARCHAR(10),
    paid_on          DATE,
    payment_method   VARCHAR(20) NULL,
    FOREIGN KEY (repair_order_id) REFERENCES repair_orders(id));
    
select * from invoices;

CREATE TABLE order_parts (
    id               INT PRIMARY KEY,
    repair_order_id  INT NOT NULL,
    part_id          INT NOT NULL,
    quantity         INT NOT NULL,
    unit_price       DECIMAL(8,2),
    line_total       DECIMAL(10,2),
    FOREIGN KEY (repair_order_id) REFERENCES repair_orders(id),
    FOREIGN KEY (part_id)         REFERENCES parts(id)
);
select * from order_parts;


-- 1: Customers and Vehicles
-- 1.List all customers who live in Houston, showing their first name, last name and email.
-- Basic Query
SELECT first_name, last_name, email
FROM customers
WHERE city = 'Houston';

-- Using Clauses
SELECT first_name, last_name, email
FROM customers
WHERE city LIKE 'Houston';


-- Using Subquery
SELECT first_name, last_name, email
FROM customers
WHERE id IN (
    SELECT id
    FROM customers
    WHERE city = 'Houston'
);

-- Using View
CREATE OR REPLACE VIEW houston_customers AS
SELECT first_name, last_name, email
FROM customers
WHERE city = 'Houston';
SELECT * FROM houston_customers;

-- 2.How many vehicles does each customer own? Show the customer id and the count.
-- basic query
SELECT id, COUNT(*) AS vehicle_count
FROM vehicles
GROUP BY id;

-- using view
CREATE OR REPLACE VIEW customer_vehicle_count AS
SELECT customer_id, COUNT(*) AS vehicle_count
FROM vehicles
GROUP BY customer_id;

SELECT * FROM customer_vehicle_count;

-- using subquery
SELECT DISTINCT id,
       (SELECT COUNT(*)
        FROM vehicles v2
        WHERE v2.id = v1.id) AS vehicle_count
FROM vehicles v1;

-- using cte
WITH vehicle_count AS (
    SELECT id, COUNT(*) AS total
    FROM vehicles
    GROUP BY id
)
SELECT id, total AS vehicle_count
FROM vehicle_count;

-- 3. Which fuel type is the most common among vehicles?
-- basic query
SELECT fuel, COUNT(*) AS total
FROM vehicles
GROUP BY fuel
ORDER BY total DESC
LIMIT 1;

-- using subquery
SELECT fuel, COUNT(*) AS total
FROM vehicles
GROUP BY fuel
HAVING COUNT(*) = (
    SELECT MAX(fuel_count)
    FROM (
        SELECT COUNT(*) AS fuel_count
        FROM vehicles
        GROUP BY fuel
    ) AS fuel_summary
);

-- using derived table
SELECT *
FROM (
    SELECT fuel, COUNT(*) AS total
    FROM vehicles
    GROUP BY fuel
) AS fuel_summary
ORDER BY total DESC
LIMIT 1;

-- using cte
WITH fuel_summary AS (
    SELECT fuel, COUNT(*) AS total
    FROM vehicles
    GROUP BY fuel
)
SELECT *
FROM fuel_summary
WHERE total = (SELECT MAX(total) FROM fuel_summary);

-- 4. Show each vehicle's make_model and plate along with its owner's full name.
-- basic query
SELECT v.make_model, v.plate,
       CONCAT(c.first_name, ' ', c.last_name) AS owner_name
FROM vehicles v
INNER JOIN customers c
ON v.id = c.id;

-- using subquery
SELECT make_model, plate,
       (SELECT CONCAT(first_name, ' ', last_name)
        FROM customers c
        WHERE c.id = v.id) AS owner_name
FROM vehicles v;

-- using view
CREATE OR REPLACE VIEW vehicle_owner AS
SELECT v.make_model, v.plate,
       CONCAT(c.first_name, ' ', c.last_name) AS owner_name
FROM vehicles v
INNER JOIN customers c
ON v.id = c.id;

SELECT * FROM vehicle_owner;

-- using derived table
SELECT v.make_model, v.plate, c.owner_name
FROM vehicles v
JOIN (
    SELECT id,
           CONCAT(first_name, ' ', last_name) AS owner_name
    FROM customers
) AS c
ON v.id = c.id;

-- 2: Repair Orders and Mechanics
-- 1. List all repair orders with work_type = 'brakes', showing opened_on and labour_hours.
-- basic query
SELECT opened_on, labour_hours
FROM repair_orders
WHERE work_type = 'brakes';

-- using clauses
SELECT opened_on, labour_hours
FROM repair_orders
WHERE work_type LIKE 'brakes';

-- using subquery
SELECT opened_on, labour_hours
FROM repair_orders
WHERE id IN (
    SELECT id
    FROM repair_orders
    WHERE work_type = 'brakes');
    
-- using view
CREATE OR REPLACE VIEW brake_repairs AS
SELECT opened_on, labour_hours
FROM repair_orders
WHERE work_type = 'brakes';

SELECT * FROM brake_repairs;

-- 2. How many repair orders does each mechanic handle? Show mechanic_id and count.
-- basic query
SELECT mechanic_id, COUNT(*) AS repair_count
FROM repair_orders
GROUP BY mechanic_id;

-- using clauses
SELECT mechanic_id, COUNT(*) AS repair_count
FROM repair_orders
GROUP BY mechanic_id
HAVING COUNT(*) > 0;

-- using subquery
SELECT DISTINCT mechanic_id,
       (SELECT COUNT(*)
        FROM repair_orders r2
        WHERE r2.mechanic_id = r1.mechanic_id) AS repair_count
FROM repair_orders r1;

-- using stored procedure
DELIMITER //

CREATE PROCEDURE mechanic_repair_count()
BEGIN
    SELECT mechanic_id, COUNT(*) AS repair_count
    FROM repair_orders
    GROUP BY mechanic_id;
END //

DELIMITER ;

CALL mechanic_repair_count();

-- 3. What is the average labour_hours for each work_type?
-- basic query
SELECT work_type, AVG(labour_hours) AS average_hours
FROM repair_orders
GROUP BY work_type;

-- using view
CREATE OR REPLACE VIEW average_labour_by_work AS
SELECT work_type, AVG(labour_hours) AS average_hours
FROM repair_orders
GROUP BY work_type;

SELECT * FROM average_labour_by_work;

-- using subquery
SELECT DISTINCT work_type,
       (SELECT AVG(labour_hours)
        FROM repair_orders r2
        WHERE r2.work_type = r1.work_type) AS average_hours
FROM repair_orders r1;

-- using cte
WITH labour_summary AS (
    SELECT work_type, AVG(labour_hours) AS average_hours
    FROM repair_orders
    GROUP BY work_type
)
SELECT * FROM labour_summary;


-- 4. Show each repair_order_id with the full name and grade of the mechanic who handled it.
-- basic query
SELECT r.id,
       CONCAT(m.first_name, ' ', m.last_name) AS mechanic_name,
       m.grade
FROM repair_orders r
INNER JOIN mechanics m
ON r.mechanic_id = m.id;

-- using subquery
SELECT id,
       (SELECT CONCAT(first_name, ' ', last_name)
        FROM mechanics m
        WHERE m.id = r.mechanic_id) AS mechanic_name,
       (SELECT grade
        FROM mechanics m
        WHERE m.id = r.mechanic_id) AS grade
FROM repair_orders r;

-- using view
CREATE OR REPLACE VIEW repair_mechanic_details AS
SELECT r.id,
       CONCAT(m.first_name, ' ', m.last_name) AS mechanic_name,
       m.grade
FROM repair_orders r
JOIN mechanics m
ON r.mechanic_id = m.id;

SELECT * FROM repair_mechanic_details;

-- using derived table
SELECT r.id, m.mechanic_name, m.grade
FROM repair_orders r
JOIN (
    SELECT id,
           CONCAT(first_name, ' ', last_name) AS mechanic_name,
           grade
    FROM mechanics
) AS m
ON r.mechanic_id = m.id;


-- 5. Which mechanics have handled more repair orders than the average mechanic?
-- basic query
SELECT mechanic_id, COUNT(*) AS repair_count
FROM repair_orders
GROUP BY mechanic_id
HAVING COUNT(*) > (
    SELECT AVG(repair_count)
    FROM (
        SELECT mechanic_id, COUNT(*) AS repair_count
        FROM repair_orders
        GROUP BY mechanic_id
    ) AS mechanic_summary
);

-- using subquery
SELECT mechanic_id, COUNT(*) AS repair_count
FROM repair_orders
GROUP BY mechanic_id
HAVING COUNT(*) > (
    SELECT AVG(total)
    FROM (
        SELECT COUNT(*) AS total
        FROM repair_orders
        GROUP BY mechanic_id
    ) AS counts
);

-- using cte
WITH mechanic_summary AS (
    SELECT mechanic_id, COUNT(*) AS repair_count
    FROM repair_orders
    GROUP BY mechanic_id
)
SELECT *
FROM mechanic_summary
WHERE repair_count > (
    SELECT AVG(repair_count)
    FROM mechanic_summary
);

-- using stored procedure
DELIMITER //

CREATE PROCEDURE mechanics_above_average()
BEGIN
    SELECT mechanic_id, COUNT(*) AS repair_count
    FROM repair_orders
    GROUP BY mechanic_id
    HAVING COUNT(*) > (
        SELECT AVG(total)
        FROM (
            SELECT COUNT(*) AS total
            FROM repair_orders
            GROUP BY mechanic_id
        ) AS counts
    );
END //

DELIMITER ;

CALL mechanics_above_average();


-- 3: Invoices and Payments
-- 1. List all invoices with status = 'paid', showing invoice_no and issued_on.
-- basic query
select * from invoicess;
SELECT invoice_no, issued_on
FROM invoices
WHERE status = 'paid';

-- using subquery
SELECT invoice_no, issued_on
FROM invoices
WHERE id IN (
    SELECT id
    FROM invoices
    WHERE status = 'paid');
    
-- using view
CREATE OR REPLACE VIEW open_invoices AS
SELECT invoice_no, issued_on
FROM invoices
WHERE status = 'paid';

SELECT * FROM open_invoices;

-- using cte
WITH open_invoices AS (
    SELECT invoice_no, issued_on
    FROM invoices
    WHERE status = 'paid'
)
SELECT * FROM open_invoices;

-- 2. How many invoices were paid with each payment_method?
-- basic query
SELECT payment_method, COUNT(*) AS total_invoices
FROM invoices
WHERE status = 'paid'
GROUP BY payment_method;

-- using clauses
SELECT payment_method, COUNT(*) AS total_invoices
FROM invoices
WHERE status = 'paid'
GROUP BY payment_method
HAVING COUNT(*) > 0;

-- using view
CREATE OR REPLACE VIEW paid_invoice_methods AS
SELECT payment_method, COUNT(*) AS total_invoices
FROM invoices
WHERE status = 'paid'
GROUP BY payment_method;

SELECT * FROM paid_invoice_methods;

-- using cte
WITH payment_summary AS (
    SELECT payment_method, COUNT(*) AS total_invoices
    FROM invoices
    WHERE status = 'paid'
    GROUP BY payment_method
)
SELECT * FROM payment_summary;

-- 4. Show each invoice_no with the work_type and opened_on date of its repair order.
-- basic query
SELECT i.invoice_no, r.work_type, r.opened_on
FROM invoices i
INNER JOIN repair_orders r
ON i.repair_order_id = r.id;

-- using subquery
SELECT invoice_no,
       (SELECT work_type
        FROM repair_orders r
        WHERE r.id = i.repair_order_id) AS work_type,
       (SELECT opened_on
        FROM repair_orders r
        WHERE r.id = i.repair_order_id) AS opened_on
FROM invoices i;

-- using cte
WITH repair_details AS (
    SELECT id, work_type, opened_on
    FROM repair_orders
)
SELECT i.invoice_no, r.work_type, r.opened_on
FROM invoices i
JOIN repair_details r
ON i.repair_order_id = r.id;

-- using stored procedure
DELIMITER //

CREATE PROCEDURE invoice_repair_details()
BEGIN
    SELECT i.invoice_no,
           r.work_type,
           r.opened_on
    FROM invoices i
    INNER JOIN repair_orders r
    ON i.repair_order_id = r.id;
END //

DELIMITER ;

CALL invoice_repair_details();

-- 5. Which invoices have a labour_charge higher than the average labour_charge?
-- basic query
SELECT invoice_no, labour_charge
FROM invoices
WHERE labour_charge > (
    SELECT AVG(labour_charge)
    FROM invoices);
    
-- using subquery
SELECT invoice_no, labour_charge
FROM invoices
WHERE labour_charge > (
    SELECT AVG(labour_charge)
    FROM invoices
    WHERE labour_charge IS NOT NULL);

-- using derived table
SELECT i.invoice_no, i.labour_charge
FROM invoices i
CROSS JOIN (
    SELECT AVG(labour_charge) AS avg_charge
    FROM invoices
) AS a
WHERE i.labour_charge > a.avg_charge;

-- using cte
WITH average_charge AS (
    SELECT AVG(labour_charge) AS avg_charge
    FROM invoices
)
SELECT invoice_no, labour_charge
FROM invoices
WHERE labour_charge > (
    SELECT avg_charge
    FROM average_charge);
    

-- 4: Parts and Order Parts
-- 1. List all parts whose unit_price is more than 30, showing name and price.
-- basic query
SELECT name, unit_price
FROM parts
WHERE unit_price > 30;

-- using clauses
SELECT name, unit_price
FROM parts
GROUP BY id, name, unit_price
HAVING unit_price > 30;

-- using subquery
SELECT name, unit_price
FROM parts
WHERE id IN (
    SELECT id
    FROM parts
    WHERE unit_price > 30);
    
-- using views
CREATE OR REPLACE VIEW expensive_parts AS
SELECT name, unit_price
FROM parts
WHERE unit_price > 30;

SELECT * FROM expensive_parts;

-- 2. What is the total quantity used for each part_id in order_parts?
-- basic query
SELECT id, SUM(quantity) AS total_quantity
FROM order_parts
GROUP BY id;

-- using subquery
SELECT DISTINCT id,
       (SELECT SUM(quantity)
        FROM order_parts op2
        WHERE op2.id = op1.id) AS total_quantity
FROM order_parts op1;

-- using cte
WITH quantity_summary AS (
    SELECT id, SUM(quantity) AS total_quantity
    FROM order_parts
    GROUP BY id
)
SELECT * FROM quantity_summary;

-- using stored procedure
DELIMITER //

CREATE PROCEDURE parts_quantity_summary()
BEGIN
    SELECT id, SUM(quantity) AS total_quantity
    FROM order_parts
    GROUP BY id;
END //

DELIMITER ;

CALL parts_quantity_summary();

-- 3. Which repair orders used more than 3 different parts? Show repair_order_id and count.
-- basic query
SELECT repair_order_id,
       COUNT(DISTINCT id) AS part_count
FROM order_parts
GROUP BY repair_order_id
HAVING COUNT(DISTINCT id) > 3;

-- using derived table
SELECT *
FROM (
    SELECT repair_order_id,
           COUNT(DISTINCT id) AS part_count
    FROM order_parts
    GROUP BY repair_order_id
) AS part_summary
WHERE part_count > 3;

-- using cte
WITH part_summary AS (
    SELECT repair_order_id,
           COUNT(DISTINCT id) AS part_count
    FROM order_parts
    GROUP BY repair_order_id
)
SELECT *
FROM part_summary
WHERE part_count > 3;

-- using stored procedure
DELIMITER //

CREATE PROCEDURE repair_orders_multiple_parts()
BEGIN
    SELECT repair_order_id,
           COUNT(DISTINCT id) AS part_count
    FROM order_parts
    GROUP BY repair_order_id
    HAVING COUNT(DISTINCT id) > 3;
END //

DELIMITER ;

CALL repair_orders_multiple_parts();

-- 4. Show each order_parts row with the part name and line_total.
-- basic query
SELECT op.*, p.name, op.line_total
FROM order_parts op
INNER JOIN parts p
ON op.part_id = p.id;

-- using subquery
SELECT op.*,
       (SELECT name
        FROM parts p
        WHERE p.id = op.part_id) AS part_name,
       op.line_total
FROM order_parts op;

-- using view
CREATE OR REPLACE VIEW order_parts_details AS
SELECT
    op.*,
    p.name AS part_name
FROM order_parts op
JOIN parts p
ON op.part_id = p.id;

SELECT * FROM order_parts_details;

-- using cte
WITH part_details AS (
    SELECT id, name AS part_name
    FROM parts
)
SELECT op.*, p.part_name, op.line_total
FROM order_parts op
JOIN part_details p
ON op.part_id = p.id;

-- 5. Which parts are used most frequently in repair orders?
-- basic query
SELECT
    p.id,
    p.name AS part_name,
    SUM(op.quantity) AS total_quantity_used
FROM parts p
JOIN order_parts op
ON p.id = op.part_id
GROUP BY p.id, p.name
ORDER BY total_quantity_used DESC;

-- using subquery
SELECT
    p.id,
    p.name AS part_name,
    (
        SELECT SUM(op.quantity)
        FROM order_parts op
        WHERE op.part_id = p.id
    ) AS total_quantity_used
FROM parts p
WHERE p.id IN (
    SELECT part_id
    FROM order_parts)
ORDER BY total_quantity_used DESC;

-- using view
CREATE OR REPLACE VIEW frequently_used_parts AS
SELECT
    p.id,
    p.name AS part_name,
    SUM(op.quantity) AS total_quantity_used
FROM parts p
JOIN order_parts op
ON p.id = op.part_id
GROUP BY p.id, p.name;
SELECT *
FROM frequently_used_parts
ORDER BY total_quantity_used DESC;

-- using cte
WITH part_usage AS (
    SELECT
        part_id,
        SUM(quantity) AS total_quantity_used
    FROM order_parts
    GROUP BY part_id
)
SELECT
    p.name AS part_name,
    pu.total_quantity_used
FROM part_usage pu
JOIN parts p
ON pu.part_id = p.id
ORDER BY pu.total_quantity_used DESC;

-- 6. Which repair orders have the highest total parts cost?
-- basic query
SELECT
    repair_order_id,
    SUM(line_total) AS total_parts_cost
FROM order_parts
GROUP BY repair_order_id
ORDER BY total_parts_cost DESC;

-- using subquery
SELECT
    repair_order_id,
    SUM(line_total) AS total_parts_cost
FROM order_parts
GROUP BY repair_order_id
HAVING SUM(line_total) > (
    SELECT AVG(order_cost)
    FROM (
        SELECT
            repair_order_id,
            SUM(line_total) AS order_cost
        FROM order_parts
        GROUP BY repair_order_id
    ) AS repair_costs
)
ORDER BY total_parts_cost DESC;

-- using views
CREATE OR REPLACE VIEW repair_order_parts_cost AS
SELECT
    repair_order_id,
    SUM(line_total) AS total_parts_cost
FROM order_parts
GROUP BY repair_order_id;

select * from repair_order_parts_cost  order by total_parts_cost desc;

-- using cte
WITH repair_costs AS (
    SELECT
        repair_order_id,
        SUM(line_total) AS total_parts_cost
    FROM order_parts
    GROUP BY repair_order_id
)
SELECT
    repair_order_id,
    total_parts_cost
FROM repair_costs
ORDER BY total_parts_cost DESC;
