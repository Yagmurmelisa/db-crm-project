USE crm_project;

-- GÜN 1 ve 2 UPDATELER VE AGGRESSIVE TESTLER
UPDATE users SET is_active=0 WHERE user_id=1; /*userid si 1 olan kişinin aktiflik durumu 0 olarak güncellendi*/
SELECT * FROM users WHERE user_id=1; 
UPDATE users SET email=NULL WHERE user_id IN(2,4); /*user id si 2 ve 4 olan kişilerin mailleri null olarak güncellendi*/
SELECT * FROM users WHERE email IS NULL; /*maili null olarak güncelledikten sonra null olanları gösteren quer*/
SELECT * FROM users WHERE email IS NOT NULL ORDER BY user_id ASC; /*maili null olarak güncelledik sonra da olmayanları isteyen sorgu*/

-- GÜN 3 GÜNCELLEMELER VE SİLME TESTLERİ
UPDATE customer_addresses SET city='İzmir' 
WHERE customer_id=1 AND address_title='Central Office';
DELETE FROM customer_addresses WHERE address_id = 2;

-- GÜN 4 GÜNCELLEME VE TRIGGER TESTLERİ
UPDATE products SET stock_quantity=47 WHERE product_id=1; /*ürün id si 1 olan ürürnün stockunu 47 olarak güncelledik*/
UPDATE support_tickets SET assigned_to=2 , status='In Progress' WHERE ticket_id=1; /*ticket_id = 1 olan talebi görüldü ve çözülebilmesi için sistemdeki 2 ID'li personele atanacak ve status 'In Progress' olarak değiştirilecek*/
SELECT * FROM support_tickets WHERE ticket_id=1; /*ticlet_id=1 için değiştirilen bilgilerin testi kodu */ 

-- GÜN 5, 6, 7 UPDATELER
UPDATE products SET category_id = 1 WHERE product_id = 1; /* Coffee-Beverages (1)*/
UPDATE products SET category_id = 2 WHERE product_id = 2; /* Ekmek-Food (2)*/
UPDATE products SET category_id = 2 WHERE product_id = 3; /* Kurabiye-Food (2)*/
UPDATE products SET category_id = 5 WHERE product_id = 4; /* Kupa-Cup (5)*/
UPDATE products SET category_id = 5 WHERE product_id = 5; /* Pena-Cup (5)*/
UPDATE products SET category_id = 6 WHERE product_id = 6; /* Çanta-Fashion (6)*/

-- 1. TRIGGER (Fiyat Güncelleme Loglama Testi)
UPDATE products SET product_price = 150.00 WHERE product_id = 1;
SELECT * FROM audit_log; /*updateleyip triggerin çalışma haline baktık*/

-- 2. TRIGGER (Stoktan Düşme Testi)
SELECT product_id,productname, stock_quantity FROM products WHERE product_id=1; /*product id'si 1 olan ürünün stock'unu kontrol ettik*/

-- 3. TRIGGER (İptal Edip Stoğu Geri Yükleme Testi)
SELECT product_id,productname, stock_quantity FROM products WHERE product_id=1; 
DELETE FROM order_items WHERE product_id = 1 AND order_id = 1; /*siparişi iptal etme testt kodu*/

-- PROCEDURES ÇAĞRILARI VE TESTLERİ
CALL sp_product_summary(); /*procedure sonucunu görmemiz için test kodu*/
CALL sp_urun_detail(5); /*bir ürün id si atayarak baktık test code*/
CALL sp_create_order(1, 1, 1, 2, 150.00);
SELECT product_id, productname, stock_quantity FROM products WHERE product_id = 1; 
CALL sp_receive_payment(1, 300); /*1 numaralı faturaya 300 TL ödeme fırlattık*/