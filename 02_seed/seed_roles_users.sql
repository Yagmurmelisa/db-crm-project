USE crm_project;

INSERT INTO users (username, email, is_active)
VALUES 
('Rachel Green','rachel.green@frnd.com', '1'),
('Monica Geller','monica.geller@frnd.com', '1'),
('Ross Geller', 'ross.geller@frnd.com', '0'),
('Chandler Bing','chandler.bing@frnd.com','1'),
('Joey Tribbiani', 'joey@friends.com','1'),
('Gunther', 'gunther@centralperk.com','0'),
('Phoebe Buffay', 'phoebe@friends.com','0');

/*2.GÜN*/
INSERT INTO users (username, email, is_active) VALUES ('Janice', 'rachel.green@frnd.com', '1'); /*Farklı kullanıcıya aynı maili atadığımızda unique contraint ine girmiş olur */
INSERT INTO users (username , email) VALUES ('Mike', 'mike@friends.com'); /*mike adında yeni bir kullanıcı atandı ama aktifliği yok, otomatik deper mantığı */

INSERT INTO roles (rolename)  /* rolleri ekledik*/
VALUES ('Manager'), ('Admin'),('Customer');

INSERT INTO user_roles (user_id, role_id)
VALUES 
(1, 1), 
(2, 2),  
(4, 3); 

TRUNCATE TABLE user_roles;    /*verilerin kayma durumu dolayısı ile verielri temzileme işleri yaptık */
INSERT INTO user_roles (user_id, role_id) 
VALUES ((SELECT user_id FROM users WHERE username = 'Rachel Green' LIMIT 1), 1);  /*Rachel Green'i bul ve Admin yap*/
INSERT INTO user_roles (user_id, role_id) 
VALUES ((SELECT user_id FROM users WHERE username = 'Monica Geller' LIMIT 1), 2);  /*Monica Geller'ı bul ve Manager yap*/
INSERT INTO user_roles (user_id, role_id) 
VALUES ((SELECT user_id FROM users WHERE username = 'Chandler Bing' LIMIT 1), 3);  /*Chandler Bing'i bul ve Customer yap*/