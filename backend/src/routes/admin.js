const express = require('express');
const db = require('../config/db');
const { verifyToken, authorizeRoles } = require('../middlewares/auth');
const router = express.Router();

// สรุปสถิติยอดขาย ออเดอร์ และสินค้าขายดี (staff, Admin, SuperAdmin)
router.get('/stats', verifyToken, authorizeRoles('SuperAdmin', 'Admin', 'staff'), async (req, res) => {
    try {
        // 1. ยอดขายรวม (นับเฉพาะออเดอร์ที่ชำระเงินแล้วขึ้นไป) & จำนวนออเดอร์ทั้งหมด
        const [salesRows] = await db.query(
            "SELECT COALESCE(SUM(CASE WHEN status IN ('paid','processing','shipped','delivered') THEN total_amount ELSE 0 END), 0) AS total_revenue, COUNT(*) AS total_orders, SUM(CASE WHEN status IN ('pending','paid') THEN 1 ELSE 0 END) AS pending_orders FROM orders"
        );

        // 2. จำนวนลูกค้าสมาชิก
        const [custRows] = await db.query("SELECT COUNT(*) AS total_customers FROM users WHERE role = 'customer'");

        // 3. สินค้าใกล้หมดสต็อก (< 10 ชิ้น)
        const [lowStockRows] = await db.query(
            "SELECT pv.id, p.name AS product_name, pv.option_name, pv.stock FROM product_variants pv JOIN products p ON pv.product_id = p.id WHERE p.is_active = TRUE AND pv.stock < 10 ORDER BY pv.stock ASC"
        );

        // 4. สินค้าขายดี 5 อันดับแรก
        const [topProducts] = await db.query(
            "SELECT p.id, p.name, p.image_url, COALESCE(SUM(oi.quantity), 0) AS total_sold, COALESCE(SUM(oi.quantity * oi.price_at_purchase), 0) AS revenue FROM order_items oi JOIN orders o ON oi.order_id = o.id JOIN product_variants pv ON oi.variant_id = pv.id JOIN products p ON pv.product_id = p.id WHERE o.status != 'cancelled' GROUP BY p.id, p.name, p.image_url ORDER BY total_sold DESC LIMIT 5"
        );

        // 5. สรุปจำนวนออเดอร์แยกตามสถานะ
        const [statusCounts] = await db.query(
            "SELECT status, COUNT(*) AS count FROM orders GROUP BY status"
        );

        res.json({
            summary: {
                total_revenue: Number(salesRows[0].total_revenue || 0),
                total_orders: Number(salesRows[0].total_orders || 0),
                pending_orders: Number(salesRows[0].pending_orders || 0),
                total_customers: Number(custRows[0].total_customers || 0),
                low_stock_count: lowStockRows.length
            },
            low_stock_items: lowStockRows,
            top_products: topProducts,
            status_counts: statusCounts
        });
    } catch (err) {
        res.status(500).json({ message: 'ไม่สามารถโหลดข้อมูลสถิติได้', error: err.message });
    }
});

// ดึงหมวดหมู่ทั้งหมด
router.get('/categories', verifyToken, authorizeRoles('SuperAdmin', 'Admin'), async (req, res) => {
    const [rows] = await db.query('SELECT * FROM categories');
    res.json(rows);
});

// เพิ่มสินค้าใหม่ + ตัวเลือกสินค้า
router.post('/products', verifyToken, authorizeRoles('SuperAdmin', 'Admin'), async (req, res) => {
    const conn = await db.getConnection();
    try {
        const { category_id, name, name_en, name_zh, brand, age_range, description, description_en, description_zh, base_price, image_url, variants } = req.body;
        await conn.beginTransaction();
        const [pRes] = await conn.query(
            'INSERT INTO products (category_id, name, name_en, name_zh, brand, age_range, description, description_en, description_zh, base_price, image_url) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
            [category_id, name, name_en || name, name_zh || name, brand || 'Mommy & Me', age_range || 'ทุกช่วงวัย', description || '', description_en || description || '', description_zh || description || '', base_price, image_url]
        );
        const productId = pRes.insertId;
        for (const v of variants) {
            await conn.query(
                'INSERT INTO product_variants (product_id, option_name, size_detail, price, stock, sku) VALUES (?, ?, ?, ?, ?, ?)',
                [productId, v.option_name, v.stock, v.sku || null]
            );
        }
        await conn.commit();
        res.status(201).json({ message: 'เพิ่มสินค้าสำเร็จ', productId });
    } catch (err) {
        await conn.rollback();
        res.status(400).json({ message: 'เพิ่มสินค้าไม่สำเร็จ', error: err.message });
    } finally {
        conn.release();
    }
});

// แก้ไขรูปภาพ ราคา หรือรายละเอียดสินค้า
router.put('/products/:id', verifyToken, authorizeRoles('SuperAdmin', 'Admin'), async (req, res) => {
    try {
        const { name, name_en, name_zh, base_price, age_range, description, description_en, description_zh, image_url } = req.body;
        await db.query(
            'UPDATE products SET name = ?, name_en = ?, name_zh = ?, base_price = ?, age_range = ?, description = ?, description_en = ?, description_zh = ?, image_url = ? WHERE id = ?',
            [name, name_en || name, name_zh || name, base_price, age_range, description, description_en || description, description_zh || description, image_url, req.params.id]
        );
        res.json({ message: 'อัปเดตข้อมูลสินค้าสำเร็จ' });
    } catch (err) {
        res.status(400).json({ message: 'อัปเดตไม่สำเร็จ', error: err.message });
    }
});

