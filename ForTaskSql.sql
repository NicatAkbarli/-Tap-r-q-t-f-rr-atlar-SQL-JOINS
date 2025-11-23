CREATE DATABASE ForTask

USE ForTask

-- 1) Categories
CREATE TABLE Categories (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL UNIQUE
);

-- 2) Products
CREATE TABLE Products (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    ProductName NVARCHAR(150) NOT NULL,
    Price DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    CategoryId INT NOT NULL,
    CONSTRAINT UQ_ProductName_Category UNIQUE(ProductName, CategoryId),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryId) REFERENCES Categories(Id)
);

-- 3) Customers
CREATE TABLE Customers (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(200) NOT NULL,
    City NVARCHAR(100) NOT NULL
);

-- 4) Orders
CREATE TABLE Orders (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    CustomerId INT NOT NULL,
    OrderDate DATE NOT NULL,
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerId) REFERENCES Customers(Id)
);

-- 5) OrderItems
CREATE TABLE OrderItems (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    OrderId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderId) REFERENCES Orders(Id),
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductId) REFERENCES Products(Id)
);

-- 6) Employees 
CREATE TABLE Employees (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeName NVARCHAR(200) NOT NULL,
    ReportsTo INT NULL,
    CONSTRAINT FK_Employees_Employees FOREIGN KEY (ReportsTo) REFERENCES Employees(Id)
);

-- Categories (4)
INSERT INTO Categories (CategoryName) VALUES
('Electronics'),
('Books'),
('Clothing'),
('Home');

-- Products 
INSERT INTO Products (ProductName, Price, CategoryId) VALUES
('Smartphone X', 799.99, 1),  
('Wireless Headphones', 149.50, 1),
('Programming in C#', 39.99, 2), 
('Cooking 101', 24.00, 2),
('Men T-Shirt', 19.99, 3),
('Ceramic Vase', 45.00, 4);

-- Customers (4)
INSERT INTO Customers (FullName, City) VALUES
('Aysel Məmmədova', 'Bakı'),
('Orxan Əliyev', 'Gəncə'),
('Leyla Rəhimova', 'Sumqayıt'),
('Rəşad Həsənov', 'Bakı'); 

-- Orders
INSERT INTO Orders (CustomerId, OrderDate) VALUES
(1, '2025-10-01'),
(1, '2025-10-15'),
(2, '2025-10-20'),
(3, '2025-11-05'),
(2, '2025-11-10');

-- OrderItems
INSERT INTO OrderItems (OrderId, ProductId, Quantity) VALUES
(1, 1, 1),  
(1, 2, 2),  
(2, 3, 1),  
(2, 5, 3), 
(3, 2, 1),  
(3, 6, 1), 
(4, 4, 2), 
(4, 5, 1),  
(5, 1, 1), 
(5, 3, 2); 

-- Employees 
INSERT INTO Employees (EmployeeName, ReportsTo) VALUES
('Eldar Məmmədov', NULL),
('Nigar Quliyeva', 1),    
('Tural İsmayılov', 1),
('Afaq Əliyeva', 2),      
('Kamran Rzayev', 2),      
('Səbinə Məmmədoğlu', 3);   


--Joinlər:
 
SELECT p.ProductName, p.Price, c.CategoryName
FROM Products p
JOIN Categories c ON p.CategoryId = c.Id;

SELECT cu.FullName, cu.City, o.Id AS OrderId, o.OrderDate
FROM Customers cu
LEFT JOIN Orders o ON cu.Id = o.CustomerId
ORDER BY cu.FullName, o.OrderDate;

SELECT oi.OrderId, p.ProductName, oi.Quantity
FROM OrderItems oi
JOIN Products p ON oi.ProductId = p.Id
ORDER BY oi.OrderId;

SELECT oi.OrderId,
       SUM(oi.Quantity * p.Price) AS TotalAmount
FROM OrderItems oi
JOIN Products p ON oi.ProductId = p.Id
GROUP BY oi.OrderId
ORDER BY oi.OrderId;

SELECT p.ProductName,
       SUM(oi.Quantity) AS TotalQuantity
FROM OrderItems oi
JOIN Products p ON oi.ProductId = p.Id
GROUP BY p.ProductName
ORDER BY SUM(oi.Quantity) DESC
OFFSET 0 ROWS FETCH NEXT 3 ROWS ONLY;  

SELECT cu.Id, cu.FullName, cu.City
FROM Customers cu
LEFT JOIN Orders o ON cu.Id = o.CustomerId
WHERE o.Id IS NULL;

SELECT e.EmployeeName,
       mgr.EmployeeName AS ReportsToEmployee
FROM Employees e
LEFT JOIN Employees mgr ON e.ReportsTo = mgr.Id
ORDER BY e.Id;

SELECT c.CategoryName,
       COUNT(p.Id) AS ProductCount
FROM Categories c
LEFT JOIN Products p ON p.CategoryId = c.Id
GROUP BY c.CategoryName;

SELECT TOP 1 ProductName, Price
FROM Products
ORDER BY Price DESC;

WITH MaxPrice AS (
  SELECT MAX(Price) AS Mx FROM Products
)
SELECT ProductName, Price
FROM Products
WHERE Price = (SELECT Mx FROM MaxPrice);

SELECT cu.FullName,
       ISNULL(SUM(oi.Quantity * p.Price), 0) AS SpentAmount
FROM Customers cu
LEFT JOIN Orders o ON cu.Id = o.CustomerId
LEFT JOIN OrderItems oi ON o.Id = oi.OrderId
LEFT JOIN Products p ON oi.ProductId = p.Id
GROUP BY cu.FullName;

