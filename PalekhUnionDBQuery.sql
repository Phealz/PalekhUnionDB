SET NOCOUNT ON;
GO

IF DB_ID(N'PalekhUnionDB') IS NOT NULL
BEGIN
    ALTER DATABASE PalekhUnionDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE PalekhUnionDB;
END
GO

CREATE DATABASE PalekhUnionDB;
GO

USE PalekhUnionDB;
GO

-- 1. Справочники
CREATE TABLE Roles (
    RoleId int IDENTITY(1,1) NOT NULL,
    RoleName nvarchar(50) NOT NULL,
    CONSTRAINT PK_Roles PRIMARY KEY (RoleId),
    CONSTRAINT UQ_Roles_RoleName UNIQUE (RoleName)
);

CREATE TABLE Categories (
    CategoryId int IDENTITY(1,1) NOT NULL,
    CategoryName nvarchar(100) NOT NULL,
    CONSTRAINT PK_Categories PRIMARY KEY (CategoryId),
    CONSTRAINT UQ_Categories_CategoryName UNIQUE (CategoryName)
);

CREATE TABLE Sizes (
    SizeId int IDENTITY(1,1) NOT NULL,
    SizeValue nvarchar(20) NOT NULL,
    SizeType nvarchar(50) NOT NULL,
    CONSTRAINT PK_Sizes PRIMARY KEY (SizeId),
    CONSTRAINT UQ_Sizes_Value_Type UNIQUE (SizeValue, SizeType)
);

CREATE TABLE Clients (
    ClientId int IDENTITY(1,1) NOT NULL,
    LastName nvarchar(50) NOT NULL,
    FirstName nvarchar(50) NOT NULL,
    MiddleName nvarchar(50) NULL,
    CONSTRAINT PK_Clients PRIMARY KEY (ClientId)
);