// อัปเดตสต็อกตัวเลือกสินค้า
router.patch('/variants/:id/stock', verifyToken, authorizeRoles('SuperAdmin', 'Admin'), async (req, res) => {
    try {
        await db.query('UPDATE product_variants SET stock = ? WHERE id = ?', [req.body.stock, req.params.id]);
        res.json({ message: 'อัปเดตสต็อกสำเร็จ' });
    } catch (err) {
        res.status(400).json({ message: 'อัปเดตสต็อกไม่สำเร็จ' });
    }
});

// ลบสินค้า (Soft Delete)
router.delete('/products/:id', verifyToken, authorizeRoles('SuperAdmin', 'Admin'), async (req, res) => {
    await db.query('UPDATE products SET is_active = FALSE WHERE id = ?', [req.params.id]);
    res.json({ message: 'ลบสินค้าสำเร็จ' });
});

// ดึงคำสั่งซื้อทั้งหมด
router.get('/orders', verifyToken, authorizeRoles('SuperAdmin', 'Admin', 'staff'), async (req, res) => {
    try {
        const [orders] = await db.query(
            'SELECT o.*, u.full_name, u.phone FROM orders o JOIN users u ON o.user_id = u.id ORDER BY o.created_at DESC'
        );
        for (const order of orders) {
            const [items] = await db.query(
                'SELECT oi.*, pv.option_name, p.name AS product_name FROM order_items oi JOIN product_variants pv ON oi.variant_id = pv.id JOIN products p ON pv.product_id = p.id WHERE oi.order_id = ?',
                [order.id]
            );
            order.items = items;
        }
        res.json(orders);
    } catch (err) {
        res.status(500).json({ message: 'โหลดออเดอร์ไม่สำเร็จ' });
    }
});

// เปลี่ยนสถานะคำสั่งซื้อ
router.patch('/orders/:id/status', verifyToken, authorizeRoles('SuperAdmin', 'Admin', 'staff'), async (req, res) => {
    await db.query('UPDATE orders SET status = ? WHERE id = ?', [req.body.status, req.params.id]);
    res.json({ message: 'อัปเดตสถานะออเดอร์สำเร็จ' });
});

// จัดการผู้ใช้งานทั้งหมด (เฉพาะ SuperAdmin)
router.get('/users', verifyToken, authorizeRoles('SuperAdmin'), async (req, res) => {
    const [users] = await db.query('SELECT id, username, email, full_name, phone, role, is_active, created_at FROM users ORDER BY id ASC');
    res.json(users);
});

router.patch('/users/:id/role', verifyToken, authorizeRoles('SuperAdmin'), async (req, res) => {
    await db.query('UPDATE users SET role = ?, is_active = ? WHERE id = ?', [req.body.role, req.body.is_active, req.params.id]);
    res.json({ message: 'อัปเดตสิทธิ์ผู้ใช้งานสำเร็จ' });
});

// เพิ่มตัวเลือก (ไซส์/ขนาด) ให้สินค้าที่มีอยู่แล้ว
router.post('/products/:id/variants', verifyToken, authorizeRoles('SuperAdmin', 'Admin'), async (req, res) => {
    try {
        const { option_name, size_detail, price, stock, sku } = req.body;
        const [result] = await db.query(
            'INSERT INTO product_variants (product_id, option_name, size_detail, price, stock, sku) VALUES (?, ?, ?, ?, ?, ?)',
            [req.params.id, option_name, size_detail || null, price || null, stock || 0, sku || null]
        );
        res.status(201).json({ id: result.insertId, product_id: Number(req.params.id), option_name, size_detail: size_detail || null, price: price || null, stock: stock || 0, sku });
    } catch (err) {
        res.status(400).json({ message: 'เพิ่มตัวเลือกไม่สำเร็จ', error: err.message });
    }
});

// แก้ไขชื่อตัวเลือก (ไซส์/ขนาด) และสต็อก
router.put('/variants/:id', verifyToken, authorizeRoles('SuperAdmin', 'Admin'), async (req, res) => {
    try {
        const { option_name, size_detail, price, stock, sku } = req.body;
        await db.query(
            'UPDATE product_variants SET option_name = ?, size_detail = ?, price = ?, stock = ?, sku = ? WHERE id = ?',
            [option_name, size_detail || null, price || null, stock, sku || null, req.params.id]
        );
        res.json({ message: 'อัปเดตตัวเลือกสำเร็จ' });
    } catch (err) {
        res.status(400).json({ message: 'อัปเดตตัวเลือกไม่สำเร็จ', error: err.message });
    }
});

// ลบตัวเลือกสินค้า (ไซส์/ขนาด)
router.delete('/variants/:id', verifyToken, authorizeRoles('SuperAdmin', 'Admin'), async (req, res) => {
    try {
        await db.query('DELETE FROM product_variants WHERE id = ?', [req.params.id]);
        res.json({ message: 'ลบตัวเลือกสำเร็จ' });
    } catch (err) {
        res.status(400).json({ message: 'ไม่สามารถลบตัวเลือกนี้ได้ (อาจมีประวัติอยู่ในคำสั่งซื้อ)' });
    }
});

module.exports = router;