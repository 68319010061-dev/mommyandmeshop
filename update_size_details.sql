SET NAMES utf8mb4;
USE rproduct_db;

UPDATE product_variants SET size_detail = 'รอบอก: 42 ซม. (16.5 นิ้ว) | ความยาวชุด: 36 ซม. (14.2 นิ้ว) | น้ำหนักแนะนำ: 3-5 กก.' WHERE option_name LIKE '%0-3 เดือน%';
UPDATE product_variants SET size_detail = 'รอบอก: 46 ซม. (18.1 นิ้ว) | ความยาวชุด: 40 ซม. (15.7 นิ้ว) | น้ำหนักแนะนำ: 5-7 กก.' WHERE option_name LIKE '%3-6 เดือน%';
UPDATE product_variants SET size_detail = 'รอบเอว: 38-44 ซม. (15.0-17.3 นิ้ว) | ความยาวกางเกง: 42 ซม. (16.5 นิ้ว) | รอบอก: 50 ซม. (19.7 นิ้ว)' WHERE option_name LIKE '%6-12 เดือน%';
UPDATE product_variants SET size_detail = 'รอบเอว: 42-48 ซม. (16.5-18.9 นิ้ว) | ความยาวกางเกง: 48 ซม. (18.9 นิ้ว) | รอบอก: 54 ซม. (21.3 นิ้ว)' WHERE option_name LIKE '%1-2 ปี%';
UPDATE product_variants SET size_detail = 'รอบเอว: 32-38 ซม. (12.6-15.0 นิ้ว) | ความยาวแผ่น: 35 ซม. (13.8 นิ้ว) | น้ำหนักแรกเกิด - 5 กก.' WHERE option_name LIKE '%ไซส์ NB%';
UPDATE product_variants SET size_detail = 'รอบเอว: 36-42 ซม. (14.2-16.5 นิ้ว) | ความยาวแผ่น: 39 ซม. (15.4 นิ้ว) | น้ำหนัก 4 - 8 กก.' WHERE option_name LIKE '%ไซส์ S%';
UPDATE product_variants SET size_detail = 'ขนาดผืนผ้า: 120 x 120 ซม. (47.2 x 47.2 นิ้ว)' WHERE option_name LIKE '%2 ผืน%';
UPDATE product_variants SET size_detail = 'ขนาดเบาะกางออก: 50 x 70 ซม. (19.7 x 27.5 นิ้ว) | พับเก็บ: 18 x 25 ซม. (7.1 x 9.8 นิ้ว)' WHERE option_name LIKE '%ลายหมีน้อย%' OR option_name LIKE '%ลายกระต่าย%';
UPDATE product_variants SET size_detail = 'รอบเอวคุณแม่: 65-115 ซม. (25.6-45.3 นิ้ว) | ความกว้างฐานนั่ง: 22 ซม. (8.7 นิ้ว)' WHERE sku LIKE 'HIP-%';