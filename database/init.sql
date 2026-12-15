SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS rproduct_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE rproduct_db;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS order_items, orders, product_variants, products, categories, users;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    role ENUM('SuperAdmin', 'Admin', 'staff', 'customer') DEFAULT 'customer',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT,
    name VARCHAR(150) NOT NULL,
    brand VARCHAR(100),
    age_range VARCHAR(50),
    description TEXT,
    base_price DECIMAL(10, 2) NOT NULL,
    image_url VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE product_variants (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    option_name VARCHAR(50) NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    sku VARCHAR(50) UNIQUE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    status ENUM('pending', 'paid', 'processing', 'shipped', 'delivered', 'cancelled') DEFAULT 'pending',
    shipping_address TEXT NOT NULL,
    slip_image LONGTEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    variant_id INT NOT NULL,
    quantity INT NOT NULL,
    price_at_purchase DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (variant_id) REFERENCES product_variants(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO categories (name, description) VALUES 
('ขวดนมและอุปกรณ์ทานอาหาร', 'ขวดนม BPA-Free จุกนม เครื่องนึ่งขวดนม'),
('ผ้าอ้อมและสุขอนามัย', 'ผ้าอ้อมสำเร็จรูป ทิชชู่เปียกสูตรอ่อนโยน'),
('เสื้อผ้าเด็กอ่อน', 'ชุดบอดี้สูท ผ้าห่อตัว ผ้าฝ้ายออร์แกนิก 100%'),
('ผลิตภัณฑ์สำหรับคุณแม่', 'เครื่องปั๊มนม ถุงเก็บน้ำนม ครีมบำรุงผิวคุณแม่');

INSERT INTO products (category_id, name, brand, age_range, description, base_price, image_url) VALUES
(1, 'ขวดนมคอกว้าง PPSU ป้องกันโคลิค', 'ร้านแม่และเด็ก', '0-12 เดือน', 'ผลิตจากวัสดุ PPSU ทนความร้อนสูง ปลอดสาร BPA จุกนมเสมือนเต้านมแม่', 390.00, 'https://images.unsplash.com/photo-1616401784845-180882ba9ba8?auto=format&fit=crop&w=800&q=80'),
(2, 'ผ้าอ้อมเด็กแบบเทป ออร์แกนิก', 'SoftBaby', 'แรกเกิด - 6 เดือน', 'สัมผัสนุ่มพิเศษ ซึมซับยาวนาน 12 ชั่วโมง ไม่อับชื้น ผ่านการทดสอบการแพ้', 540.00, 'https://images.unsplash.com/photo-1584839404042-8bc21d240e91?auto=format&fit=crop&w=800&q=80'),
(3, 'ชุดบอดี้สูทผ้าฝ้ายออร์แกนิก (แพ็ค 3 ตัว)', 'PureCotton', '0-9 เดือน', 'ผ้าฝ้ายธรรมชาติ 100% ระบายอากาศดี ไม่ระคายเคืองผิวบอบบาง', 690.00, 'https://images.unsplash.com/photo-1522771930-78848d9293e8?auto=format&fit=crop&w=800&q=80'),
(4, 'เครื่องปั๊มนมไฟฟ้าคู่ ไร้สาย', 'MomEase', 'คุณแม่ให้นมบุตร', 'เสียงเงียบ ปรับได้ 9 ระดับ กรวยซิลิโคนนุ่มกระชับ พกพาสะดวก', 2890.00, 'https://images.unsplash.com/photo-1594824476967-48c8b964273f?auto=format&fit=crop&w=800&q=80');

INSERT INTO product_variants (product_id, option_name, stock, sku) VALUES
(1, 'ขนาด 5 ออนซ์', 25, 'BTL-5OZ'),
(1, 'ขนาด 8 ออนซ์', 30, 'BTL-8OZ'),
(2, 'ไซส์ NB (60 ชิ้น)', 15, 'DPR-NB-60'),
(2, 'ไซส์ S (56 ชิ้น)', 20, 'DPR-S-56'),
(3, '0-3 เดือน (โทนพาสเทล)', 12, 'BDS-03M'),
(3, '3-6 เดือน (โทนพาสเทล)', 10, 'BDS-36M'),
(4, 'กรวย 24 มม.', 8, 'PMP-24MM'),
(4, 'กรวย 27 มม.', 5, 'PMP-27MM');