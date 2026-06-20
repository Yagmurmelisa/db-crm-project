USE crm_project;

/*12.GÜN*/
/*INDEXLEME VE PERFORMANS*/
CREATE INDEX idx_order_items_order_id ON orders(order_id);  

CREATE INDEX idx_order_items_product_id ON order_items(product_id); /*ürün fihristi*/

CREATE INDEX idx_stock_movements_product_warehouse ON stock_movements(product_id, warehouse_id); /*composite index*/

CREATE INDEX idx_payments_invoice_id ON payments(invoice_id);