USE crm_project;

/*REPORT PART*/
/*report1: Müşteri Sipariş Sayısı Raporu (COUNT & GROUP BY)*/
SELECT c.company_name AS 'Customer Name' , COUNT(o.order_id) AS 'Total Num Of Order'
FROM customers c
JOIN orders o ON c.customer_id=o.customer_id
GROUP BY c.company_name; /*sayıdan bahsettiği için count kullanırız bir de count un vs. oldugu yerde group by kullanılmalıdır*/

/*report4:Fatura ve Ödeme Eşleştirme Raporu*/
SELECT i.invoice_no AS 'Invoice Number', i.total_amount,
COALESCE(SUM(p.amount), 0) AS 'Total Amount Paid'
FROM invoices i 
LEFT JOIN payments p ON i.invoice_id = p.invoice_id
GROUP BY i.invoice_no, i.total_amount;

-- 5. FUNCTION TESTİ (Borç Durumu)
SELECT customer_id, company_name, fn_customer_balance(customer_id) AS 'Current Net Debt (TL)' FROM customers; /*her müşterinin şu an ne kadar borcu var*/

-- 3. VIEW TESTİ (Müşteri Borç Görünümü)
SELECT * FROM vw_customer_balance;