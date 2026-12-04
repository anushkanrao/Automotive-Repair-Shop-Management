# Automotive Order Repair Management System

## Project Overview

The **Automotive Order Repair Management System** is a SQL-based database project developed using **MySQL** to manage and analyse the operations of an automotive repair workshop.

The project focuses on organizing customer details, vehicle information, repair orders, mechanic records, invoices, and spare parts through a relational database consisting of seven interconnected tables.

SQL queries are used to retrieve meaningful information and generate business insights that support operational management and decision-making.

## Business Problem

Automotive repair workshops manage large amounts of information related to customers, vehicles, mechanics, repair activities, invoices, and spare parts.

Managing this information without a structured database can lead to:

- Difficulty maintaining customer and vehicle records.
- Lack of visibility into vehicle repair history.
- Challenges in monitoring mechanic workload and performance.
- Difficulty tracking unpaid invoices and payment methods.
- Inefficient monitoring of spare parts usage.
- Limited understanding of repair costs and revenue.

## Project Objectives

- Maintain organized customer and vehicle records.
- Track repair orders and repair activities.
- Analyse mechanic workload and performance.
- Monitor invoice status and payment information.
- Identify frequently used spare parts.
- Analyse parts costs across repair orders.
- Improve data accuracy using relational database constraints.
- Support business decisions through SQL analysis.

## Database Design

The project contains seven interconnected tables:

| Table Name | Description |
|---|---|
| `customers` | Stores customer details such as name, email, phone, and city. |
| `vehicles` | Maintains vehicle information associated with customers. |
| `mechanics` | Stores mechanic details, workshop, grade, and hourly rate. |
| `repair_orders` | Records repair activities, assigned mechanics, and labour details. |
| `invoices` | Maintains invoice details, payment status, and payment methods. |
| `parts` | Stores spare-part information and unit prices. |
| `order_parts` | Connects repair orders with spare parts and records quantities used. |

## Entity Relationship (ER) Diagram

The database uses primary keys and foreign keys to establish relationships between tables.

### Relationships

- Customers → Vehicles: One-to-Many
- Vehicles → Repair Orders: One-to-Many
- Customers → Repair Orders: One-to-Many
- Mechanics → Repair Orders: One-to-Many
- Repair Orders → Invoices: One-to-One
- Repair Orders → Order Parts: One-to-Many
- Parts → Order Parts: One-to-Many

The `order_parts` table acts as a bridge table to resolve the many-to-many relationship between repair orders and spare parts.

## SQL Concepts Used

The project demonstrates the application of the following MySQL concepts:

- Database and table creation
- Primary Keys and Foreign Keys
- Data Constraints: NOT NULL and UNIQUE
- SELECT statements
- WHERE and ORDER BY
- GROUP BY and HAVING
- Aggregate Functions: COUNT(), SUM(), AVG(), MAX(), MIN()
- Joins: INNER JOIN and other relevant joins
- Subqueries
- Views
- Common Table Expressions (CTEs)
- Stored Procedures

## Business Analysis and SQL Queries

The project explores different business questions using SQL:

1. Retrieve customers based on their city.
2. Calculate the number of vehicles owned by each customer.
3. Identify vehicle models with the highest number of repair orders.
4. Analyse the number of repair orders handled by each mechanic.
5. Retrieve mechanic details associated with repair orders.
6. Identify repair types with the highest average labour hours.
7. Retrieve invoice details along with repair order information.
8. Identify spare parts with total usage quantities greater than 10.

## Key Business Insights

The SQL analysis helps the workshop understand:

- Customer and vehicle records to identify repeat service customers.
- Common repair and service activities.
- Mechanic workload and repair activity.
- Invoice payment status and payment patterns.
- Frequently used spare parts.
- Spare-part costs across repair orders.
- Missing payment information that may require validation based on invoice status.

These insights can help workshop management improve repair tracking, resource allocation, payment monitoring, and spare-parts management.

## Tools and Technologies

- **Database:** MySQL
- **SQL Environment:** MySQL Workbench
- **Language:** SQL

## Learning Outcomes

Through this project, I gained practical experience in:

- Designing a relational database.
- Creating interconnected tables.
- Implementing primary key and foreign key relationships.
- Writing SQL queries for business analysis.
- Working with joins, subqueries, views, CTEs, and stored procedures.
- Converting structured business data into meaningful insights.

## Conclusion

The Automotive Order Repair Management project demonstrates how MySQL can be used to organize and analyse automotive workshop data through a relational database.

By connecting seven tables and applying SQL concepts, the project provides a structured approach to managing customers, vehicles, repair orders, mechanics, invoices, and spare parts while supporting data-driven business decisions.

---

**Project:** Automotive Order Repair Management  
**Database:** MySQL  
**Developed by:** Anushka Nemmaniwar  
**Batch:** 558
