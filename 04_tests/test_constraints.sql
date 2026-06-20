USE crm_project;

-- GÜN 1 ve 2 SORGULAR VE TESTLER
SELECT * FROM users WHERE is_active=1;
SELECT * FROM users;
SELECT email FROM users WHERE user_id=4;
SELECT COUNT(*) AS total_user FROM users; /*sistemdeki toplam insan sayısı*/
SELECT COUNT(*) AS total_num FROM users GROUP BY is_active;/*userları aktifliklerine göre grupla ve sayılarını bul*/
SELECT * FROM users WHERE username= 'Mike'; /*çıktıyı ggörmek istedik*/
SELECT * FROM users WHERE is_active=0; /*pasif kullanıcıları raporlama*/

-- GÜN 3 SORGULAR VE TESTLER
SELECT u.username, r.rolename 
FROM user_roles ur
JOIN users u ON ur.user_id = u.user_id
JOIN roles r ON ur.role_id = r.role_id;  /* gerçek kullanıcılara gerçek rolleri atama işi*/

SELECT  u.username , u.user_id, ur.role_id
FROM users u
LEFT JOIN user_roles ur ON u.user_id= ur.user_id
WHERE ur.role_id IS NULL;  /*sistemde var olan ama role atanmamış userları çağırırken*/

SELECT COUNT(*) FROM customers;
SELECT * FROM customers WHERE tax_no IS NULL; /*tax_no su null olanları çağırdık ama hiçbiri öyle değildi o yüzden null çıktı */
SELECT city, COUNT(*) AS totaladdress FROM customer_addresses GROUP BY city; /* müşterileri şehir bazlı gruplama */

-- GÜN 4 SORGULAR VE TESTLER
SELECT * FROM products WHERE stock_quantity < 50; /*stokta kritik seviyede olan ürünleri bulma*/ 
SELECT * FROM products WHERE stock_quantity > 50;
SELECT * FROM products WHERE product_price >100.00; /*fiyatı 100,00 den büyük ürünleri bulma*/
SELECT * FROM order_items;
SELECT * FROM products WHERE productname LIKE '%kurabiye%'; /*içinde kurabiye geçen şirketleri listeleme işlemi*/
SELECT * FROM products WHERE productname LIKE 'C%'; /*C ile başlayanları getir*/
SELECT * FROM products WHERE productname LIKE '%ı'; /*sonu ı ile biten*/

SELECT sm.qty , w.name   
FROM stock_movements sm
JOIN warehouses w ON sm.warehouse_id=w.warehouse_id; /*depo ismi ve miktarını birleştirme*/

SELECT sm.product_id , w.name , sm.qty
FROM stock_movements sm
JOIN warehouses w ON sm.warehouse_id= w.warehouse_id
WHERE w.name='Main warehouse'; /*ana depodaki ürünlerin stok durumunu raporlama*/

SELECT * FROM support_tickets WHERE ticket_id=1; /* yukarıdaki girilen verinin testi*/

-- GÜN 5, 6, 7 TESTLER
SELECT * FROM categories;  /*test için kategori verileri eklendi ve test edildi*/
SELECT * FROM customer_addresses;
SELECT * FROM customer_contacts; /*veri atadık test ettik*/ 
SELECT * FROM invoices;
SELECT * FROM invoices WHERE total_amount>400.00; /*faturalar içinden total_amount u 400.00 dan büyük olanları getiren sorgu*/
SELECT * FROM payments WHERE amount<500.00; /*ödemeler arasından amount değeri 500.00 dan küçük olan ödemenin tüm bilgilerini getiren query*/
SELECT i.invoice_no , p.amount FROM invoices i 
JOIN payments p ON i.invoice_id=p.invoice_id; /*hangi faturatura numarasına ne kadar ödeme yapıldığını yan yana gösteren query*/

-- GÜN 10 FUNCTION TESTLERİ
SELECT fn_add_vat(200.000) AS 'VAT Calculation Result'; /*ham fiyatı 200.000 olan ürünün kvd li fiyatı*/
SELECT productname, product_price AS 'Row Price', fn_add_vat(product_price) AS 'Price Including VAT' FROM products; /*product tablosundan ilk fiyatları ve kdv li fiyatları çağırdık */
SELECT fn_calculate_item_total(2, 150.00) AS 'VAT-Inclusive Total for 2 Items of 150 TL'; /*kdv dahil fatura tutarı hesaplamaca*/
SELECT fn_calculate_item_total (5,100.00) AS 'VAT-Inclusive Total for 5 Items of 150 TL';