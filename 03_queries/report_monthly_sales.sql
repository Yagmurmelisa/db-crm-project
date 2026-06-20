USE crm_project;

/*report:2 Kategori Bazlı Satış ve Ciro Raporu*/
SELECT c.name AS 'Categories Name' , COUNT(oi.item_id) AS 'Num Of Order Items', 
SUM(oi.quantity) AS 'Num Of Quantity' , SUM(oi.quantity * oi.unit_price) AS 'Total Revenue'
FROM order_items oi
JOIN products p ON oi.product_id=p.product_id 
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.name;

-- 4. VIEW AY BAZLI SATIŞ TOPLAMI ÜRETME TESTİ
SELECT * FROM vw_monthly_sales; /*test kodu */