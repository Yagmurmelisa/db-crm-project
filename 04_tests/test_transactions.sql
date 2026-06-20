USE crm_project;

/*TRANSACTIONS*/ /*11.GÜN*/
/*1.-2.GÖREV:GÜVENLİ SİPARİŞ */
/*siparişi onaylama kısmı */
BEGIN;
UPDATE orders  
SET status='Confirmed' /*Siparişi Draft durumundan Confirmed durumuna geçirmek için */
WHERE order_id=5 AND status='Draft'; /* sadece sipariş numarası 5 olan ürünü güncellenir ve mevcut durumu draft ise.*/

/*fatura oluşturma*/
INSERT INTO invoices(order_id,invoice_no,total_amount) /*hedef tabloya 1 satır ekleyeceğim*/
SELECT order_id , 'INV-2026-00010', total_order_amount 
FROM vw_order_total
WHERE order_id=5;
COMMIT;

SELECT order_id, customer_id, status, created_by FROM orders WHERE order_id = 5; /*1.görevin denemesi*/
SELECT order_id, invoice_no, total_amount FROM invoices WHERE order_id = 5; /*2.görevin denemesi*/

-- 1. VIEW TESTİ (Sipariş Toplamları)
SELECT * FROM vw_order_total; /*1. view ın testi*/

-- PERFORMANCE & INDEXING TESTS
EXPLAIN ANALYZE
SELECT * FROM orders 
WHERE customer_id = 1; /*bu şekilde tek tel seqscan yaptı yani tek tek bütün satırları taradı*/ 

-- 10.000 VERİ YÜKLENDİKTEN SONRAKİ ANALİZ ŞOVU:
EXPLAIN ANALYZE 
SELECT * FROM order_items /*performans kanıtı*/
WHERE product_id = 2; /*İndeksin sistemi ne kadar hızlandırdığını sayısal olarak kanıtlamak için elimizdeki "Hızlı Rapor"dur.*/

EXPLAIN ANALYZE 
SELECT * FROM order_items IGNORE INDEX (idx_order_items_product_id)
WHERE product_id = 2; /*İndeks olmasaydı sistemin ne kadar acı çekeceğini hocaya göstermek için elimizdeki yavaş rapordur.*/

-- CANLI VERİ DOĞRULUK KONTROLÜ
SELECT * FROM order_items 
WHERE product_id = 2 
LIMIT 100; /*canlı veriyi görme kodu. İlk 100 veriyi getirdi(doğruluk kanıtı)*/