SET NAMES utf8mb4;
USE rproduct_db;

-- เพิ่มคอลัมน์รองรับภาษาอังกฤษและภาษาจีน (ถ้ายังไม่มี)
SET @dbname = 'rproduct_db';
SET @tablename = 'products';
SET @col1 = 'name_en';
SET @col2 = 'name_zh';
SET @col3 = 'description_en';
SET @col4 = 'description_zh';

ALTER TABLE products ADD COLUMN IF NOT EXISTS name_en VARCHAR(255) AFTER name;
ALTER TABLE products ADD COLUMN IF NOT EXISTS name_zh VARCHAR(255) AFTER name_en;
ALTER TABLE products ADD COLUMN IF NOT EXISTS description_en TEXT AFTER description;
ALTER TABLE products ADD COLUMN IF NOT EXISTS description_zh TEXT AFTER description_en;

-- อัปเดตคำแปลภาษาอังกฤษและภาษาจีนให้สินค้าทั้ง 16 รายการตามชื่อภาษาไทย
UPDATE products SET 
  name_en = 'Wide-Neck PPSU Anti-Colic Baby Bottle',
  name_zh = 'PPSU宽口径防胀气奶瓶',
  description_en = 'Made from high heat-resistant BPA-free PPSU material with soft breast-like silicone nipple.',
  description_zh = '采用耐高温不含双酚A的PPSU材质制成，搭配仿真母乳柔软硅胶奶嘴，有效防胀气。'
WHERE name LIKE '%ขวดนมคอกว้าง PPSU%';

UPDATE products SET 
  name_en = 'Organic Cotton Baby Bodysuit (Pack of 3)',
  name_zh = '纯棉有机婴儿连体衣（3件装）',
  description_en = '100% natural organic cotton, breathable and gentle on delicate newborn skin.',
  description_zh = '100%天然有机纯棉面料，透气排汗，温和呵护新生儿娇嫩肌肤。'
WHERE name LIKE '%ชุดบอดี้สูทผ้าฝ้ายออร์แกนิก%';

UPDATE products SET 
  name_en = 'Organic Tape Baby Diapers',
  name_zh = '有机粘贴型婴儿纸尿裤',
  description_en = 'Ultra-soft touch with up to 12 hours of dry absorption. Dermatologically tested.',
  description_zh = '超柔亲肤表层，长达12小时干爽吸收不闷热，通过低敏测试。'
WHERE name LIKE '%ผ้าอ้อมเด็กแบบเทป%';

UPDATE products SET 
  name_en = 'Wireless Dual Electric Breast Pump',
  name_zh = '无线双边电动吸奶器',
  description_en = 'Ultra-quiet motor with 9 adjustable suction levels and soft ergonomic silicone shields.',
  description_zh = '静音马达设计，9档吸力调节，柔软贴合硅胶护罩，轻巧便携。'
WHERE name LIKE '%เครื่องปั๊มนมไฟฟ้าคู่%';

UPDATE products SET 
  name_en = 'UV & Steam Bottle Sterilizer and Dryer',
  name_zh = '紫外线及蒸汽奶瓶消毒烘干一体机',
  description_en = 'Eliminates 99.9% of germs with complete hot-air drying. One-touch easy operation.',
  description_zh = '99.9%高效杀菌并配备全自动热风烘干功能，一键操作简单省心。'
WHERE name LIKE '%เครื่องนึ่งขวดนมพร้อมอบแห้ง%';

UPDATE products SET 
  name_en = 'Suction Silicone Baby Bowl & Spoon Set',
  name_zh = '硅胶吸盘碗与辅食训练勺套装',
  description_en = '100% food-grade silicone with strong suction base to prevent spills. Microwave safe.',
  description_zh = '100%食品级硅胶材质，强力吸盘底座防打翻，可放进微波炉加热。'
WHERE name LIKE '%ชุดชามซิลิโคนดูดโต๊ะ%';

UPDATE products SET 
  name_en = 'Opaque Breastmilk Storage Bags (30 Bags/Pack)',
  name_zh = '避光母乳保鲜储奶袋（30片装）',
  description_en = 'Double-zipper leak-proof seal, pre-sterilized and ready to use to preserve nutrients.',
  description_zh = '双层密封拉链防漏设计，预先无菌消毒即开即用，锁住母乳营养。'
WHERE name LIKE '%ถุงเก็บน้ำนมแม่%';

