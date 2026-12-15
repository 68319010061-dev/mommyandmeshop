SET NAMES utf8mb4;
USE rproduct_db;

-- ตั้งค่าเริ่มต้นให้ทุกตัวเลือกดึงราคาจาก base_price ของสินค้าแม่ก่อน
UPDATE product_variants pv
JOIN products p ON pv.product_id = p.id
SET pv.price = p.base_price
WHERE pv.price IS NULL;

-- ปรับราคาตามขนาด/ปริมาณ (กรัม / ออนซ์ / มล. / ไซส์) ที่ใหญ่ขึ้น
UPDATE product_variants pv
JOIN products p ON pv.product_id = p.id
SET pv.price = 299
WHERE pv.option_name LIKE '%200 กรัม%' AND p.name LIKE '%ครีมป้องกันท้องลาย%';

UPDATE product_variants SET price = 320 WHERE option_name LIKE '%ขนาด 8 ออนซ์%' AND sku NOT LIKE 'BAG-%';
UPDATE product_variants SET price = 180 WHERE option_name LIKE '%ขนาด 8 ออนซ์ (30 ถุง)%';
UPDATE product_variants SET price = 250 WHERE option_name LIKE '%ถุงเติม 350 มล.%';
UPDATE product_variants SET price = 420 WHERE option_name LIKE '%ไซส์ 1-2 ปี%';
UPDATE product_variants SET price = 520 WHERE option_name LIKE '%ไซส์ S (56 ชิ้น)%';