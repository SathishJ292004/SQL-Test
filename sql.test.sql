CREATE TABLE CUSTOMERS (
   ID INT NOT NULL,
   NAME VARCHAR (20) NOT NULL,
   AGE INT NOT NULL,
   ADDRESS CHAR (25),
   SALARY DECIMAL (18, 2),       
   PRIMARY KEY (ID)
);
INSERT INTO CUSTOMERS VALUES
(1, 'Kaushik', 23, 'Kota', 2000.00),
(2, 'Chaitali', 25, 'Mumbai', 6500.00),
(3, 'Hardik', 27, 'Bhopal', 8500.00),
(4, 'Komal', 22, 'Hyderabad', 4500.00),
(5, 'Muffy', 24, 'Indore', 10000.00);
select * from customers;


CREATE TABLE ORDERS (
   OID INT NOT NULL,
   DATE DATETIME NOT NULL,
   CUSTOMER_ID INT NOT NULL,
   AMOUNT INT NOT NULL,      
   PRIMARY KEY (OID)
);
INSERT INTO ORDERS VALUES
(102, '2009-10-08 00:00:00', 3, 3000),
(100, '2009-10-08 00:00:00', 3, 1500),
(101, '2009-11-20 00:00:00', 2, 1560),
(103, '2008-05-20 00:00:00', 4, 2060);
select * from orders;
-- Triggers:
-- Before inserting a new customer, do not allow SALARY less than 1000.
DELIMITER //
create trigger be_int
before insert on customers
for each row
begin
if new.salary < 1000 then
set new.salary = 1000;
end if;
end //
insert into customers values (6, 'Kumar', 28, 'Chennai', 500);
select * from customers;

-- After a new order is inserted, display the message:
delimiter //
create trigger a_int
after insert on customers
for each row
begin
insert into orders(oid, date, customer_id, amount)
values (new.id, now(), new.id, new.salary);
end //
insert into orders values (104, '2026-06-18 12:30:00', 5, 2500);
select * from orders;

-- Before updating a customer's salary, do not allow the salary to be decreased.
delimiter //
create trigger be_uu
before delete on customers
for each row
begin
if new.salary < old.salary then
signal sqlstate '45000'
set message_text = 'Salary cannot be decreased';
end if;
end //
update customers set salary = 3000 where id = 1;
select * from customers;

-- After updating an order amount, display
delimiter //
create trigger af_uu
after update on orders
for each row
begin
signal sqlstate '01000'
set message_text = 'Order amount updated successfully';
end //
update orders set amount = 3500 where oid = 102;
select * from orders;

-- Before deleting a customer, do not allow deletion if the customer has placed any orders.
delimiter //
create trigger b_d
before delete on customers
for each row
begin
if exists (select 1 from orders where customer_id = old.id) then
signal sqlstate '45000'
set message_text = 'Cannot delete customer: Customer has placed orders';
end if;
end //
delete from customers where id = 7;

-- After deleting an order, display:
delimiter //
create trigger a_d
after delete on orders
for each row
begin
signal sqlstate '01000'
set message_text = 'Order deleted successfully';
end //
delete from orders where oid = 102;

-- Create a procedure that accepts a Customer ID and displays that customer's details.
delimiter //
create procedure customerdetails(in p_id int)
begin
select * from Customers where id = p_id;
end //
call customerdetails(3);
-- Create a procedure that accepts a City name and displays all customers from that city.
delimiter //
create procedure CustomersCity(in p_city varchar(30))
begin
select * from Customers where address = p_city;
end //
call CustomersCity('Delhi');
-- Create a procedure that accepts a Customer ID and returns the customer's salary using an OUT parameter.
delimiter //
create procedure Salary(in p_id int,out p_salary decimal(18,2))
begin
select salary into p_salary from Customers where id = p_id;
end //
call Salary(5,@salary);
select @salary;
-- Create a procedure that returns the total number of customers.
delimiter //
create procedure TotalCustomers()
begin
select count(*) as Total_Customers from Customers;
end //
call TotalCustomers();
-- Create a procedure that accepts a Customer ID and returns the customer's name using an OUT parameter.
delimiter //
create procedure CustomerName(in p_id int,out p_name varchar(30))
begin
select name into p_name from customers where id = p_id;
end //
call CustomerName(4,@name);
select @name;
-- Create a procedure that accepts a Customer ID and returns the total order amount placed by that customer.
delimiter //
create procedure TotalOrder(in p_id int)
begin
select sum(amount) as Total_Order_Amount from orders where customer_id = p_id;
end //
call TotalOrder(3);

-- Find customers whose salary is greater than the average salary of all customers.
select * from customers where salary > (select avg(salary)from customers);
-- Find the customer(s) who have the highest salary.
select * from customers where salary = (select max(salary)from customers);
-- Find the order(s) with the maximum amount.
select * from orders where amount = (select max(amount)from orders);
-- Find customers whose salary is less than the salary of customer 'Hardik'.
select * from customers where salary < (select salary from customers where name = 'Hardik');
-- Find orders placed by the customer named 'Kaushik'.
select * from orders where customer_id = (select id from customers where name = 'Kaushik');
-- Find customers whose salary is equal to the minimum salary.
select * from customers where salary = (select min(salary)from customers);
--  Find customers who have placed orders with an amount greater than 2000.
select * from customers where id IN(select customer_id from orders where amount > 2000);