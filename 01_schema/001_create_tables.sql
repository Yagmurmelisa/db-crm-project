CREATE DATABASE IF NOT EXISTS crm_project;
USE crm_project;

DROP TABLE IF EXISTS users;   /*1.GÜN*/
CREATE TABLE users (
user_id INT AUTO_INCREMENT PRIMARY KEY,
username VARCHAR(55) NOT NULL,
email VARCHAR(100) UNIQUE, 
is_active BOOLEAN NOT NULL DEFAULT TRUE
);

DROP TABLE IF EXISTS roles;    /*3.gün*/
CREATE TABLE roles (
role_id INT AUTO_INCREMENT PRIMARY KEY,
rolename VARCHAR(100) NOT NULL UNIQUE
);

DROP TABLE IF EXISTS user_roles;
CREATE TABLE user_roles (    /* N-M relations*/
user_id INT NOT NULL,
role_id INT NOT NULL,
PRIMARY KEY (user_id , role_id),
FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
FOREIGN KEY (role_id) REFERENCES roles(role_id) ON DELETE CASCADE
);

CREATE TABLE customers (
customer_id INT AUTO_INCREMENT PRIMARY KEY,
company_name VARCHAR(55) NOT NULL, 
tax_no VARCHAR(11) NOT NULL UNIQUE, /* Sonradan değiştirilen VARCHAR(11) yapısı şemaya çekildi */
is_active BOOLEAN DEFAULT TRUE,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP   /*kayıt tutulma zamanını otomatik tutmak için kullanılır*/
);

CREATE TABLE IF NOT EXISTS customer_addresses (
address_id INT AUTO_INCREMENT PRIMARY KEY,
customer_id INT NOT NULL,
city VARCHAR(20) NOT NULL,
address_title VARCHAR(100) NOT NULL,
address_text VARCHAR(265) NOT NULL, 
is_default BOOLEAN DEFAULT FALSE, /*müşterinin birden fazla adresi olduğunda hangisinin varsayılan oldugunu anlamak için*/
FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE,
CONSTRAINT unique_customer_address UNIQUE (customer_id, address_title) /*karşılaştığımız aynı adresten iki tane satır olduğu için onu composite unique cons. yaptık */
);

/*4.gün*/
CREATE TABLE products (
product_id INT AUTO_INCREMENT PRIMARY KEY,
category_id INT, /* Sonradan eklenen alanlar doğrudan şemaya çekildi */
sku VARCHAR(50) UNIQUE, /* Sonradan eklenen alan */
productname VARCHAR(100) NOT NULL,
product_price DECIMAL(10,3) NOT NULL,
stock_quantity INT DEFAULT 0,
CONSTRAINT chk_product_price CHECK (product_price>=0),
CONSTRAINT chk_stock_quantity CHECK (stock_quantity>=0)
);

CREATE TABLE orders(
order_id INT AUTO_INCREMENT PRIMARY KEY,
customer_id INT NOT NULL,
created_by INT NOT NULL,  /*siparişi giren müşteri için*/
order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP, 
status VARCHAR(20) DEFAULT 'draft', /*orders tablosuna status eklemeyi unutmuşuz o yüzden bu şekilde ekledik*/
CONSTRAINT fk_customers FOREIGN KEY (customer_id)  REFERENCES customers(customer_id),
CONSTRAINT fk_users FOREIGN KEY (created_by) REFERENCES users(user_id)
);

CREATE TABLE order_items(
item_id INT AUTO_INCREMENT PRIMARY KEY,
order_id INT NOT NULL,
product_id INT NOT NULL, 
quantity INT NOT NULL,
unit_price DECIMAL (10,3) NOT NULL,
CONSTRAINT fk_orders FOREIGN KEY (order_id) REFERENCES orders(order_id),
CONSTRAINT fk_products FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE warehouses(
warehouse_id INT AUTO_INCREMENT PRIMARY KEY, 
name VARCHAR(55) NOT NULL
);

CREATE TABLE stock_movements(
movement_id INT AUTO_INCREMENT PRIMARY KEY,
warehouse_id INT NOT NULL,
product_id INT NOT NULL, 
movement_type VARCHAR(55) NOT NULL, 
qty INT NOT NULL,
CONSTRAINT fk_stock_products FOREIGN KEY (product_id) REFERENCES products(product_id),
CONSTRAINT fk_warehouses FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
);

CREATE TABLE support_tickets (
ticket_id INT AUTO_INCREMENT PRIMARY KEY,
customer_id INT NOT NULL,
assigned_to INT, 
status VARCHAR(25) DEFAULT 'Open', 
CONSTRAINT fk_support_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
CONSTRAINT fk_support_user FOREIGN KEY (assigned_to) REFERENCES users(user_id)
);

/*5.,6.,7.Gün*/
CREATE TABLE categories(
category_id INT AUTO_INCREMENT PRIMARY KEY,
name VARCHAR(50) NOT NULL 
);

-- Dış anahtar kısıtlaması tablo oluştuktan sonra eklendiği için buraya kondu
ALTER TABLE products ADD CONSTRAINT fk_product_categories FOREIGN KEY (category_id) REFERENCES categories(category_id);

CREATE TABLE customer_contacts(
contact_id INT AUTO_INCREMENT PRIMARY KEY,
customer_id INT NOT NULL,
name VARCHAR(55) NOT NULL,
phone VARCHAR(15) NOT NULL, 
CONSTRAINT fk_customer_contact FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE invoices (
invoice_id INT AUTO_INCREMENT PRIMARY KEY, 
order_id INT NOT NULL,
invoice_no VARCHAR(50) NOT NULL,
total_amount DECIMAL(10,2) NOT NULL,
CONSTRAINT fk_invoice_order FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE payments(
payment_id INT AUTO_INCREMENT PRIMARY KEY,
invoice_id INT NOT NULL,
amount DECIMAL(10,2) NOT NULL,
payment_date DATETIME,
CONSTRAINT fk_payments_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id)
);

CREATE TABLE audit_log(
audit_id INT AUTO_INCREMENT PRIMARY KEY, 
table_name VARCHAR(74) NOT NULL,
record_id INT NOT NULL,
action VARCHAR(23) NOT NULL, 
changed_by INT, /*Değişikliği yapan kişiyi söyler fk sütunudur*/
changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP /*log tablosuna yeni bir veri eklendiğinde saat verisini otomatik tutar.Saat verisi girilmemiş olsa bile */
);