-- 2. Зависимые таблицы
CREATE TABLE Users (
    UserId int IDENTITY(1,1) NOT NULL,
    LastName nvarchar(50) NOT NULL,
    FirstName nvarchar(50) NOT NULL,
    MiddleName nvarchar(50) NULL,
    Login nvarchar(50) NOT NULL,
    RoleId int NOT NULL,
    CONSTRAINT PK_Users PRIMARY KEY (UserId),
    CONSTRAINT UQ_Users_Login UNIQUE (Login),
    CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleId)
        REFERENCES Roles (RoleId)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE Subcategories (
    SubcategoryId int IDENTITY(1,1) NOT NULL,
    SubcategoryName nvarchar(100) NOT NULL,
    CategoryId int NOT NULL,
    CONSTRAINT PK_Subcategories PRIMARY KEY (SubcategoryId),
    CONSTRAINT UQ_Subcategories_Name_Category UNIQUE (CategoryId, SubcategoryName),
    CONSTRAINT FK_Subcategories_Categories FOREIGN KEY (CategoryId)
        REFERENCES Categories (CategoryId)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE Products (
    ProductId int IDENTITY(1,1) NOT NULL,
    ProductName nvarchar(150) NOT NULL,
    Manufacturer nvarchar(100) NOT NULL,
    CategoryId int NOT NULL,
    SubcategoryId int NOT NULL,
    Composition nvarchar(200) NULL,
    Description nvarchar(max) NULL,
    ImagePath nvarchar(260) NULL,
    Price decimal(18,2) NOT NULL,
    CONSTRAINT PK_Products PRIMARY KEY (ProductId),
    CONSTRAINT CK_Products_Price CHECK (Price >= 0),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryId)
        REFERENCES Categories (CategoryId)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Products_Subcategories FOREIGN KEY (SubcategoryId)
        REFERENCES Subcategories (SubcategoryId)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE ProductItems (
    ProductItemId int IDENTITY(1,1) NOT NULL,
    ProductId int NOT NULL,
    SizeId int NOT NULL,
    Quantity int NOT NULL,
    CONSTRAINT PK_ProductItems PRIMARY KEY (ProductItemId),
    CONSTRAINT UQ_ProductItems_Product_Size UNIQUE (ProductId, SizeId),
    CONSTRAINT CK_ProductItems_Quantity CHECK (Quantity >= 0),
    CONSTRAINT FK_ProductItems_Products FOREIGN KEY (ProductId)
        REFERENCES Products (ProductId)
        ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT FK_ProductItems_Sizes FOREIGN KEY (SizeId)
        REFERENCES Sizes (SizeId)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE Orders (
    OrderId int IDENTITY(1,1) NOT NULL,
    OrderNumber nvarchar(20) NOT NULL,
    OrderDate date NOT NULL,
    ClientId int NOT NULL,
    CONSTRAINT PK_Orders PRIMARY KEY (OrderId),
    CONSTRAINT UQ_Orders_OrderNumber UNIQUE (OrderNumber),
    CONSTRAINT FK_Orders_Clients FOREIGN KEY (ClientId)
        REFERENCES Clients (ClientId)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);

-- 3. Состав заказа
CREATE TABLE OrderItems (
    OrderItemId int IDENTITY(1,1) NOT NULL,
    OrderId int NOT NULL,
    ProductItemId int NOT NULL,
    Quantity int NOT NULL,
    UnitPrice decimal(18,2) NOT NULL,
    CONSTRAINT PK_OrderItems PRIMARY KEY (OrderItemId),
    CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_OrderItems_UnitPrice CHECK (UnitPrice >= 0),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderId)
        REFERENCES Orders (OrderId)
        ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT FK_OrderItems_ProductItems FOREIGN KEY (ProductItemId)
        REFERENCES ProductItems (ProductItemId)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

-- =============================================
-- Наполнение демонстрационными данными
-- =============================================

INSERT INTO Roles (RoleName) VALUES
(N'Неавторизированный'), -- 1
(N'Сотрудник'),          -- 2
(N'Менеджер'),           -- 3
(N'Администратор');      -- 4

INSERT INTO Users (LastName, FirstName, MiddleName, Login, RoleId) VALUES
(N'Иванов',     N'Пётр',     N'Сергеевич',   N'admin1',   4),
(N'Смирнова',   N'Анна',     N'Викторовна',  N'admin2',   4),
(N'Кузнецов',   N'Дмитрий',  N'Андреевич',   N'manager1', 3),
(N'Попова',     N'Елена',    N'Игоревна',    N'manager2', 3),
(N'Соколов',    N'Максим',   N'Олегович',    N'manager3', 3),
(N'Лебедев',    N'Артём',    N'Павлович',    N'user1',    2),
(N'Козлова',    N'Мария',    N'Алексеевна',  N'user2',    2),
(N'Новиков',    N'Илья',     N'Дмитриевич',  N'user3',    2),
(N'Морозова',   N'Ольга',    N'Сергеевна',   N'user4',    2),
(N'Волков',     N'Никита',   N'Владимирович',N'user5',    2),
(N'Зайцева',    N'Татьяна',  N'Петровна',    N'user6',    2),
(N'Павлов',     N'Алексей',  N'Николаевич',  N'user7',    2),
(N'Семенова',   N'Дарья',    N'Михайловна',  N'user8',    2),
(N'Голубев',    N'Роман',    N'Евгеньевич',  N'user9',    2),
(N'Виноградова',N'Ксения',   N'Андреевна',   N'user10',   2);

INSERT INTO Categories (CategoryName) VALUES
(N'Лаковая миниатюра'),      -- 1
(N'Иконопись и панно'),        -- 2
(N'Сувенирная продукция'),     -- 3
(N'Художественные материалы'), -- 4
(N'Печатные издания');         -- 5

INSERT INTO Subcategories (SubcategoryName, CategoryId) VALUES
(N'Шкатулки', 1),               -- 1
(N'Броши и пудреницы', 1),      -- 2
(N'Иконы', 2),                  -- 3
(N'Декоративные панно', 2),     -- 4
(N'Ёлочные шары и подвески', 3),-- 5
(N'Магниты и закладки', 3),     -- 6
(N'Краски и пигменты', 4),      -- 7
(N'Кисти и основы', 4),         -- 8
(N'Каталоги выставок', 5),      -- 9
(N'Альбомы мастеров', 5);       -- 10

INSERT INTO Sizes (SizeValue, SizeType) VALUES
(N'10x15', N'Шкатулка'), (N'15x20', N'Шкатулка'), (N'20x25', N'Шкатулка'),
(N'5x7',   N'Брошь'),    (N'7x9',   N'Брошь'),    (N'9x11',  N'Брошь'),
(N'A5',    N'Икона'),    (N'A4',    N'Икона'),    (N'A3',    N'Икона'),
(N'20x30', N'Панно'),    (N'30x40', N'Панно'),    (N'40x60', N'Панно'),
(N'6 см',  N'Сувенир'),  (N'8 см',  N'Сувенир'),  (N'10 см', N'Сувенир'),
(N'№2',    N'Кисть'),    (N'№4',    N'Кисть'),    (N'№6',    N'Кисть'),
(N'15 мл', N'Краска'),   (N'30 мл', N'Краска'),
(N'A5 мяг',N'Издание'),  (N'A4 тв', N'Издание');

INSERT INTO Clients (LastName, FirstName, MiddleName) VALUES
(N'Алексеев',   N'Сергей',   N'Петрович'),
(N'Борисова',   N'Наталья',  N'Ивановна'),
(N'Воробьев',   N'Андрей',   N'Сергеевич'),
(N'Григорьева', N'Оксана',   N'Дмитриевна'),
(N'Дмитриев',   N'Павел',    N'Алексеевич'),
(N'Егорова',    N'Светлана', N'Викторовна'),
(N'Жуков',      N'Виктор',   N'Михайлович'),
(N'Зимина',     N'Алина',    N'Романовна'),
(N'Ильин',      N'Кирилл',   N'Олегович'),
(N'Крылова',    N'Вера',     N'Андреевна');

INSERT INTO Products (ProductName, Manufacturer, CategoryId, SubcategoryId, Composition, Description, ImagePath, Price) VALUES
(N'Шкатулка «Жар-птица»',         N'Палехское отделение СХР', 1, 1, N'Папье-маше, темпера, сусальное золото', N'Авторская лаковая миниатюра',          N'images\shkatulka_zhar.jpg', 28500.00),
(N'Шкатулка «Сказка о царе Салтане»',N'Палехское отделение СХР',1, 1, N'Папье-маше, темпера, лак',              N'Ручная роспись по мотивам сказок',      N'images\shkatulka_skazka.jpg',34000.00),
(N'Шкатулка «Тройка»',             N'Палехское отделение СХР', 1, 1, N'Папье-маше, темпера, золото',         N'Традиционный палехский сюжет',          NULL,                         22000.00),
(N'Брошь «Сирин и Алконост»',      N'Мастерская Палеха',       1, 2, N'Папье-маше, темпера, фурнитура',      N'Миниатюрная брошь с росписью',         N'images\brosh_sirin.jpg',      6500.00),
(N'Пудреница «Зимний вечер»',      N'Мастерская Палеха',       1, 2, N'Папье-маше, темпера, зеркальце',      N'Декоративная пудреница',              NULL,                         9800.00),
(N'Икона «Спас Нерукотворный»',     N'Палехское отделение СХР', 2, 3, N'Липовая доска, левкас, темпера',       N'Каноническое письмо в палехской манере',N'images\ikona_spas.jpg',       45000.00),
(N'Икона «Казанская Божия Матерь»',N'Палехское отделение СХР', 2, 3, N'Липовая доска, сусальное золото',      N'Икона с орнаментальным фоном',         N'images\ikona_kazan.jpg',      52000.00),
(N'Панно «Слово о полку Игореве»', N'Палехское отделение СХР', 2, 4, N'Дерево, темпера, твореное золото',     N'Крупноформатное панно',                NULL,                         64000.00),
(N'Панно «Палехские мотивы»',      N'Мастерская Палеха',       2, 4, N'Дерево, темпера, лак',                N'Декоративное панно для интерьера',     N'images\panno_motivy.jpg',     29500.00),
(N'Шар ёлочный «Морозко»',         N'Палехское отделение СХР', 3, 5, N'Папье-маше, темпера',                 N'Расписной ёлочный шар',               N'images\shar_morozko.jpg',     7400.00),
(N'Подвеска «Птица счастья»',      N'Мастерская Палеха',       3, 5, N'Папье-маше, золото',                  N'Новогодняя подвеска',                  NULL,                         4200.00),
(N'Магнит «Храм Крестовоздвижения»',N'Палехское отделение СХР', 3, 6, N'Папье-маше, магнитный винил',         N'Сувенирный магнит с видом Палеха',     N'images\magnit_hram.jpg',      1200.00),
(N'Закладка «Орнамент»',           N'Мастерская Палеха',       3, 6, N'Картон, лаковая отделка',             N'Подарочная закладка',                  NULL,                          950.00),
(N'Темпера художественная «Охра»', N'Арт-поставщик Ивановской обл.',4,7,N'Минеральный пигмент, ПВА-эмульсия',  N'Краска для миниатюры и иконописи',     N'images\tempera_ohra.jpg',      680.00),
(N'Сусальное золото (книжка)',     N'Спецматериалы РФ',        4, 7, N'Золото 960 пробы',                    N'Для золочения деталей',                NULL,                         5400.00),
(N'Кисть колонковая «Лайнер»',     N'Спецматериалы РФ',        4, 8, N'Волос колонка, дерево',               N'Тонкая кисть для прорисовки',          N'images\kist_kolonok.jpg',      890.00),
(N'Основа из папье-маше',         N'Палехское отделение СХР', 4, 8, N'Прессованный картон, грунт',          N'Заготовка под роспись',                NULL,                         3100.00),
(N'Каталог «Палех. Юбилейная выставка»',N'Палехское отделение СХР',5,9,N'Мелованная бумага',                   N'Издание к выставке отделения',        N'images\katalog_2026.jpg',     1800.00),
(N'Альбом «Мастера лаковой миниатюры»',N'Союз художников России',5,10,N'Мелованная бумага, твёрдый переплёт',N'Полноцветный альбом работ',           N'images\albom_mastera.jpg',    3600.00),
(N'Сборник «Искусство Палеха»',    N'Союз художников России',  5, 10, N'Бумага, мягкая обложка',             N'Статьи и репродукции',                 NULL,                         1450.00);

INSERT INTO ProductItems (ProductId, SizeId, Quantity) VALUES
(1, 1, 4),  (1, 2, 2),  (2, 2, 3),  (2, 3, 1),  (3, 1, 5),
(4, 4, 6),  (4, 5, 2),  (5, 4, 3),  (6, 7, 2),  (6, 8, 4),
(7, 8, 1),  (7, 9, 3),  (8, 10, 2), (8, 11, 1), (9, 10, 5),
(9, 11, 3), (10, 13, 8),(10, 14, 2),(11, 14, 4),(12, 13, 15),
(12, 14, 6),(13, 15, 12),(14, 19, 25),(14, 20, 10),(15, 19, 3),
(16, 16, 14),(16, 17, 9),(16, 18, 2),(17, 2, 7), (17, 3, 3),
(18, 21, 18),(19, 22, 11),(20, 21, 6),(20, 22, 0);

-- 30 заказов за сентябрь – декабрь 2026 года
DECLARE @i int = 1;
WHILE @i <= 30
BEGIN
    DECLARE @num nvarchar(20) = RIGHT(N'000' + CAST(@i AS nvarchar(10)), 3);
    DECLARE @dt date = CASE
        WHEN @i <= 6  THEN DATEADD(day, (@i - 1) * 4, '2026-09-05')
        WHEN @i <= 14 THEN DATEADD(day, (@i - 7) * 3, '2026-10-02')
        WHEN @i <= 21 THEN DATEADD(day, (@i - 15) * 3,'2026-11-03')
        ELSE               DATEADD(day, (@i - 22) * 2,'2026-12-01')
    END;
    DECLARE @clientId int = ((@i - 1) % 10) + 1;

    INSERT INTO Orders (OrderNumber, OrderDate, ClientId)
    VALUES (N'ORD-' + @num, @dt, @clientId);

    SET @i += 1;
END;

-- 33 позиции заказов
INSERT INTO OrderItems (OrderId, ProductItemId, Quantity, UnitPrice) VALUES
(1, 1, 1, 28500.00),  (2, 6, 1, 6500.00),   (3, 9, 1, 45000.00),
(4, 17, 2, 7400.00),  (5, 20, 3, 1200.00),  (6, 23, 2, 680.00),
(7, 26, 2, 890.00),   (8, 31, 1, 1800.00),  (9, 32, 1, 3600.00),
(10, 5, 1, 22000.00), (11, 10, 1, 45000.00),(12, 15, 1, 29500.00),
(13, 18, 1, 7400.00), (14, 24, 1, 680.00),  (15, 2, 1, 28500.00),
(16, 7, 1, 6500.00),  (17, 11, 1, 52000.00),(18, 21, 2, 1200.00),
(19, 27, 1, 890.00),  (20, 29, 2, 3100.00), (21, 33, 1, 1450.00),
(22, 3, 1, 34000.00), (23, 8, 1, 9800.00),  (24, 13, 1, 64000.00),
(25, 16, 1, 29500.00),(26, 19, 1, 4200.00), (27, 22, 2, 950.00),
(28, 25, 1, 5400.00), (29, 28, 1, 890.00),  (30, 31, 2, 1800.00),
(30, 32, 1, 3600.00), (29, 1, 1, 28500.00), (28, 12, 1, 52000.00);
GO
