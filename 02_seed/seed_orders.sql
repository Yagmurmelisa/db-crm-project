USE crm_project;

INSERT INTO orders(customer_id , created_by)
VALUES (1,1); /*create_by biz olduk ve id mizi 1 varsaydık*/

INSERT INTO order_items(order_id, product_id, quantity, unit_price)
VALUES 
(1 , 6 , 1 , 2450.000),
(1 , 1 , 4 , 480.00);

INSERT INTO support_tickets (customer_id)
VALUES (3); /*Sipariş adresi yanlış girilmiş, acil düzelmeli; bu talebi sisteme girme işi*/

INSERT INTO orders (customer_id, created_by) 
VALUES  
(3, 1),
(4, 2), 
(1, 3), 
(2, 4); 

INSERT INTO invoices (order_id, invoice_no, total_amount) 
VALUES 
(1, 'INV-2026-001', 650.00),  
(2, 'INV-2026-002', 500.00),  
(3, 'INV-2026-003', 300.00); 

INSERT INTO payments (invoice_id, amount, payment_date) 
VALUES (1, 650.00, '2026-06-05 10:30:00'), 
       (2, 250.00, '2026-06-05 11:15:00'); /*2 nolu faturanın yarısı ödendi*/

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES 
(1, 1, 2, 150.00), /* 1 nolu siparişe 2 adet 150 TL'lik ürün (Beverages)*/
(1, 2, 1, 350.00), /*1 nolu siparişe 1 adet 350 TL'lik ürün (Food)*/
(2, 3, 5, 100.00), /* 2 nolu siparişe 5 adet 100 TL'lik ürün (Cup)*/
(3, 4, 1, 300.00); /* 3 nolu siparişe 1 adet 300 TL'lik ürün (Fashion)*/

-- VE 10.000 VERİYİ BİR SANİYEDE BASAN O MEŞHUR FABRİKA TETİKLEMESİ:
CALL sp_generate_bulk_data();