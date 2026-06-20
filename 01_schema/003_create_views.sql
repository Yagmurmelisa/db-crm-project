USE crm_project;

/*8.Gün*/ /*VIEWS PART AŞAMA 5*/
/*1.VIEW SİPARİŞ TOPLAMLARI*/
CREATE VIEW vw_order_total AS 
SELECT o.order_id ,o.order_date,
COALESCE(SUM(oi.quantity *oi.unit_price),0) AS total_order_amount  /*bu kod sepet boş ise NULL değeri yerine 0 yazması için yazdık. Çünkü tabloda NULL yazısını görmek istemiyoeuz*/
FROM orders o 
LEFT JOIN order_items oi ON o.order_id=oi.order_id  /*order tablosundaki her bilgiyi getir order_id değerine sahip kayıtlar order_items tablosunda varsa onları da ekle, yoksa NULL göster*/
GROUP BY o.order_id, o.order_date;

/*2.VIEW ÜRÜN BAZLI MEVCUT STOK GÖRÜNÜMÜ*/
CREATE VIEW vw_product_stock AS 
SELECT p.product_id , p.productname,
COALESCE(SUM(sm.qty),0) AS current_stock
FROM products p 
LEFT JOIN stock_movements sm ON p.product_id=sm.product_id AND sm.movement_type = 'IN'
GROUP BY p.product_id, p.productname;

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
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month, COUNT(DISTINCT o.order_id) AS total_orders, SUM(oi.quantity * oi.unit_price) AS monthly_revenue
FROM orders o
JOIN order_items oi ON o.order_id=oi.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m');

/*5.VIEW AÇIK DESTEK TALEPLERİ GÖRÜNÜMÜ*/
CREATE VIEW vw_open_tickets AS
SELECT st.ticket_id, c.company_name, u.username, st.status
FROM support_tickets st
JOIN customers c ON st.customer_id=c.customer_id  /*her müşterinin mutlaka bir ticket ı olmak zorunda oldugu için burada inner join kullandık*/ 
LEFT JOIN users u ON st.assigned_to=u.user_id  /*ticket'a atanmış user olabilir de olmayabilir de */ 
WHERE st.status='Open' OR st.status='In Progress'; /*statusu open YA DA VEYA süreçte olanları getir */