CREATE DATABASE Bike_story
USE Bike_story

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(56),
    last_name VARCHAR(45),
    phone VARCHAR(56),
    email VARCHAR(56),
    street VARCHAR(56),
    city VARCHAR(66),
    state VARCHAR(76),
    zip_code VARCHAR(45)
);

CREATE TABLE Stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(56),
    phone VARCHAR(56),
    email VARCHAR(56),
    street VARCHAR(56),
    city VARCHAR(66),
    state VARCHAR(76),
    zip_code VARCHAR(45)
);
CREATE TABLE Staffs (
    staff_id INT PRIMARY KEY,first_name VARCHAR(56),
    last_name VARCHAR(45),email VARCHAR(56),
    phone VARCHAR(56),active varchar(78), 
    store_id INT,
    manager_id INT NULL,
    CONSTRAINT FK_Staff_Manager FOREIGN KEY (manager_id) REFERENCES Staffs(staff_id),
    CONSTRAINT FK_Staff_Store FOREIGN KEY (store_id) REFERENCES Stores(store_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_status INT,
    order_date DATE,
    required_date DATE,
    shipped_date DATE NULL,  
    store_id INT,
    staff_id INT,
    CONSTRAINT FK_Order_Customer FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    CONSTRAINT FK_Order_Staff FOREIGN KEY (staff_id) REFERENCES Staffs(staff_id),
    CONSTRAINT FK_Order_Store FOREIGN KEY (store_id) REFERENCES Stores(store_id)
);

CREATE TABLE Categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(56)
);

CREATE TABLE Brands (
    brand_id INT PRIMARY KEY,
    brand_name VARCHAR(58)
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(56),
    brand_id INT,
    category_id INT,
    model_year INT,
    list_price DECIMAL(10,2),
    CONSTRAINT FK_Product_Category FOREIGN KEY (category_id) REFERENCES Categories(category_id),
    CONSTRAINT FK_Product_Brand FOREIGN KEY (brand_id) REFERENCES Brands(brand_id)
);

CREATE TABLE Stocks (
    store_id INT,
    product_id INT,
    quantity INT,
    CONSTRAINT PK_Stocks PRIMARY KEY (store_id, product_id),
    CONSTRAINT FK_Stocks_Product FOREIGN KEY (product_id) REFERENCES Products(product_id),
    CONSTRAINT FK_Stocks_Store FOREIGN KEY (store_id) REFERENCES Stores(store_id)
);

CREATE TABLE Order_Items (
    order_id INT,
    item_id INT,
    product_id INT,
    quantity INT,
    list_price DECIMAL(10,2),
    discount DECIMAL(10,2),
    PRIMARY KEY (order_id, item_id),
    CONSTRAINT FK_OrderItem_Order FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    CONSTRAINT FK_OrderItem_Product FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

BULK INSERT Customers
FROM 'C:\Users\Windows 11\Downloads\customers.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT Stores 
FROM 'C:\Users\Windows 11\Downloads\stores.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);
BULK INSERT Staffs
FROM 'C:\Users\Windows 11\Downloads\staffs.csv'
WITH (
    FIRSTROW = 3,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    KEEPNULLS
);

CREATE TABLE Orders_temp (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(50),
    order_date VARCHAR(50),
    required_date VARCHAR(50),
    shipped_date VARCHAR(50),
    store_id VARCHAR(50),
    staff_id VARCHAR(50)
);

BULK INSERT Orders_temp
FROM 'C:\Users\Windows 11\Downloads\orders_fixed.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    KEEPNULLS
);
INSERT INTO Orders (
    order_id,
    customer_id,
    order_status,
    order_date,
    required_date,
    shipped_date,
    store_id,
    staff_id
)
SELECT
    CAST(order_id AS INT),
    CAST(customer_id AS INT),
    CAST(order_status AS INT),
    CAST(order_date AS DATE),
    CAST(required_date AS DATE),
    NULLIF(shipped_date,'') AS DATE,  -- bo‘sh katakni NULL ga aylantiradi
    CAST(store_id AS INT),
    CAST(staff_id AS INT)
FROM Orders_temp;

BULK INSERT Categories
FROM 'C:\Users\Windows 11\Downloads\categories.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT Brands
FROM 'C:\Users\Windows 11\Downloads\brands.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT Products
FROM 'C:\Users\Windows 11\Downloads\products.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT Stocks
FROM 'C:\Users\Windows 11\Downloads\stocks.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT Order_Items
FROM 'C:\Users\Windows 11\Downloads\order_items.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);
-- hisobatlar (views)

CREATE VIEW vw_StoreSalesSummary AS
SELECT 
    s.store_id,
    s.store_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o_items.quantity * o_items.list_price * (1 - o_items.discount)) AS total_revenue,
    SUM(o_items.quantity * o_items.list_price * (1 - o_items.discount)) / COUNT(DISTINCT o.order_id) AS avg_order_value
