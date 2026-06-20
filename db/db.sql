CREATE DATABASE IF NOT EXISTS crm_project;
USE crm_project;

DROP TABLE IF EXISTS users;   /*1.GÜN*/
CREATE TABLE users (
user_id INT AUTO_INCREMENT PRIMARY KEY,
username VARCHAR(55) NOT NULL,
email VARCHAR(100) UNIQUE, 
is_active BOOLEAN NOT NULL DEFAULT TRUE
);

INSERT INTO users (username, email, is_active)
VALUES 
('Rachel Green','rachel.green@frnd.com', '1'),
('Monica Geller','monica.geller@frnd.com', '1'),
('Ross Geller', 'ross.geller@frnd.com', '0'),
('Chandler Bing','chandler.bing@frnd.com','1'),
('Joey Tribbiani', 'joey@friends.com','1'),
('Gunther', 'gunther@centralperk.com','0'),
('Phoebe Buffay', 'phoebe@friends.com','0');

SELECT * FROM users WHERE is_active=1;
SELECT * FROM users;
SELECT email FROM users WHERE user_id=4;
SELECT COUNT(*) AS total_user FROM users; /*sistemdeki toplam insan sayısı*/
UPDATE users SET is_active=0 WHERE user_id=1; /*userid si 1 olan kişinin aktiflik durumu 0 olarak güncellendi*/
SELECT * FROM users WHERE user_id=1; 
UPDATE users SET email=NULL WHERE user_id IN(2,4); /*user id si 2 ve 4 olan kişilerin mailleri null olarak güncellendi*/
SELECT * FROM users WHERE email IS NULL; /*maili null olarak güncelledikten sonra null olanları gösteren query*/
SELECT * FROM users WHERE email IS NOT NULL ORDER BY user_id ASC; /*maili null olarak güncelledik sonra da olmayanları isteyen sorgu*/
SELECT COUNT(*) AS total_num FROM users GROUP BY is_active;/*userları aktifliklerine göre grupla ve sayılarını bul*/

/*2.GÜN*/
INSERT INTO users (username, email, is_active) VALUES ('Janice', 'rachel.green@frnd.com', '1'); /*Farklı kullanıcıya aynı maili atadığımızda unique contraint ine girmiş olur */
INSERT INTO users (username , email) VALUES ('Mike', 'mike@friends.com'); /*mike adında yeni bir kullanıcı atandı ama aktifliği yok, otomatik deper mantığı */
SELECT * FROM users WHERE username= 'Mike'; /*çıktıyı ggörmek istedik*/
SELECT * FROM users WHERE is_active=0; /*pasif kullanıcıları raporlama*/

DROP TABLE IF EXISTS roles;    /*3.gün*/
CREATE TABLE roles (
role_id INT AUTO_INCREMENT PRIMARY KEY,
rolename VARCHAR(100) NOT NULL UNIQUE
);

DROP TABLE IF EXISTS user_roles
CREATE TABLE user_roles (    /* N-M relations*/
user_id INT NOT NULL,
role_id INT NOT NULL,
PRIMARY KEY (user_id , role_id),
FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
FOREIGN KEY (role_id) REFERENCES roles(role_id) ON DELETE CASCADE
);

INSERT INTO roles (rolename)  /* rolleri ekledik*/
VALUES ('Manager'), ('Admin'),('Customer');

INSERT INTO user_roles (user_id, role_id)
VALUES 
(1, 1), 
(2, 2),  
(4, 3); 

TRUNCATE TABLE user_roles;    /*verilerin kayma durumu dolayısı ile verielri temzileme işleri yaptık */
INSERT INTO user_roles (user_id, role_id) 
VALUES ((SELECT user_id FROM users WHERE username = 'Rachel Green' LIMIT 1), 1);  /*Rachel Green'i bul ve Admin yap*/
INSERT INTO user_roles (user_id, role_id) 
VALUES ((SELECT user_id FROM users WHERE username = 'Monica Geller' LIMIT 1), 2);  /*Monica Geller'ı bul ve Manager yap*/
INSERT INTO user_roles (user_id, role_id) 
VALUES ((SELECT user_id FROM users WHERE username = 'Chandler Bing' LIMIT 1), 3);  /*Chandler Bing'i bul ve Customer yap*/

SELECT u.username, r.rolename 
FROM user_roles ur
JOIN users u ON ur.user_id = u.user_id
JOIN roles r ON ur.role_id = r.role_id;  /* gerçek kullanıcılara gerçek rolleri atama işi*/

INSERT INTO user_roles (user_id, role_id)
VALUES (999, 3); /*olmayan bi kullanıcıya rol atamayı denedik data integrity hatası vverdi*/ 

SELECT      u.username , u.user_id, ur.role_id
FROM users u
LEFT JOIN user_roles ur ON u.user_id= ur.user_id
WHERE ur.role_id IS NULL;  /*sistemde var olan ama role atanmamış userları çağırırken*/

CREATE TABLE customers (
customer_id INT AUTO_INCREMENT PRIMARY KEY,
company_name VARCHAR(55) NOT NULL, 
tax_no INT NOT NULL UNIQUE,
is_active BOOLEAN DEFAULT TRUE,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP   /*kayıt tutulma zamanını otomatik tutmak için kullanılır*/
);

