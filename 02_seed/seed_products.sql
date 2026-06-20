USE crm_project;

INSERT INTO products (productname, product_price, stock_quantity)
VALUES ('Central Perk Special Coffee','120.00','3');  /*doğru veri ile giriş*/

INSERT INTO products(productname, product_price, stock_quantity)
VALUES 
('Tribbiani Özel Sandviç Ekmeği', 49.00, 0),
('Monica Özel Çikolatalı Kurabiye', 95.50, 62),
('Chandler Komedi Kupası', 115.00, 9),
('Phoebe Esrarengiz Gitar Penası', 28.25, 168),
('Rachel Green Tasarım Leopar Desenli Çanta', 2450.99, 3),
('Ross Geller Özel Moist Maker', 148.00, 55);

INSERT INTO warehouses(name)
VALUES ('Main warehouse'); 

INSERT INTO stock_movements( warehouse_id , product_id , qty , movement_type)
VALUES 
(1 , 1 , 50 , 'IN'),
(1 , 3 , 100 , 'IN');

INSERT INTO warehouses(name)
VALUES 
('Merkez Depo (Ankara)'),
('Sube Deposu (Istanbul)');

INSERT INTO stock_movements (product_id, warehouse_id, qty, movement_type)
VALUES 
(1, 1, 100, 'IN'),  
(2, 1, 15, 'IN'),   
(3, 1, 150, 'IN'),  
(4, 2, 35, 'IN');   

INSERT INTO categories (name) VALUES ('Beverages'),('Food'),('Cup'),('Fashion');