UPDATE products SET 
  name_en = '99.9% Pure Water Baby Wipes (Carton of 12 Packs)',
  name_zh = '99.9%纯水婴儿湿巾（整箱12包）',
  description_en = 'Extra-thick soft fabric, free from alcohol, parabens, and fragrance for gentle cleansing.',
  description_zh = '加厚柔软无纺布，不含酒精、防腐剂及香精，温和清洁宝宝肌肤。'
WHERE name LIKE '%ทิชชู่เปียกสูตรน้ำบริสุทธิ์%';

UPDATE products SET 
  name_en = 'Organic Head-to-Toe Baby Wash & Shampoo',
  name_zh = '有机婴儿洗发沐浴二合一',
  description_en = 'Tear-free gentle formula enriched with chamomile and aloe vera to keep baby skin hydrated.',
  description_zh = '无泪温和配方，富含洋甘菊与芦荟精华，滋润保湿宝宝娇嫩肌肤。'
WHERE name LIKE '%ครีมอาบน้ำและแชมพูเด็ก%';

UPDATE products SET 
  name_en = 'Portable Waterproof Diaper Changing Mat',
  name_zh = '便携式防水婴儿隔尿垫',
  description_en = 'Soft, 100% waterproof, easy to wipe clean, and foldable into any diaper bag.',
  description_zh = '柔软亲肤100%防水，一擦即净，可轻松折叠放入妈咪包随身携带。'
WHERE name LIKE '%เบาะรองเปลี่ยนผ้าอ้อม%';

UPDATE products SET 
  name_en = 'Bamboo Muslin Baby Swaddle Blankets (Pack of 2)',
  name_zh = '竹纤维纱布婴儿包巾（2条装）',
  description_en = '100% natural bamboo fiber, silky soft and breathable. Great for swaddling or nursing cover.',
  description_zh = '100%天然竹纤维织造，丝滑透气，可用作包巾、盖毯或哺乳巾。'
WHERE name LIKE '%ผ้าห่อตัวเด็กอ่อนผ้ามัสลิน%';

UPDATE products SET 
  name_en = 'Newborn Cotton Mittens, Socks & Hat Gift Set',
  name_zh = '新生儿纯棉护手套脚套帽子礼盒装',
  description_en = 'Seamless outer stitching to protect delicate skin with gentle elastic cuffs.',
  description_zh = '外缝骨工艺不磨宝宝皮肤，松紧适中不勒脚踝，新生儿探访送礼佳品。'
WHERE name LIKE '%เซ็ตถุงมือ ถุงเท้า และหมวก%';

UPDATE products SET 
  name_en = 'Bamboo Fiber Long-Sleeve Baby Pajama Set',
  name_zh = '竹纤维长袖长裤婴儿家居睡衣套装',
  description_en = 'Cool, stretchy, and ultra-comfortable fabric for restful sleep all night long.',
  description_zh = '凉爽透气高弹力面料，整夜舒适安睡，不刺激敏感肌肤。'
WHERE name LIKE '%ชุดนอนเด็กผ้าเยื่อไผ่%';

UPDATE products SET 
  name_en = 'U-Shape Nursing Pillow (Removable Cover)',
  name_zh = 'U型哺乳枕（可拆洗纯棉枕套）',
  description_en = 'Ergonomic support to lift baby to the ideal nursing height and relieve back strain.',
  description_zh = '符合人体工学支撑设计，减轻妈妈腰背与手臂负担，纯棉枕套可拆洗。'
WHERE name LIKE '%หมอนรองให้นมบุตร%';

UPDATE products SET 
  name_en = 'Organic Maternity Stretch Mark Cream',
  name_zh = '有机孕妇防妊娠纹修护霜',
  description_en = 'Enriched with shea butter and vitamin E to boost skin elasticity safely during pregnancy.',
  description_zh = '蕴含乳木果油与维生素E精华，提升孕期及产后肌肤弹性，母婴安全。'
WHERE name LIKE '%ครีมทาบำรุงป้องกันหน้าท้องแตกลาย%';

UPDATE products SET 
  name_en = 'Ergonomic Baby Hip Seat Carrier',
  name_zh = '人体工学婴儿腰凳背带',
  description_en = 'Evenly distributes baby weight to reduce waist strain with breathable mesh fabric.',
  description_zh = '科学分散宝宝重量减轻妈妈腰部压力，透气网眼面料清爽不闷热。'
WHERE name LIKE '%เป้อุ้มเด็กแบบมีฐานรองนั่ง%';