CREATE TABLE IF NOT EXISTS customer_addresses (
address_id INT AUTO_INCREMENT PRIMARY KEY,
customer_id INT NOT NULL,
city VARCHAR(20) NOT NULL,
address_title VARCHAR(100) NOT NULL,
address_text VARCHAR(265) NOT NULL, 
FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE 
);
ALTER TABLE customer_addresses ADD COLUMN is_default BOOLEAN DEFAULT FALSE; /*müşterinin birden fazla adresi olduğunda hangisinin varsayılan oldugunu anlamak için*/

INSERT INTO customers (company_name, tax_no)
VALUES 
('Central Perk Coffee & Co' , '4444444444'),
('Tribbiani Sandwich Supply', '3333333333'),
('Green’s Yacht & Marine Trading Co', '8888888888'),
('Buffay Wellness & Therapy Center','5555555555'),
('Tribbiani Food Distribution Ltd', '6666666666');
ALTER TABLE customers MODIFY COLUMN tax_no VARCHAR(11) NOT NULL UNIQUE; /*mevcut tablonun yapısını değiştirdik çünkü tax_no yu int tanımlamış ve hata olmuş */
SELECT COUNT(*) FROM customers;

INSERT INTO customer_addresses (customer_id,address_title,address_text,city)
VALUES ('1','Central Office','Karanfil Sokak No:10', 'Ankara');
 
UPDATE customer_addresses SET city='İzmir' 
WHERE customer_id=1 AND address_title='Central Office';
SELECT * FROM customer_addresses;

DELETE FROM customer_addresses WHERE address_id = 2;
ALTER TABLE customer_addresses 
ADD CONSTRAINT unique_customer_address UNIQUE (customer_id, address_title); /*karşılaştığımız aynı adresten iki tane satır olduğu için onu composite unique cons. yaptık */

SELECT * FROM customers WHERE tax_no IS NULL; /*tax_no su null olanları çağırdık ama hiçbiri öyle değildi o yüzden null çıktı */
SELECT city, COUNT(*) AS totaladdress FROM customer_addresses GROUP BY city; /* müşterileri şehir bazlı gruplama ama sistemde sadece izmir verisi old. için izmir 1 outputu aldık just*/

/*4.gün*/
CREATE TABLE products (
product_id INT AUTO_INCREMENT PRIMARY KEY,
productname VARCHAR(100) NOT NULL,
product_price DECIMAL(10,3) NOT NULL,
stock_quantity INT DEFAULT 0,
CONSTRAINT chk_product_price CHECK (product_price>=0),
CONSTRAINT chk_stock_quantity CHECK (stock_quantity>=0)
);
INSERT INTO products(productname, product_price, stock_quantity)
VALUES ('hatalı kahve fincanı','-10.00','-5'); /*check kısıtının doğru çalışıp çalışmadığı kontrolü-hata vermeli-*/

INSERT INTO products (productname, product_price, stock_quantity)
VALUES ('Central Perk Special Coffee','120.00','3');  /*doğru veri ile giriş*/

UPDATE products SET stock_quantity=47 WHERE product_id=1; /*ürün id si 1 olan ürünün stockunu 47 olarak güncelledik*/

INSERT INTO products(productname, product_price, stock_quantity)
VALUES 
('Tribbiani Özel Sandviç Ekmeği', 49.00, 0),
('Monica Özel Çikolatalı Kurabiye', 95.50, 62),
('Chandler Komedi Kupası', 115.00, 9),
('Phoebe Esrarengiz Gitar Penası', 28.25, 168),
('Rachel Green Tasarım Leopar Desenli Çanta', 2450.99, 3),
('Ross Geller Özel Moist Maker', 148.00, 55);

SELECT * FROM products WHERE stock_quantity < 50; /*stokta kritik seviyede olan ürünleri bulma*/ 
SELECT * FROM products WHERE stock_quantity > 50;
SELECT * FROM products WHERE product_price >100.00; /*fiyatı 100,00 den büyük ürünleri bulma*/

CREATE TABLE orders(
order_id INT AUTO_INCREMENT PRIMARY KEY,
customer_id INT NOT NULL,
created_by INT NOT NULL,  /*siparişi giren müşteri için*/
order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP, 

CONSTRAINT fk_customers FOREIGN KEY (customer_id)  REFERENCES customers(customer_id),
CONSTRAINT fk_users FOREIGN KEY (created_by) REFERENCES users(user_id)
);
ALTER TABLE orders ADD COLUMN status VARCHAR(20) DEFAULT 'draft'; /*orders tablosuna status eklemeyi unutmuşuz o yüzden bu şekilde ekledik*/

