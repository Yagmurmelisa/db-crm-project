USE crm_project;

/*10.GÜN*/ 
/*FUNCTIONS*/
/*1.Function:KDV hesaplama*/
DROP FUNCTION IF EXISTS fn_add_vat;
DELIMITER //
CREATE FUNCTION fn_add_vat(
      p_price DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC /*aynı girdi için her zaman aynı sonucu vereceği için yazmamız gerekir*/
BEGIN 
   DECLARE v_result DECIMAL(10,2);
   SET v_result = p_price * 1.20;
   RETURN v_result; 
END //
DELIMITER ;

/*2.function:Destek Talebi Durumunu Şıklaştırma*/
DROP FUNCTION IF EXISTS fn_get_status_text;
DELIMITER // 
CREATE FUNCTION fn_get_status_text(
     p_status VARCHAR(50)
)
RETURNS VARCHAR(50) CHARACTER SET utf8mb4 /*CHARACTER SET utf8mb4 ekledik çünkü bu, verilerin hangi karakter kodlamasıyla saklanacağını belirlemek için kullanılır.*/
DETERMINISTIC
BEGIN
   DECLARE v_status_text VARCHAR(50);
   IF p_status='Open' THEN 
      SET v_status_text = '🟢 Open - Solution pending';
   ELSEIF p_status='In Progress' THEN /*MySQL de else if yazmak hata verir bu sebeple bitişik tek kelime gibi yazmamız gerekir, yoksa bir end if daha bekler*/ 
      SET  v_status_text ='🟡 In Progress - Under Review';
   ELSE 
      SET v_status_text = '🔴 - Closed';
   END IF;
  
   RETURN v_status_text;
END //
DELIMITER ;
 
/*3.function: Ürünün Toplam Sepet Tutarını Hesaplama*/
DROP FUNCTION IF EXISTS fn_calculate_item_total;
DELIMITER //  
CREATE FUNCTION fn_calculate_item_total(
      p_quantity INT, 
      p_unit_price DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN 
      DECLARE v_subtotal DECIMAL(10,2); /*ara toplam*/
      DECLARE v_grand_total DECIMAL(10,2); /*kdv dahil toplam*/
      SET v_subtotal = p_quantity * p_unit_price;
      SET v_grand_total = fn_add_vat(v_subtotal);
      RETURN v_grand_total;  
END //
DELIMITER ;

/*4.function: Müşterinin Toplam Sipariş Sayısını Bulma*/
DROP FUNCTION IF EXISTS fn_get_customer_order_count;
DELIMITER //
CREATE FUNCTION  fn_get_customer_order_count(
      p_customer_id INT
)
RETURNS INT 
DETERMINISTIC
BEGIN 
      DECLARE v_order_count INT DEFAULT 0; /*değişken tanımı */
      SELECT COUNT(*) INTO v_order_count
      FROM orders
      WHERE customer_id = p_customer_id; /*orders tablosuna gidip o müşterinin siparişlerini sayıp kutuya atıyoruz*/
    
      RETURN v_order_count;
END //
DELIMITER ;
 
/*5.Function:Müşterinin Güncel Kalan Net Borcunu Hesaplama*/
DROP FUNCTION IF EXISTS fn_customer_balance;
DELIMITER //
CREATE FUNCTION fn_customer_balance(
      p_customer_id INT
)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE v_total_invoiced DECIMAL(10,2) DEFAULT 0; /*mişteri için toplam borç*/
    DECLARE v_total_paid DECIMAL(10,2) DEFAULT 0; /*müşterinin ödediği toplam para*/
    DECLARE v_remaining_debt DECIMAL(10,2) DEFAULT 0; /*Kalan borç*/
    
    SELECT COALESCE(SUM(i.total_amount), 0) INTO v_total_invoiced /*faturaların toplamını hesapla ve bir değişkene koy null ise 0 yap*/
    FROM orders o
    JOIN invoices i ON o.order_id = i.order_id  /*orders tablosunu invoices ile birleştirdik*/
    WHERE o.customer_id = p_customer_id; 

    SELECT COALESCE(SUM(p.amount), 0) INTO v_total_paid /*tüm ödemeelri topladık yoksa nuul ise yani 0 koy ve sonucu değişkene koy*/
    FROM orders o
    JOIN invoices i ON o.order_id = i.order_id /*orders tablosunu invoices ile birleştirdik*/
    JOIN payments p ON i.invoice_id = p.invoice_id /*invoices i payments ile birleştirdik*/
    WHERE o.customer_id = p_customer_id;
 
    SET v_remaining_debt = v_total_invoiced - v_total_paid; /*Kalan borcu bulmak için total borçtan ödeneni çıkarttık*/
    RETURN v_remaining_debt;
END //
DELIMITER ;