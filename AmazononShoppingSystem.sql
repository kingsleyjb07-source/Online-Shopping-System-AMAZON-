CREATE DATABASE OnlineShoppingSystem;
USE OnlineShoppingSystem;
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Email VARCHAR(100) UNIQUE,
    PhoneNumber VARCHAR(20),
    Address VARCHAR(255)
);
#This stores the customer details and contact information having CustomerID as PRIMARY KEY

CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY AUTO_INCREMENT,
    CategoryName VARCHAR(100),
    Description VARCHAR(255)
);
#This Stores Product Categories having CategoryID as PRIMARY KEY

CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY AUTO_INCREMENT,
    SupplierName VARCHAR(100),
    ContactEmail VARCHAR(100),
    PhoneNumber VARCHAR(20),
    Country VARCHAR(50)
);
#This Stores Vendor or Suppliers information having SupplierID as PRIMARY KEY

CREATE TABLE Products (
    ProductID INT PRIMARY KEY AUTO_INCREMENT,
    ProductName VARCHAR(100),
    Price DECIMAL(10,2),
    StockQuantity INT,
    CategoryID INT,
    SupplierID INT,
    
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID),
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
);
#This bridges the relationshipship between Products belonoging to categories and Products supplied by supplier

CREATE TABLE Orders (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT,
    OrderDate DATE,
    TotalAmount DECIMAL(10,2),
    OrderStatus VARCHAR(50),

    FOREIGN KEY (CustomerID)
    REFERENCES Customers(CustomerID)
);
#This establishes the relationship that one customer can place many orders.Where OrderID is the PRIMARY KEY

CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    UnitPrice DECIMAL(10,2),

    FOREIGN KEY (OrderID)
    REFERENCES Orders(OrderID),

    FOREIGN KEY (ProductID)
    REFERENCES Products(ProductID)
);
#A brigde table is created to link orders and products.Where OrderDetailsID is the PRIMAY KEY

CREATE TABLE Payments (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT,
    PaymentDate DATE,
    PaymentMethod VARCHAR(50),
    PaymentStatus VARCHAR(50),
    AmountPaid DECIMAL(10,2),

    FOREIGN KEY (OrderID)
    REFERENCES Orders(OrderID)
);


#---------------STORED PROCEDURES--------
DELIMITER $$

CREATE PROCEDURE GetCustomerOrders(IN p_CustomerID INT)
BEGIN
    SELECT 
        c.CustomerID,
        CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
        o.OrderID,
        o.OrderDate,
        o.TotalAmount
    FROM Customers c
    JOIN Orders o
        ON c.CustomerID = o.CustomerID
    WHERE c.CustomerID = p_CustomerID;
END $$

DELIMITER ;

#------------CALL PROCEDURE---------------
CALL GetCustomerOrders(1);





#-------------------------INSERT INTO-----------------
INSERT INTO Customers
(CustomerID, FirstName, LastName, Email, PhoneNumber)
VALUES
(6, 'Michael', 'Brown', 'michael@email.com', '+49123456789');


#-----------QUERY FOR PRINTING ALL TABLES--------

SELECT * FROM Customers;
SELECT * FROM Categories;
SELECT * FROM Suppliers;
SELECT * FROM Products;
SELECT * FROM Orders;
SELECT * FROM OrderDetails;
SELECT * FROM Payments;

#This table is created to track Payment information where PaymentID is made the PRIMARY KEY

#-----------------------------TASK 2------------------------------------------------------------------#

INSERT INTO Customers 
(FirstName, LastName, Email, PhoneNumber, Address)
VALUES
('John', 'Smith', 'johnsmith@gmail.com', '0156789123', 'Berlin, Germany'),
('Sarah', 'Johnson', 'sarahj@gmail.com', '0176543210', 'Munich, Germany'),
('Michael', 'Brown', 'michaelb@gmail.com', '0165432198', 'Hamburg, Germany'),
('Emma', 'Williams', 'emmaw@gmail.com', '0198765432', 'Frankfurt, Germany'),
('Daniel', 'Miller', 'danielm@gmail.com', '0187654321', 'Cologne, Germany');


INSERT INTO Categories
(CategoryName, Description)
VALUES
('Electronics', 'Electronic devices and gadgets'),
('Fashion', 'Clothing and accessories'),
('Home Appliances', 'Appliances for household use'),
('Sports', 'Sportswear and fitness products'),
('Books', 'Educational and entertainment books');

