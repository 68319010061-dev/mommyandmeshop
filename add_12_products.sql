SET NAMES utf8mb4;
USE rproduct_db;

-- ลบสินค้าที่มีปัญหาภาษาไทย (id > 4) ออกก่อน
DELETE FROM product_variants WHERE product_id > 4;
DELETE FROM products WHERE id > 4;

-- หมวด 1: ขวดนมและอุปกรณ์ทานอาหาร (category_id = 1)
INSERT INTO products (category_id, name, brand, age_range, description, base_price, image_url, is_active) VALUES
(1, 'เครื่องนึ่งขวดนมพร้อมอบแห้ง UV และไอน้ำ', 'Mommy & Me', '0-12 เดือน', 'ฆ่าเชื้อโรคได้ 99.9% พร้อมระบบอบแห้งสนิทไร้ความชื้น ใช้งานง่ายเพียงปุ่มเดียว', 2490, 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 400"><rect width="600" height="400" fill="%23fff0f5"/><rect x="210" y="70" width="180" height="250" rx="28" fill="%23ffffff" stroke="%23e83e8c" stroke-width="4"/><rect x="235" y="100" width="130" height="120" rx="14" fill="%23fce4ec"/><rect x="255" y="130" width="35" height="75" rx="8" fill="%23ffffff" stroke="%23e83e8c" stroke-width="2"/><rect x="310" y="130" width="35" height="75" rx="8" fill="%23ffffff" stroke="%23e83e8c" stroke-width="2"/><circle cx="300" cy="265" r="22" fill="%23e83e8c"/><text x="300" y="270" text-anchor="middle" font-family="sans-serif" font-size="11" font-weight="bold" fill="%23ffffff">UV DRY</text><rect x="190" y="345" width="220" height="26" rx="13" fill="%23e83e8c"/><text x="300" y="362" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23ffffff">UV STERILIZER DRYER</text></svg>', TRUE);
SET @p1 = LAST_INSERT_ID();
INSERT INTO product_variants (product_id, option_name, stock, sku) VALUES
(@p1, 'สีขาวมินิมอล', 10, 'UV-WHT-01'),
(@p1, 'สีชมพูพาสเทล', 12, 'UV-PNK-02');

INSERT INTO products (category_id, name, brand, age_range, description, base_price, image_url, is_active) VALUES
(1, 'ชุดชามซิลิโคนดูดโต๊ะ + ช้อนฝึกทานอาหาร', 'Mommy & Me', '6-12 เดือน', 'ซิลิโคน Food Grade 100% ฐานดูดโต๊ะแน่นไม่หกเลอะเทอะ ทนความร้อนเข้าไมโครเวฟได้', 350, 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 400"><rect width="600" height="400" fill="%23fce4ec"/><ellipse cx="300" cy="255" rx="120" ry="22" fill="%23e83e8c" opacity="0.2"/><path d="M190 190 Q190 255 300 255 Q410 255 410 190 Z" fill="%23f48fb1" stroke="%23e83e8c" stroke-width="3"/><ellipse cx="300" cy="190" rx="110" ry="24" fill="%23ffffff" stroke="%23e83e8c" stroke-width="3"/><rect x="220" y="135" width="160" height="14" rx="7" fill="%23e83e8c"/><ellipse cx="385" cy="142" rx="26" ry="14" fill="%23e83e8c"/><rect x="195" y="345" width="210" height="26" rx="13" fill="%23e83e8c"/><text x="300" y="362" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23ffffff">SILICONE BOWL SET</text></svg>', TRUE);
SET @p2 = LAST_INSERT_ID();
INSERT INTO product_variants (product_id, option_name, stock, sku) VALUES
(@p2, 'ชุดสีชมพูพีช', 20, 'BWL-PNK-01'),
(@p2, 'ชุดสีครีมลาเต้', 18, 'BWL-CRM-02');

INSERT INTO products (category_id, name, brand, age_range, description, base_price, image_url, is_active) VALUES
(1, 'ถุงเก็บน้ำนมแม่แบบทึบแสง (แพ็ค 30 ถุง)', 'Mommy & Me', 'คุณแม่ให้นมบุตร', 'ซิปล็อก 2 ชั้นป้องกันการรั่วซึม ผ่านการฆ่าเชื้อพร้อมใช้ รักษาคุณค่าสารอาหารในน้ำนม', 150, 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 400"><rect width="600" height="400" fill="%23fff0f5"/><rect x="225" y="85" width="150" height="235" rx="18" fill="%23ffffff" stroke="%23e83e8c" stroke-width="3.5"/><line x1="225" y1="120" x2="375" y2="120" stroke="%23e83e8c" stroke-width="3"/><line x1="225" y1="130" x2="375" y2="130" stroke="%23f48fb1" stroke-width="2"/><path d="M230 210 Q300 220 370 210 L370 302 Q370 316 355 316 L245 316 Q230 316 230 302 Z" fill="%23fff8e7"/><text x="300" y="175" text-anchor="middle" font-family="sans-serif" font-size="16" font-weight="bold" fill="%23e83e8c">BREASTMILK</text><text x="300" y="195" text-anchor="middle" font-family="sans-serif" font-size="12" fill="%23880e4f">30 BAGS / PACK</text><rect x="200" y="345" width="200" height="26" rx="13" fill="%23e83e8c"/><text x="300" y="362" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23ffffff">MILK STORAGE BAGS</text></svg>', TRUE);
SET @p3 = LAST_INSERT_ID();
INSERT INTO product_variants (product_id, option_name, stock, sku) VALUES
(@p3, 'ขนาด 5 ออนซ์ (30 ถุง)', 35, 'BAG-5OZ-01'),
(@p3, 'ขนาด 8 ออนซ์ (30 ถุง)', 30, 'BAG-8OZ-02');

-- หมวด 2: ผ้าอ้อมและสุขอนามัย (category_id = 2)
INSERT INTO products (category_id, name, brand, age_range, description, base_price, image_url, is_active) VALUES
(2, 'ทิชชู่เปียกสูตรน้ำบริสุทธิ์ 99.9% (ยกลัง 12 ห่อ)', 'Mommy & Me', 'แรกเกิด - 6 เดือน', 'ผ้านุ่มหนาพิเศษ ปราศจากแอลกอฮอล์ พาราเบน และน้ำหอม เช็ดทำความสะอาดผิวลูกน้อยได้อย่างอ่อนโยน', 420, 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 400"><rect width="600" height="400" fill="%23fce4ec"/><rect x="180" y="120" width="240" height="170" rx="24" fill="%23ffffff" stroke="%23e83e8c" stroke-width="4"/><rect x="245" y="145" width="110" height="45" rx="16" fill="%23f8bbd0" stroke="%23e83e8c" stroke-width="2.5"/><text x="300" y="235" text-anchor="middle" font-family="sans-serif" font-size="18" font-weight="bold" fill="%23e83e8c">99.9% PURE WATER</text><text x="300" y="260" text-anchor="middle" font-family="sans-serif" font-size="13" fill="%23ad1457">BABY WIPES (12 PACKS)</text><rect x="200" y="345" width="200" height="26" rx="13" fill="%23e83e8c"/><text x="300" y="362" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23ffffff">ORGANIC BABY WIPES</text></svg>', TRUE);
SET @p4 = LAST_INSERT_ID();
INSERT INTO product_variants (product_id, option_name, stock, sku) VALUES
(@p4, 'สูตรไม่มีน้ำหอม (12 ห่อ)', 25, 'WIP-PUR-01'),
(@p4, 'สูตรออร์แกนิกคาโมมายล์ (12 ห่อ)', 22, 'WIP-CAM-02');

INSERT INTO products (category_id, name, brand, age_range, description, base_price, image_url, is_active) VALUES
(2, 'ครีมอาบน้ำและแชมพูเด็กสูตรออร์แกนิก (Head to Toe)', 'Mommy & Me', 'แรกเกิด - 6 เดือน', 'สูตรอ่อนโยนไม่ระคายเคืองตา ผสานสารสกัดดอกคาโมมายล์และอโลเวร่า คงความชุ่มชื้นให้ผิวลูก', 290, 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 400"><rect width="600" height="400" fill="%23fff0f5"/><rect x="288" y="75" width="24" height="35" fill="%23e83e8c"/><path d="M275 75 L335 75 L335 88 L275 88 Z" fill="%23c2185b"/><rect x="240" y="110" width="120" height="210" rx="28" fill="%23ffffff" stroke="%23e83e8c" stroke-width="3.5"/><circle cx="300" cy="200" r="36" fill="%23fce4ec"/><text x="300" y="205" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23e83e8c">ORGANIC</text><text x="300" y="265" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23880e4f">HEAD TO TOE WASH</text><rect x="200" y="345" width="200" height="26" rx="13" fill="%23e83e8c"/><text x="300" y="362" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23ffffff">BABY BATH SHAMPOO</text></svg>', TRUE);
SET @p5 = LAST_INSERT_ID();
INSERT INTO product_variants (product_id, option_name, stock, sku) VALUES
(@p5, 'ขวดปั๊ม 400 มล.', 28, 'BTH-400-01'),
(@p5, 'ถุงเติม 350 มล.', 30, 'BTH-350-02');

INSERT INTO products (category_id, name, brand, age_range, description, base_price, image_url, is_active) VALUES
(2, 'เบาะรองเปลี่ยนผ้าอ้อมกันน้ำพกพา', 'Mommy & Me', '0-12 เดือน', 'สัมผัสนุ่มสบาย กันน้ำ 100% เช็ดทำความสะอาดง่าย พับเก็บใส่กระเป๋าคุณแม่ได้สะดวก', 260, 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 400"><rect width="600" height="400" fill="%23fce4ec"/><rect x="175" y="95" width="250" height="220" rx="30" fill="%23ffffff" stroke="%23e83e8c" stroke-width="4"/><rect x="195" y="115" width="210" height="180" rx="20" fill="%23fff0f5" stroke="%23f48fb1" stroke-width="2" stroke-dasharray="8,6"/><circle cx="300" cy="205" r="42" fill="%23f8bbd0"/><text x="300" y="210" text-anchor="middle" font-family="sans-serif" font-size="13" font-weight="bold" fill="%23c2185b">WATERPROOF</text><rect x="195" y="345" width="210" height="26" rx="13" fill="%23e83e8c"/><text x="300" y="362" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23ffffff">CHANGING MAT PAD</text></svg>', TRUE);
SET @p6 = LAST_INSERT_ID();
INSERT INTO product_variants (product_id, option_name, stock, sku) VALUES
(@p6, 'ลายหมีน้อยพาสเทล', 16, 'MAT-BER-01'),
(@p6, 'ลายกระต่ายชมพู', 19, 'MAT-RBT-02');

-- หมวด 3: เสื้อผ้าเด็กอ่อน (category_id = 3)
INSERT INTO products (category_id, name, brand, age_range, description, base_price, image_url, is_active) VALUES
(3, 'ผ้าห่อตัวเด็กอ่อนผ้ามัสลินใยไผ่ (แพ็ค 2 ผืน)', 'Mommy & Me', 'แรกเกิด - 6 เดือน', 'ทอจากใยไผ่ธรรมชาติ 100% นุ่มลื่น ระบายอากาศยอดเยี่ยม ใช้ห่อตัวหรือคลุมให้นมได้', 490, 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 400"><rect width="600" height="400" fill="%23fff0f5"/><rect x="185" y="105" width="170" height="195" rx="20" fill="%23f8bbd0" stroke="%23e83e8c" stroke-width="3"/><rect x="245" y="125" width="170" height="195" rx="20" fill="%23ffffff" stroke="%23e83e8c" stroke-width="3"/><text x="330" y="215" text-anchor="middle" font-family="sans-serif" font-size="15" font-weight="bold" fill="%23e83e8c">BAMBOO</text><text x="330" y="238" text-anchor="middle" font-family="sans-serif" font-size="13" fill="%23ad1457">MUSLIN SWADDLE</text><rect x="195" y="345" width="210" height="26" rx="13" fill="%23e83e8c"/><text x="300" y="362" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23ffffff">BAMBOO SWADDLE (2 PCS)</text></svg>', TRUE);
SET @p7 = LAST_INSERT_ID();
INSERT INTO product_variants (product_id, option_name, stock, sku) VALUES
(@p7, 'ลายดอกไม้ชมพู (2 ผืน)', 15, 'SWD-FLW-01'),
(@p7, 'ลายดาวพาสเทล (2 ผืน)', 14, 'SWD-STR-02');

INSERT INTO products (category_id, name, brand, age_range, description, base_price, image_url, is_active) VALUES
(3, 'เซ็ตถุงมือ ถุงเท้า และหมวกเด็กแรกเกิด (ผ้าฝ้าย 100%)', 'Mommy & Me', 'แรกเกิด - 6 เดือน', 'ตัดเย็บตะเข็บด้านนอกไม่บาดผิวลูกน้อย ยางยืดนุ่มกระชับไม่รัดข้อเท้า เหมาะเป็นของขวัญเยี่ยมคลอด', 240, 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 400"><rect width="600" height="400" fill="%23fce4ec"/><path d="M220 175 C220 110, 380 110, 380 175 Z" fill="%23ffffff" stroke="%23e83e8c" stroke-width="3.5"/><circle cx="300" cy="112" r="14" fill="%23f48fb1"/><rect x="215" y="170" width="170" height="22" rx="10" fill="%23f8bbd0" stroke="%23e83e8c" stroke-width="2"/><rect x="220" y="225" width="65" height="75" rx="28" fill="%23ffffff" stroke="%23e83e8c" stroke-width="3"/><rect x="315" y="225" width="65" height="75" rx="28" fill="%23ffffff" stroke="%23e83e8c" stroke-width="3"/><rect x="195" y="345" width="210" height="26" rx="13" fill="%23e83e8c"/><text x="300" y="362" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23ffffff">NEWBORN GIFT SET</text></svg>', TRUE);
SET @p8 = LAST_INSERT_ID();
INSERT INTO product_variants (product_id, option_name, stock, sku) VALUES
(@p8, 'เซ็ต 3 ชิ้น สีชมพูอ่อน', 24, 'GFT-PNK-01'),
(@p8, 'เซ็ต 3 ชิ้น สีขาวครีม', 26, 'GFT-WHT-02');

INSERT INTO products (category_id, name, brand, age_range, description, base_price, image_url, is_active) VALUES
(3, 'ชุดนอนเด็กผ้าเยื่อไผ่ (แขนยาว-ขายาว)', 'Mommy & Me', '0-12 เดือน', 'เนื้อผ้าเย็นสบาย ยืดหยุ่นสูง ใส่สบายตลอดคืน ไม่ระคายเคืองผิวบอบบาง', 390, 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 400"><rect width="600" height="400" fill="%23fff0f5"/><path d="M240 100 L360 100 L405 155 L375 180 L350 150 L350 230 L250 230 L250 150 L225 180 L195 155 Z" fill="%23ffffff" stroke="%23e83e8c" stroke-width="3.5"/><path d="M255 240 L345 240 L355 325 L312 325 L300 275 L288 325 L245 325 Z" fill="%23f8bbd0" stroke="%23e83e8c" stroke-width="3.5"/><rect x="195" y="345" width="210" height="26" rx="13" fill="%23e83e8c"/><text x="300" y="362" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23ffffff">BAMBOO PAJAMA SET</text></svg>', TRUE);
SET @p9 = LAST_INSERT_ID();
INSERT INTO product_variants (product_id, option_name, stock, sku) VALUES
(@p9, 'ไซส์ 6-12 เดือน', 18, 'PAJ-612-01'),
(@p9, 'ไซส์ 1-2 ปี', 15, 'PAJ-12Y-02');

-- หมวด 4: ผลิตภัณฑ์สำหรับคุณแม่ (category_id = 4)
INSERT INTO products (category_id, name, brand, age_range, description, base_price, image_url, is_active) VALUES
(4, 'หมอนรองให้นมบุตรทรงตัว U (ปลอกถอดซักได้)', 'Mommy & Me', 'คุณแม่ให้นมบุตร', 'ช่วยรองรับสรีระลูกน้อยให้อยู่ในระดับพอดี ลดอาการปวดหลังและไหล่ของคุณแม่ ปลอกผ้าฝ้ายถอดซักได้', 650, 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 400"><rect width="600" height="400" fill="%23fce4ec"/><path d="M200 130 C165 130, 165 300, 300 300 C435 300, 435 130, 400 130 C375 130, 375 235, 300 235 C225 235, 225 130, 200 130 Z" fill="%23ffffff" stroke="%23e83e8c" stroke-width="4"/><text x="300" y="275" text-anchor="middle" font-family="sans-serif" font-size="13" font-weight="bold" fill="%23e83e8c">U-SHAPE PILLOW</text><rect x="195" y="345" width="210" height="26" rx="13" fill="%23e83e8c"/><text x="300" y="362" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23ffffff">NURSING PILLOW</text></svg>', TRUE);
SET @p10 = LAST_INSERT_ID();
INSERT INTO product_variants (product_id, option_name, stock, sku) VALUES
(@p10, 'สีชมพูอ่อนพาสเทล', 14, 'PLW-PNK-01'),
(@p10, 'สีเทาอ่อนมินิมอล', 12, 'PLW-GRY-02');

INSERT INTO products (category_id, name, brand, age_range, description, base_price, image_url, is_active) VALUES
(4, 'ครีมทาบำรุงป้องกันหน้าท้องแตกลาย (Organic Stretch Mark Cream)', 'Mommy & Me', 'คุณแม่ให้นมบุตร', 'ผสานเชียบัตเตอร์และวิตามินอีเข้มข้น เพิ่มความยืดหยุ่นให้ผิวคุณแม่ตั้งครรภ์และหลังคลอด ปลอดภัยต่อลูกน้อย', 550, 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 400"><rect width="600" height="400" fill="%23fff0f5"/><polygon points="245,95 355,95 340,275 260,275" fill="%23ffffff" stroke="%23e83e8c" stroke-width="3.5"/><rect x="268" y="275" width="64" height="36" rx="6" fill="%23e83e8c"/><text x="300" y="175" text-anchor="middle" font-family="sans-serif" font-size="13" font-weight="bold" fill="%23e83e8c">MOMMY</text><text x="300" y="195" text-anchor="middle" font-family="sans-serif" font-size="12" fill="%23ad1457">STRETCH MARK</text><rect x="190" y="345" width="220" height="26" rx="13" fill="%23e83e8c"/><text x="300" y="362" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23ffffff">ORGANIC MATERNITY CREAM</text></svg>', TRUE);
SET @p11 = LAST_INSERT_ID();
INSERT INTO product_variants (product_id, option_name, stock, sku) VALUES
(@p11, 'หลอดขนาด 100 กรัม', 20, 'CRM-100-01'),
(@p11, 'กระปุกขนาด 200 กรัม', 16, 'CRM-200-02');

INSERT INTO products (category_id, name, brand, age_range, description, base_price, image_url, is_active) VALUES
(4, 'เป้อุ้มเด็กแบบมีฐานรองนั่ง (Ergonomic Hip Seat)', 'Mommy & Me', '0-12 เดือน', 'กระจายน้ำหนักได้ดีเยี่ยม ลดอาการปวดเอวคุณแม่ ผ้าตาข่ายระบายอากาศไม่ร้อนอับชื้น', 990, 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 400"><rect width="600" height="400" fill="%23fce4ec"/><path d="M235 110 L265 110 L275 180 L325 180 L335 110 L365 110 L365 245 L235 245 Z" fill="%23ffffff" stroke="%23e83e8c" stroke-width="3.5"/><rect x="215" y="235" width="170" height="65" rx="22" fill="%23f48fb1" stroke="%23e83e8c" stroke-width="3.5"/><text x="300" y="272" text-anchor="middle" font-family="sans-serif" font-size="14" font-weight="bold" fill="%23ffffff">HIP SEAT CARRIER</text><rect x="195" y="345" width="210" height="26" rx="13" fill="%23e83e8c"/><text x="300" y="362" text-anchor="middle" font-family="sans-serif" font-size="12" font-weight="bold" fill="%23ffffff">BABY HIP SEAT CARRIER</text></svg>', TRUE);
SET @p12 = LAST_INSERT_ID();
INSERT INTO product_variants (product_id, option_name, stock, sku) VALUES
(@p12, 'สีชมพูพาสเทล', 11, 'HIP-PNK-01'),
(@p12, 'สีเบจครีม', 13, 'HIP-BEG-02');