FROM Orders as o
JOIN Order_Items as o_items ON o.order_id = o_items.order_id
JOIN Stores s ON o.store_id = s.store_id
GROUP BY s.store_id, s.store_name;

--Eng ko‘p sotilgan mahsulotlar
CREATE VIEW vw_TopSellingProducts AS
SELECT 
    p.product_name,
    SUM(oi.quantity) AS total_sold
FROM Order_Items as oi
JOIN Products as p ON oi.product_id = p.product_id
GROUP BY p.product_name

--kam zaxira
CREATE VIEW vw_InventoryStatus AS
SELECT 
    s.store_name,
    p.product_name,
    st.quantity
FROM Stocks as st
JOIN Stores as s ON st.store_id = s.store_id
JOIN Products as p ON st.product_id = p.product_id
WHERE st.quantity < 10;

--daromad bo'yicha xodimlani
CREATE VIEW vw_StaffPerformance AS
SELECT 
    st.staff_id,
    st.first_name,
    st.last_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_revenue
FROM Staffs as st
JOIN Orders as o 
ON st.staff_id = o.staff_id
JOIN Order_Items as oi 
ON o.order_id = oi.order_id
GROUP BY st.staff_id, st.first_name, st.last_name

--shaharlar va statedagi savdo
CREATE VIEW vw_RegionalTrends AS
SELECT 
    st.city,
    st.state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_revenue
FROM Stores as st
JOIN Orders as o ON st.store_id = o.store_id
JOIN Order_Items oi ON o.order_id = oi.order_id
GROUP BY st.city, st.state

--kategoriya bo'yicha
CREATE VIEW vw_SalesByCategory AS
SELECT 
    c.category_id,
    c.category_name,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_revenue
FROM Categories as c
JOIN Products as p ON c.category_id = p.category_id
JOIN Order_Items as oi ON p.product_id = oi.product_id
GROUP BY c.category_id, c.category_name

--Stored Procedures (Minimum 4)

--1 raqamli dokon uchun
CREATE PROCEDURE sp_CalculateStoreKPI
    @store_id INT
AS
BEGIN
    SELECT TOP 1 p.product_name AS TopProduct,
        SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS TotalRevenue,
        COUNT(DISTINCT o.order_id) AS TotalOrders,
        AVG(oi.list_price * (1 - oi.discount)) AS AvgOrderValue
    FROM Orders as  o
    JOIN Order_Items as oi ON o.order_id = oi.order_id
    JOIN Products as  p ON oi.product_id = p.product_id
    WHERE o.store_id = @store_id
    GROUP BY p.product_name
END
--har bir do‘kondagi kam zaxiradagi mahsulotlarni aniqlaydi.
CREATE PROCEDURE sp_GenerateRestockList
AS
BEGIN
    SELECT s.store_id, p.product_name, st.quantity
    FROM Stocks as st
    JOIN Products as  p ON st.product_id = p.product_id
    JOIN Stores as s ON st.store_id = s.store_id
    WHERE st.quantity < 5 
END

-- ikki yil orasidagi savdolarni solishtiradi.
CREATE PROCEDURE sp_CompareSalesYearOverYear
    @year1 INT,
    @year2 INT
AS
BEGIN
    DECLARE @sales1 DECIMAL(18,2)
    DECLARE @sales2 DECIMAL(18,2)

    SELECT @sales1 = SUM(oi.quantity * oi.list_price * (1 - oi.discount))
    FROM Orders o
    JOIN Order_Items oi ON o.order_id = oi.order_id
    WHERE YEAR(o.order_date) = @year1

    SELECT @sales2 = SUM(oi.quantity * oi.list_price * (1 - oi.discount))
    FROM Orders o
    JOIN Order_Items oi ON o.order_id = oi.order_id
    WHERE YEAR(o.order_date) = @year2

    SELECT 
        @year1 AS Year1, @sales1 AS SalesYear1,
        @year2 AS Year2, @sales2 AS SalesYear2,
        CASE WHEN @sales1 = 0 THEN NULL ELSE ((@sales2 - @sales1) / @sales1 * 100) END AS GrowthPercent
END
--malumotlani chiqaradi
CREATE PROCEDURE sp_GetCustomerProfile
    @customer_id INT
AS
BEGIN
    SELECT  TOP 1 p.product_name AS FavoriteProduct,
        c.first_name + ' ' + c.last_name AS CustomerName,
        COUNT(DISTINCT o.order_id) AS TotalOrders,
        SUM(oi.quantity * oi.list_price * (1 - oi.discount))
        AS TotalSpent
        FROM Customers as c
    JOIN Orders as o ON c.customer_id = o.customer_id
    JOIN Order_Items as oi ON o.order_id = oi.order_id
    JOIN Products as  p ON oi.product_id = p.product_id
    WHERE c.customer_id = @customer_id
    GROUP BY c.first_name, c.last_name, p.product_name
END