INSERT INTO Suppliers
(SupplierName, ContactEmail, PhoneNumber, Country)
VALUES
('TechWorld Ltd', 'techworld@gmail.com', '030123456', 'Germany'),
('FashionHub', 'fashionhub@gmail.com', '040987654', 'France'),
('HomeStore', 'homestore@gmail.com', '050112233', 'Germany'),
('SportZone', 'sportzone@gmail.com', '060223344', 'Netherlands'),
('BookHouse', 'bookhouse@gmail.com', '070334455', 'United Kingdom');

INSERT INTO Products
(ProductName, Price, StockQuantity, CategoryID, SupplierID)
VALUES
('Laptop', 899.99, 20, 1, 1),
('Wireless Headphones', 120.50, 50, 1, 1),
('Sneakers', 75.99, 35, 2, 2),
('Microwave Oven', 250.00, 15, 3, 3),
('Football', 30.00, 40, 4, 4);

INSERT INTO Orders
(CustomerID, OrderDate, TotalAmount, OrderStatus)
VALUES
(1, '2026-05-01', 1020.49, 'Completed'),
(2, '2026-05-03', 75.99, 'Pending'),
(3, '2026-05-05', 250.00, 'Completed'),
(4, '2026-05-08', 30.00, 'Shipped'),
(5, '2026-05-10', 120.50, 'Completed');

INSERT INTO OrderDetails
(OrderID, ProductID, Quantity, UnitPrice)
VALUES
(1, 1, 1, 899.99),
(1, 2, 1, 120.50),
(2, 3, 1, 75.99),
(3, 4, 1, 250.00),
(4, 5, 1, 30.00);

INSERT INTO Payments
(OrderID, PaymentDate, PaymentMethod, PaymentStatus, AmountPaid)
VALUES
(1, '2026-05-01', 'Credit Card', 'Paid', 1020.49),
(2, '2026-05-03', 'PayPal', 'Pending', 75.99),
(3, '2026-05-05', 'Bank Transfer', 'Paid', 250.00),
(4, '2026-05-08', 'Credit Card', 'Paid', 30.00),
(5, '2026-05-10', 'Debit Card', 'Paid', 120.50);

SELECT * FROM Customers;
SELECT * FROM Products;
SELECT * FROM Orders;



#------------------------------VIEWS---------------------------------#
#View 1: Customer Order Summary
CREATE VIEW CustomerOrderSummary AS
SELECT 
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    COUNT(o.OrderID) AS TotalOrders,
    SUM(o.TotalAmount) AS TotalSpent
FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, CustomerName;

#---------View CustomerOrderSummary----------
SELECT * FROM CustomerOrderSummary;


#View 2: Sales Performance View
CREATE VIEW MonthlySalesTrend AS
SELECT
    MONTH(OrderDate) AS MonthNumber,
    SUM(TotalAmount) AS MonthlySales
FROM Orders
GROUP BY MONTH(OrderDate);


#---------View Sales Performance View----------
SELECT * FROM MonthlySalesTrend;


#---------------------------TASK 3------------------------------#
#Query 1 — JOIN + GROUP BY
SELECT 
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    COUNT(o.OrderID) AS NumberOfOrders
FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, CustomerName
ORDER BY NumberOfOrders DESC;

#Query 2 — CASE STATEMENT
SELECT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    SUM(o.TotalAmount) AS TotalSpent,

    CASE
        WHEN SUM(o.TotalAmount) > 500 THEN 'High Spender'
        WHEN SUM(o.TotalAmount) BETWEEN 100 AND 500 THEN 'Medium Spender'
        ELSE 'Low Spender'
    END AS SpendingCategory

FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerID

GROUP BY c.CustomerID, CustomerName;

#Query 3 — WINDOW FUCTION
SELECT
    p.ProductID,
    p.ProductName,
    SUM(od.Quantity * od.UnitPrice) AS TotalSales,

    RANK() OVER (
        ORDER BY SUM(od.Quantity * od.UnitPrice) DESC
    ) AS ProductRank

FROM Products p
JOIN OrderDetails od
ON p.ProductID = od.ProductID

GROUP BY p.ProductID, p.ProductName;


#--------------------------------TASK 5------------------------------#
#Original Query
SELECT 
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    COUNT(o.OrderID) AS NumberOfOrders
FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, CustomerName
ORDER BY NumberOfOrders DESC;

#SQL for Improvement
CREATE INDEX idx_customerid
ON Orders(CustomerID);

 

