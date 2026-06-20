USE crm_project;

/*TRIGGERS*/ 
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

/*2.procedure: ÜRÜNLERİN GENEL GÜNCEL FİYAT VE STOĞU GÖRÜNTÜLEME*/
DROP PROCEDURE IF EXISTS sp_urun_detail;
DELIMITER //
CREATE PROCEDURE sp_urun_detail(
   IN p_product_id INT              /*parametreler*/
)
BEGIN 
  SELECT product_id, productname, product_price, stock_quantity
  FROM products
  WHERE product_id=p_product_id;
END //
DELIMITER ;

/*3.procedure: TEK KOMUTLA YENİ SİPARİŞ OLUŞTURMA*/
DROP PROCEDURE IF EXISTS sp_create_order;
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

/*SON AŞAMA: 10.000 TEST VERİSİ ÜRETME PROSEDÜRÜ*/ 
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