CREATE TABLE order_items(
item_id INT AUTO_INCREMENT PRIMARY KEY,
order_id INT NOT NULL,
product_id INT NOT NULL, 
quantity INT NOT NULL,
unit_price DECIMAL (10,3) NOT NULL,

CONSTRAINT fk_orders FOREIGN KEY (order_id) REFERENCES orders(order_id),
CONSTRAINT fk_products FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO orders(customer_id , created_by)
VALUES (1,1); /*create_by biz olduk ve id mizi 1 varsaydık*/

INSERT INTO order_items(order_id, product_id, quantity, unit_price)
VALUES 
(1 , 6 , 1 , 2450.000),
(1 , 1 , 4 , 480.00);
SELECT * FROM order_items;
TRUNCATE TABLE order_items; /*sürekli insert ,nto yapınca veriler tekrar tekrar geldi ve farklı bşr tablo geldi onu temizledik*/ 

SELECT * FROM products WHERE productname LIKE '%kurabiye%'; /*içinde kurabiye geçen şirketleri listeleme işlemi*/
SELECT * FROM products WHERE productname LIKE 'C%'; /*C ile başlayanları getir*/
SELECT * FROM products WHERE productname LIKE '%ı'; /*sonu ı ile biten*/

CREATE TABLE warehouses(
warehouse_id INT AUTO_INCREMENT PRIMARY KEY, 
name VARCHAR(55) NOT NULL
);

CREATE TABLE stock_movements(
movement_id INT AUTO_INCREMENT PRIMARY KEY,
warehouse_id INT NOT NULL,
product_id INT NOT NULL, 
movement_type VARCHAR(55) NOT NULL, 
qty INT NOT NULL,

CONSTRAINT fk_stock_products FOREIGN KEY (product_id) REFERENCES products(product_id),
CONSTRAINT fk_warehouses FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
);

INSERT INTO warehouses (name)
VALUES ('Main warehouse'); 
INSERT INTO stock_movements( warehouse_id , product_id , qty , movement_type)
VALUES 
(1 , 1 , 50 , 'IN'),
(1 , 3 , 100 , 'IN');

SELECT sm.qty , w.name  
FROM stock_movements sm
JOIN warehouses w ON sm.warehouse_id=w.warehouse_id; /*depo ismi ve miktarını birleştirme*/

SELECT sm.product_id , w.name , sm.qty
FROM stock_movements sm
JOIN warehouses w ON sm.warehouse_id= w.warehouse_id
WHERE w.name='Main warehouse'; /*ana depodaki ürünlerin stok durumunu raporlama*/

TRUNCATE TABLE stock_movements; /*insert ile veriyi birçok kez ekleyince önce tüm verileri sildik ardından tekrar ekledik ve üstteki kodu çalıştırdık */

CREATE TABLE support_tickets (
ticket_id INT AUTO_INCREMENT PRIMARY KEY,
customer_id INT NOT NULL,
assigned_to INT, 
status VARCHAR(25) DEFAULT 'Open', 

CONSTRAINT fk_support_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
CONSTRAINT fk_support_user FOREIGN KEY (assigned_to) REFERENCES users(user_id)
);

INSERT INTO support_tickets (customer_id)
VALUES (3); /*Sipariş adresi yanlış girilmiş, acil düzelmeli; bu talebi sisteme girme işi*/
SELECT * FROM support_tickets WHERE ticket_id=1; /* yukarıdaki girilen verinin testi*/

UPDATE support_tickets SET assigned_to=2 , status='In Progress' WHERE ticket_id=1; /*ticket_id = 1 olan talebi görüldü ve çözülebilmesi için sistemdeki 2 ID'li personele atanacak ve status 'In Progress' olarak değiştirilecek*/
SELECT * FROM support_tickets WHERE ticket_id=1; /*ticlet_id=1 için değiştirilen bilgilerin testi kodu */ 

/*5.,6.,7.Gün*/
CREATE TABLE categories(
category_id INT AUTO_INCREMENT PRIMARY KEY,
name VARCHAR(50) NOT NULL 
);
ALTER TABLE products ADD COLUMN sku VARCHAR(50) UNIQUE AFTER productname;
ALTER TABLE products ADD COLUMN category_id INT AFTER product_id;
ALTER TABLE products ADD CONSTRAINT fk_product_categories FOREIGN KEY (category_id) REFERENCES categories(category_id); /*eklemeyi unuttuğum bazı alanları ekledim*/

INSERT INTO categories (name) VALUES ('Beverages'),('Food'),('Cup'),('Fashion');
SELECT * FROM categories;  /*test için kategori verileri eklendi ve test edildi*/

CREATE TABLE customer_contacts(
contact_id INT AUTO_INCREMENT PRIMARY KEY,
customer_id INT NOT NULL,
name VARCHAR(55) NOT NULL,
phone VARCHAR(15) NOT NULL, 

CONSTRAINT fk_customer_contact FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
INSERT INTO customer_contacts(customer_id, name, phone)
VALUES 
(1 , 'Gunther' , '555-333-222'),
(4 , 'Monica' , '111-777-999'); 
SELECT * FROM customer_contacts; /*veri atadık test ettik*/ 


CREATE TABLE invoices (
invoice_id INT AUTO_INCREMENT PRIMARY KEY, 
order_id INT NOT NULL,
invoice_no VARCHAR(50) NOT NULL,
total_amount DECIMAL(10,2) NOT NULL,

CONSTRAINT fk_invoice_order FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE payments(
payment_id INT AUTO_INCREMENT PRIMARY KEY,
invoice_id INT NOT NULL,
amount DECIMAL(10,2) NOT NULL,
payment_date DATETIME,

CONSTRAINT fk_payments_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id)
);

/*INSERT INTO orders(customer_id, order_date, created_by)
VALUES 
(3, '2026-06-05',1),
(4, '2026-06-04',2),
(1, '2026-06-05',3),
(2, '2026-05-19',4);*/ /*bu verşlerş sildik db den*/
SELECT * FROM orders; 
TRUNCATE TABLE order_items; /*ilişki olduğu için ilk bu tablodki veriler sildik */
TRUNCATE TABLE orders; /*sonra buna geçtik ama fk duvarına çarptık ve aşağodaki kularalları uyguladık*/
            /*verileri silerken foreign key duvarına çarptık truncate in işe yaraması için */        
SET FOREIGN_KEY_CHECKS = 0; /*fk leri geçici olarak kapattık*/
TRUNCATE TABLE orders; /*orders tablosunu sıfırladık*/
SET FOREIGN_KEY_CHECKS = 1; /*fk leri tekrar açıyoruz*/ /*verilerden kurtulduk*/

INSERT INTO orders (customer_id, created_by) 
VALUES  
(3, 1),
(4, 2), 
(1, 3), 
(2, 4); 
SELECT * FROM invoices;
SELECT * FROM invoices WHERE total_amount>400.00; /*faturalar içinden total_amount u 400.00 dan büyük olanları getiren sorgu*/

INSERT INTO payments (invoice_id, amount, payment_date) 
VALUES (1, 650.00, '2026-06-05 10:30:00'), 
       (2, 250.00, '2026-06-05 11:15:00'); /*2 nolu faturanın yarısı ödendi*/
SELECT * FROM payments WHERE amount<500.00; /*ödemeler arasından amount değeri 500.00 dan küçük olan ödemenin tüm bilgilerini getiren query*/
 
SELECT i.invoice_no , p.amount FROM invoices i 
JOIN payments p ON i.invoice_id=p.invoice_id; /*hangi fatura numarasına ne kadar ödeme yapıldığını yan yana gösteren query*/

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES 
(1, 1, 2, 150.00), /* 1 nolu siparişe 2 adet 150 TL'lik ürün (Beverages)*/
(1, 2, 1, 350.00), /*1 nolu siparişe 1 adet 350 TL'lik ürün (Food)*/
(2, 3, 5, 100.00), /* 2 nolu siparişe 5 adet 100 TL'lik ürün (Cup)*/
(3, 4, 1, 300.00); /* 3 nolu siparişe 1 adet 300 TL'lik ürün (Fashion)*/

/*REPORT PART*/
/*report1: Müşteri Sipariş Sayısı Raporu (COUNT & GROUP BY)*/
SELECT c.company_name AS 'Customer Name' , COUNT(o.order_id) AS 'Total Num Of Order'
FROM customers c
JOIN orders o ON c.customer_id=o.customer_id
GROUP BY c.company_name; /*sayıdan bahsettiği için count kullanırız bir de count un vs. oldugu yerde group by kullanılmalıdır*/

/*report:2 Kategori Bazlı Satış ve Ciro Raporu*/
SELECT c.name AS 'Categories Name' , COUNT(oi.item_id) AS 'Num Of Order Items', 
SUM(oi.quantity) AS 'Num Of Quantity' , SUM(oi.quantity * oi.unit_price) AS 'Total Revenue'
FROM order_items oi
JOIN products p ON oi.product_id=p.product_id 
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.name;

UPDATE products SET category_id = 1 WHERE product_id = 1; /* Coffee-Beverages (1)*/
UPDATE products SET category_id = 2 WHERE product_id = 2; /* Ekmek-Food (2)*/
UPDATE products SET category_id = 2 WHERE product_id = 3; /* Kurabiye-Food (2)*/
UPDATE products SET category_id = 5 WHERE product_id = 4; /* Kupa-Cup (5)*/
UPDATE products SET category_id = 5 WHERE product_id = 5; /* Pena-Cup (5)*/
UPDATE products SET category_id = 6 WHERE product_id = 6; /* Çanta-Fashion (6)*/

/*report3:Kritik Stok Raporu*/
SELECT p.productname AS 'Name Of Product', w.name AS 'Main Warehouses',
SUM(sm.qty) AS 'Total Stock in Warehouse'
FROM stock_movements sm
JOIN products p ON sm.product_id=p.product_id
JOIN warehouses w ON sm.warehouse_id=w.warehouse_id
WHERE sm.movement_type='IN'
GROUP BY p.productname , w.name
HAVING SUM(sm.qty)<50;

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
 
/*report4:Fatura ve Ödeme Eşleştirme Raporu*/
SELECT i.invoice_no AS 'Invoice Number', i.total_amount,
COALESCE(SUM(p.amount), 0) AS 'Total Amount Paid'
FROM invoices i 
LEFT JOIN payments p ON i.invoice_id = p.invoice_id
GROUP BY i.invoice_no, i.total_amount;

/*8.Gün*/ /*VIEWS PART AŞAMA 5*/
/*1.VIEW SİPARİŞ TOPLAMLARI*/
CREATE VIEW vw_order_total AS 
SELECT o.order_id ,o.order_date,
COALESCE(SUM(oi.quantity *oi.unit_price),0) AS total_order_amount  /*bu kod sepet boş ise NULL değeri yerine 0 yazması için yazdık. Çünkü tabloda NULL yazısını görmek istemiyoeuz*/
FROM orders o 
LEFT JOIN order_items oi ON o.order_id=oi.order_id  /*order tablosundaki her bilgiyi getir order_id değerine sahip kayıtlar order_items tablosunda varsa onları da ekle, yoksa NULL göster*/
GROUP BY o.order_id, o.order_date;

SELECT * FROM vw_order_total; /*1. view ın testi*/

/*2.VIEW ÜRÜN BAZLI MEVCUT STOK GÖRÜNÜMÜ*/
CREATE VIEW vw_product_stock AS 
SELECT p.product_id , p.productname,
COALESCE(SUM(sm.qty),0) AS current_stock
FROM products p 
LEFT JOIN stock_movements sm ON p.product_id=sm.product_id AND sm.movement_type = 'IN'
GROUP BY p.product_id, p.productname;

SELECT * FROM vw_product_stock; /*2.view kod testi*/

/*3.VIEW MÜŞTERİ BAKİYE VE BORÇ DURUMU GÖRÜNÜMÜ*/
CREATE VIEW vw_customer_balance AS 
SELECT c.customer_id, c.company_name,
COALESCE(SUM(i.total_amount), 0) AS total_invoiced,  /*(FATURA TUTARI HESABI) toplam faturayı hesapla eğer sonuç null gelirse 0 döndür*/ 
COALESCE(SUM(p.amount),0) AS total_paid, /*(ÖDENEN TUTAR HESABI) toplam ödenen tutar hesaplanır ve eğer sonuç null çıkarsa 0 döndür*/
COALESCE(SUM(i.total_amount),0)-COALESCE(SUM(p.amount),0) AS total_remaining_debt /*(KALAN BORÇ HESABI) borç hesapalanır ve eğer sonuç null gelirse 0 döndürür*/
FROM customers c
LEFT JOIN orders o ON c.customer_id=o.customer_id 
LEFT JOIN invoices i ON o.order_id=i.order_id
LEFT JOIN payments p ON i.invoice_id=p.invoice_id /*tüm tabloları birbiri ile bağladık*/ 
GROUP BY c.customer_id, c.company_name; 

/*4.VIEW AY BAZLI SATIŞ TOPLAMI ÜRETME*/ 
CREATE VIEW vw_monthly_sales AS
SELECT DATE_FORMAT(o.order_date, '%Y-%M'), COUNT(DISTINCT o.order_id) AS total_orders, SUM(oi.quantity * oi.unit_price) AS monthly_revenue
FROM orders o
JOIN order_items oi ON o.order_id=oi.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%M');

SELECT * FROM vw_monthly_sales; /*test kodu */

/*5.VIEW AÇIK DESTEK TALEPLERİ GÖRÜNÜMÜ*/
CREATE VIEW vw_open_tickets AS
SELECT st.ticket_id, c.company_name, u.username, st.status
FROM support_tickets st
JOIN customers c ON st.customer_id=c.customer_id  /*her müşterinin mutlaka bir ticket ı olmak zorunda oldugu için burada inner join kullandık*/ 
LEFT JOIN users u ON st.assigned_to=u.user_id  /*ticket'a atanmış user olabilir de olmayabilir de */ 
WHERE st.status='Open' OR st.status='In Progress'; /*statusu open YA DA VEYA süreçte olanları getir */

SELECT * FROM vw_open_tickets; /*test kodu */ 

/*TRIGGERS*/ 
CREATE TABLE audit_log(
audit_id INT AUTO_INCREMENT PRIMARY KEY, 
table_name VARCHAR(74) NOT NULL,
record_id INT NOT NULL,
action VARCHAR(23) NOT NULL, 
changed_by INT, /*Değişikliği yapan kişiyi söyler fk sütunudur*/
changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP /*log tablosuna yeni bir veri eklendiğinde saat verisini otomatik tutar.Saat verisi girilmemiş olsa bile */
);

/*1.TRIGGER FİYAT OTOMASYONU */
DROP TRIGGER IF EXISTS trg_product_price_audit;

DELIMITER // /* Noktalı virgül turnikesini kapatıyoruz*/
CREATE TRIGGER trg_product_price_audit
AFTER UPDATE ON products /*UPDATE işlemi tamamlandıktan sonra bu trigger çalışsın*/
FOR EACH ROW /*Etkilenen her satır için trigger'ı ayrı ayrı çalıştır*/
BEGIN
    IF OLD.product_price <> NEW.product_price THEN /*Eğer ürünün eski fiyatı ile yeni fiyatı farklıysa aşağıdaki işlemleri çalıştır*/
        INSERT INTO audit_log (table_name, record_id, action, changed_by)
        VALUES ('products', NEW.product_id, 'UPDATE_PRICE', 2); /*log kaydı oluştırduk*/
      END IF;
END //
DELIMITER ; /*Noktalı virgülü tekrar hayata döndürüyoruz*/
SHOW triggers; /*triggerı kurabildik mi diye test ettik*/

UPDATE products SET product_price = 150.00 WHERE product_id = 1;
SELECT * FROM audit_log; /*updateleyip triggerin çalışma haline baktık*/

/*2.TRIGGER Müşteri Sipariş Verdiğinde Stoktan Otomatik Düşme*/ /*9.GÜN*/
DROP TRIGGER IF EXISTS trg_decrease_stock_on_order;

DELIMITER // 
CREATE TRIGGER trg_decrease_stock_on_order
AFTER INSERT ON order_items
FOR EACH ROW 
BEGIN
    UPDATE products
    SET stock_quantity=stock_quantity- NEW.quantity
    WHERE product_id=NEW.product_id;
 END //
 DELIMITER ;
 
 SELECT product_id,productname, stock_quantity FROM products WHERE product_id=1; /*product id'si 1 olan ürünün stock'unu kontrol ettik*/
 INSERT INTO order_items (order_id, product_id, quantity, unit_price)
 VALUES (1,1,2,150.00); /*2 adet alınmış gibi insert fırlattık ve tekrar stock'u kontrol ettik ve 45 olduğunu gördükk*/
 
 /*3.TRIGGER Müşteri Siparişi İptal Ettiğinde Stoğu Depoya Otomatik Geri Yükleme*/
DROP TRIGGER IF EXISTS trg_increase_stock_on_cancel;
 
 DELIMITER //
 CREATE TRIGGER trg_increase_stock_on_cancel
 AFTER DELETE ON order_items
 FOR EACH ROW 
 BEGIN
    UPDATE products
    SET stock_quantity=stock_quantity + OLD.quantity 
    WHERE product_id=OLD.product_id;
END //
DELIMITER ;
 SELECT product_id,productname, stock_quantity FROM products WHERE product_id=1; /*Y 2. trigger ile bağlantılı bir trigger kontrolü. 2. trigger da müşteri sepetine 2 adet ekelmişti ve stok 47 olmuştu ardından bu 3. trigger ile müşteri almaktan vazgeçti ve stock tekrar 49 a yükseldi*/
 DELETE FROM order_items WHERE product_id = 1 AND order_id = 1; /*siparişi iptal etme testt kodu*/
 
 /*4. TRIGGER Müşteri Tablosunda E-posta Güvenliği ve Format Kontrolü*/
 DROP TRIGGER IF EXISTS trg_check_email_format;
 
 DELIMITER //
 CREATE TRIGGER trg_check_email_format
 BEFORE INSERT ON users
 FOR EACH ROW 
 BEGIN
    IF NEW.email NOT LIKE '%@%' THEN 
       SIGNAL SQLSTATE '45000' /*kullanıcı tarafından tanımlanmış genel hata*/ 
       SET MESSAGE_TEXT = 'Error! Invalid e-mail. It must include @'; /*sistemi bypass etmek isteyen kişiye fırlatılan hata*/
      END IF ;
END //
DELIMITER ;

INSERT INTO users (username, email) 
VALUES ('Rachel', 'rachel_gmail.com'); /*hatalı yazılan mail testi*/

/*PROCEDURES*/
/*1.procedure: product_id = 1 OLAN ÜRÜNÜN GÜNCEL FİYATI VE STOĞU GÖRÜNTÜLEME*/
DROP PROCEDURE IF EXISTS sp_product_summary;
DELIMITER //
CREATE PROCEDURE sp_product_summary() /*burada parametre yok o yüzden parantezi direkt kapattık*/
BEGIN 
    SELECT product_id,productname, product_price, stock_quantity
    FROM products
    WHERE product_id=1;
END //
DELIMITER ; 
CALL sp_product_summary(); /*procedure sonucunu görmemiz için test kodu*/

/*2.procedure: ÜRÜNLERİN GENEL GÜNCEL FİYAT VE STOĞU GÖRÜNTÜLEME*/
DROP PROCEDURE IF EXISTS sp_urun_detail;
DELIMITER //
CREATE PROCEDURE sp_urun_detail(
   IN p_product_id INT             /*parametreler*/
)
BEGIN 
  SELECT product_id, productname, product_price, stock_quantity
  FROM products
  WHERE product_id=p_product_id;
END //
DELIMITER ;

CALL sp_urun_detail(5); /*bir ürün id si atayarak baktık test code*/

/*3.procedure: TEK KOMUTLA YENİ SİPARİŞ OLUŞTURMA*/
DROP PROCEDURE IF EXISTS sp_create_order
DELIMITER // 
CREATE PROCEDURE sp_create_order(
      IN p_customer_id INT,
    IN p_created_by INT,
    IN p_product_id INT,
    IN p_quantity INT,
    IN p_unit_price DECIMAL(10,2)
)
BEGIN 
   DECLARE v_current_stock INT; /*stored procedure içinde değişken tanımlamak için DECLARE ifadesini kullanırız*/
   DECLARE v_new_order_id INT; /*stored procedure içinde değişken tanımlamak için DECLARE ifadesini kullanırız*/
   
   SELECT stock_quantity INTO v_current_stock /*stock_quantity değerini al ekrana basmadan v_current_stock değişkenine koy. Aslında depodaki mal sayısını bu kutuya alıyoruz */
   FROM products 
   WHERE product_id = p_product_id;
   
   IF v_current_stock >= p_quantity THEN /*Depodaki mal kontrolü aynı zamanda procedure un risk kontrolünü yapıyoruz bu şekilde*/
      INSERT INTO orders (customer_id, created_by) 
        VALUES (p_customer_id, p_created_by); /*orders tablosuna veri ekledik */
      SET v_new_order_id = LAST_INSERT_ID(); /*son oluşan sipariş ID sini aldık*/
        
      INSERT INTO order_items (order_id, product_id, quantity, unit_price)
        VALUES (v_new_order_id, p_product_id, p_quantity, p_unit_price); /*sipariş detaylarını ekledik*/
      SELECT 'Order created successfully.'  AS Result, v_new_order_id AS GeneratedOrderId;
 ELSE
     SIGNAL SQLSTATE '45000'
     SET MESSAGE_TEXT='Error: Insufficient stock available.';
END IF;
END // 
DELIMITER ;

CALL sp_create_order(1, 1, 1, 2, 150.00);
SELECT product_id, productname, stock_quantity FROM products WHERE product_id = 1; /*bir üstteki kod hata vermiyor ama generateorderid sürekli artıyordu bu da şu demek stoktaki mal azalıyor azalıyor mu diye onu kontrol ettik*/
CALL sp_create_order(1, 1, 1, 9999, 150.00); /*bilerek hata kodu oluşturduk. quantity 9999 ve küçük olması gereken yerde büyük if bloğunun else kısmı çalıştı*/
      
 /*4.procedure: ÖDEME ALMA VE FATURA DURUMU KONTROLÜ*/
 DROP PROCEDURE IF EXISTS sp_receive_payment;
 DELIMITER //
 CREATE PROCEDURE sp_receive_payment(
     IN p_invoice_id INT,
     IN p_amount DECIMAL(10,2) 
)
  BEGIN  
    INSERT INTO payments (invoice_id, amount, payment_date)
    VALUES (p_invoice_id, p_amount, NOW());  /*NOW() demek ödeme tarihi için şu anki tarih ve saati getirir*/
    
    SELECT 'Payment successfully received. Invoice updated.' AS Result;
 END //
 DELIMITER ; 
 CALL sp_receive_payment(1, 300); /*1 numaralı faturaya 300 TL ödeme fırlattık*/
 
 /*10.GÜN*/ 
 /*FUNCTIONS*/
 /*1.Function:KDV hesaplama*/
 DROP FUNCTION IF EXISTS fn_add_vat
 DELIMITER //
 CREATE FUNCTION fn_add_vat(
      p_price DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC /*aynı girdi için her zaman aynı sonucu vereceği için yazmamız gerekir*/
BEGIN 
   DECLARE v_result DECIMAL(10,2);
   SET v_result = p_price * 1.20;
   RETURN v_result; 
END //
DELIMITER ;
SELECT fn_add_vat(200.000) AS 'VAT Calculation Result'; /*ham fiyatı 200.000 olan ürünün kvd li fiyatı*/
SELECT productname, product_price AS 'Row Price', fn_add_vat(product_price) AS 'Price Including VAT' FROM products; /*product tablosundan ilk fiyatları ve kdv li fiyatları çağırdık */

/*2.function:Destek Talebi Durumunu Şıklaştırma*/
DROP FUNCTION IF EXISTS fn_get_ticket_status_text;
DELIMITER // 
CREATE FUNCTION fn_get_status_text(
     p_status VARCHAR(50)
)
RETURNS VARCHAR(50) CHARACTER SET utf8mb4 /*CHARACTER SET utf8mb4 ekledik çünkü bu, verilerin hangi karakter kodlamasıyla saklanacağını belirlemek için kullanılır.*/
DETERMINISTIC
BEGIN
   DECLARE v_status_text VARCHAR(50);
   IF p_status='Open' THEN 
      SET v_status_text = '🟢 Open - Solution pending';
   ELSEIF p_status='In Progress' THEN /*MySQL de else if yazmak hata verir bu sebeple bitişik tek kelime gibi yazmamız gerekir, yoksa bir end if daha bekler*/ 
        SET  v_status_text ='🟡 In Progress - Under Review';
   ELSE 
     SET v_status_text = '🔴 - Closed';
   END IF;
  
  RETURN v_status_text;
END //
DELIMITER ;
SELECT ticket_id, customer_id, fn_get_status_text(status) AS 'Ticket Status' FROM support_tickets; /*sistemde bekleyen talebin güncel durumunu sorgulama querysi */
 
 /*3.function: Ürünün Toplam Sepet Tutarını Hesaplama*/
 DROP FUNCTION IF EXISTS fn_calculate_item_total;
 DELIMITER //  
 CREATE FUNCTION fn_calculate_item_total(
      p_quantity INT, 
      p_unit_price DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN 
      DECLARE v_subtotal DECIMAL(10,2); /*ara toplam*/
      DECLARE v_grand_total DECIMAL(10,2); /*kdv dahil toplam*/
      SET v_subtotal = p_quantity * p_unit_price;
      SET v_grand_total = fn_add_vat(v_subtotal);
      RETURN v_grand_total;  
END //
DELIMITER ;
SELECT fn_calculate_item_total(2, 150.00) AS 'VAT-Inclusive Total for 2 Items of 150 TL'; /*kdv dahil fatura tutarı hesaplamaca*/
SELECT fn_calculate_item_total (5,100.00) AS 'VAT-Inclusive Total for 5 Items of 150 TL';

/*4.function: Müşterinin Toplam Sipariş Sayısını Bulma*/
DROP FUNCTION IF EXISTS fn_get_customer_order_count;
DELIMITER //
CREATE FUNCTION  fn_get_customer_order_count(
        p_customer_id INT
)
RETURNS INT 
DETERMINISTIC
BEGIN 
     DECLARE v_order_count INT DEFAULT 0; /*değişken tanımı */
       SELECT COUNT(*) INTO v_order_count
     FROM orders
     WHERE customer_id = p_customer_id; /*orders tablosuna gidip o müşterinin siparişlerini sayıp kutuya atıyoruz*/
    
     RETURN v_order_count;
END //
DELIMITER ;
SELECT customer_id, company_name, fn_get_customer_order_count(customer_id) AS 'Total Order Count' FROM customers; /*orders tablosundan her müşter veya siparişi yoksa 0) gıcır gıcır listelenecek!
 
 /*5.Function:Müşterinin Güncel Kalan Net Borcunu Hesaplama*/
 DROP FUNCTION IF EXISTS fn_customer_balance;
 DELIMITER //
 CREATE FUNCTION fn_customer_balance(
        p_customer_id INT
)
RETURNS INT
DETERMINISTIC
BEGIN
      DECLARE v_total_invoiced DECIMAL(10,2) DEFAULT 0; /*mişteri için toplam borç*/
    DECLARE v_total_paid DECIMAL(10,2) DEFAULT 0; /*müşterinin ödediği toplam para*/
    DECLARE v_remaining_debt DECIMAL(10,2) DEFAULT 0; /*Kalan borç*/
    
    SELECT COALESCE(SUM(i.total_amount), 0) INTO v_total_invoiced /*faturaların toplamını hesapla ve bir değişkene koy null ise 0 yap*/
    FROM orders o
    JOIN invoices i ON o.order_id = i.order_id  /*orders tablosunu invoices ile birleştirdik*/
    WHERE o.customer_id = p_customer_id; 

    SELECT COALESCE(SUM(p.amount), 0) INTO v_total_paid /*tüm ödemeelri topladık yoksa nuul ise yani 0 koy ve sonucu değişkene koy*/
    FROM orders o
    JOIN invoices i ON o.order_id = i.order_id /*orders tablosunu invoices ile birleştirdik*/
    JOIN payments p ON i.invoice_id = p.invoice_id /*invoices i payments ile birleştirdik*/
    WHERE o.customer_id = p_customer_id;
 
    SET v_remaining_debt = v_total_invoiced - v_total_paid; /*Kalan borcu bulmak için total borçtan ödeneni çıkarttık*/
    RETURN v_remaining_debt;
END //
DELIMITER ;
SELECT customer_id, company_name, fn_customer_balance(customer_id) AS 'Current Net Debt (TL)' FROM customers; /*her müşterinin şu an ne kadar borcu var*/

/*TRANSACTIONS*/ /*11.GÜN*/
/*1.-2.GÖREV:GÜVENLİ SİPARİŞ */
/*siparişi onaylama kısmı */
BEGIN;
UPDATE orders  
SET status='Confirmed' /*Siparişi Draft durumundan Confirmed durumuna geçirmek için */
WHERE order_id=5 AND status='Draft'; /* sadece sipariş numarası 5 olan ürünü güncellenir ve mevcut durumu draft ise. WHERE status draft ise aynı sipariş iki kez onaylanırsa iki stok oluşmaması için.*/

/*fatura oluşturma*//*verileri elimizle yazmak istemediğimizde inser + select kullanırız*/
INSERT INTO invoices(order_id,invoice_no,total_amount) /*hedef tabloya 1 satır ekleyeceğim*/
SELECT order_id , 'INV-2026-00010', total_order_amount /*veri üretim kısmı yani 3 veri üretiyormuş. order_id db den gelir, invoice_no sbt değer ve total_order_amount ise view dan gelir*/
FROM vw_order_total
WHERE order_id=5;
COMMIT;

SELECT order_id, customer_id, status, created_by FROM orders WHERE order_id = 5; /*1.görevin denemesi*/
SELECT order_id, invoice_no, total_amount FROM invoices WHERE order_id = 5; /*2.görevin denemesi*/

/*12.GÜN*/
/*INDEXLEME VE PERFORMANS*/
EXPLAIN ANALYZE
SELECT * FROM orders 
WHERE customer_id = 1; /*bu şekilde tek tel seqscan yaptı yani tek tek bütün satırları taradı*/ 

CREATE INDEX idx_order_items_order_id
ON orders(order_id);  

CREATE INDEX idx_order_items_product_id
ON order_items(product_id); /*ürün fihristi*/

EXPLAIN ANALYZE
SELECT * FROM order_items
IGNORE INDEX ( idx_order_items_product_id); /*indexi kullanmasını istemediğimiz için ignoreladık onu önce, ardından da test kodunu koyduk. Böylece fihristi atıp tüm tabloyu taradığı Seq Scan anı burada olur*/

CREATE INDEX idx_stock_movements_product_warehouse
ON stock_movements(product_id, warehouse_id); /*composite index*/

CREATE INDEX idx_payments_invoice_id
ON payments(invoice_id);

/*SON AŞAMA: 10.000 TEST VERİSİ ÜRETME*/ 
DROP INDEX fk_orders ON order_items;
DROP INDEX idx_order_items_product_id ON order_items; /*öncelikle hızda bir aksama olmaması adına bir önceki yazdığımız indexleri diliyoruz ki 100.000 veri eklenirken sistem yavaşlamasın*/

DROP PROCEDURE IF EXISTS sp_generate_bulk_data;
DELIMITER //
CREATE PROCEDURE sp_generate_bulk_data()
BEGIN 
  DECLARE i INT DEFAULT 1; /*i adında bir sayaç atıyoruz ve onu 1 den başlatıyoruz*/
 
  WHILE i <= 10000 DO /*100.000 veri el ile yazılamayacağı için loop yapıyoruz ve DO kontrol yapısını ifade eder yani bu kodda aslında şunu der: sayaç i 10000 e eşit veya küçük olduğu sürece ŞUNU YAP: der ve loop bloğunu incelemeye başlar*/
      INSERT INTO order_items (order_id, product_id, quantity, unit_price) 
      VALUES (3, 2, 0, 50.00); /*döngünün içine girdik ve 3 numaralı siparişe 100.000 veri atamış olduk loop old. için*/
      SET i = i + 1; /*sonsuz döngüye girmemesi için sayacı 1 arttıran komut*/
END WHILE;
END //
DELIMITER ;
CALL sp_generate_bulk_data();

EXPLAIN ANALYZE 
SELECT * FROM order_items /*performans kanıtı*/
WHERE product_id = 2; /*İndeksin sistemi ne kadar hızlandırdığını sayısal olarak kanıtlamak için elimizdeki "Hızlı Rapor"dur.*/

EXPLAIN ANALYZE 
SELECT * FROM order_items IGNORE INDEX (idx_order_items_product_id)
WHERE product_id = 2; /*İndeks olmasaydı sistemin yavaş olacağını göstermek için elimizdeki yavaş rapordur. Yani kıyaslama yapabilmek için bu koda ihtiyacımız var.*/

SELECT * FROM order_items 
WHERE product_id = 2 
LIMIT 100; /*canlı veriyi görme kodu. İlk 100 veriyi getirdi(doğruluk kanıtı)*/