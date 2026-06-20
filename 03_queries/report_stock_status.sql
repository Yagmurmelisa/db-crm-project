USE crm_project;

/*report3:Kritik Stok Raporu*/
SELECT p.productname AS 'Name Of Product', w.name AS 'Main Warehouses',
SUM(sm.qty) AS 'Total Stock in Warehouse'
FROM stock_movements sm
JOIN products p ON sm.product_id=p.product_id
JOIN warehouses w ON sm.warehouse_id=w.warehouse_id
WHERE sm.movement_type='IN'
GROUP BY p.productname , w.name
HAVING SUM(sm.qty)<50;

-- 2. VIEW TESTİ (Stok Durumu)
SELECT * FROM vw_product_stock;