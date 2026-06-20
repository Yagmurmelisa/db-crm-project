USE crm_project;

INSERT INTO customers (company_name, tax_no)
VALUES 
('Central Perk Coffee & Co' , '4444444444'),
('Tribbiani Sandwich Supply', '3333333333'),
('Green’s Yacht & Marine Trading Co', '8888888888'),
('Buffay Wellness & Therapy Center','5555555555'),
('Tribbiani Food Distribution Ltd', '6666666666');

INSERT INTO customer_addresses (customer_id,address_title,address_text,city)
VALUES ('1','Central Office','Karanfil Sokak No:10', 'Ankara');

INSERT INTO customer_contacts(customer_id, name, phone)
VALUES 
(1 , 'Gunther' , '555-333-222'),
(4 , 'Monica' , '111-777-999');