USE crm_project;

-- 2. FUNCTION TESTİ (Bilet Durumu)
SELECT ticket_id, customer_id, fn_get_status_text(status) AS 'Ticket Status' FROM support_tickets; /*sistemde bekleyen talebin güncel durumunu sorgulama querysi */

-- 5. VIEW TESTİ (Açık Biletler)
SELECT * FROM vw_open_tickets; /*test kodu */