const express = require('express');
const db = require('../config/db');
const { verifyToken, authorizeRoles } = require('../middlewares/auth');
const router = express.Router();

// สร้างคำสั่งซื้อใหม่และตัดสต็อก
router.post('/', verifyToken, async (req, res) => {
    const conn = await db.getConnection();
    try {
        await conn.beginTransaction();
        const { shipping_address, phone, items, slip_image } = req.body;
        if (!items || items.length === 0) {
            return res.status(400).json({ message: 'ไม่มีสินค้าในตะกร้า' });
        }

        let totalAmount = 0;
        for (const item of items) {
            const [rows] = await conn.query('SELECT stock FROM product_variants WHERE id = ? FOR UPDATE', [item.variant_id]);
            if (rows.length === 0 || rows[0].stock < item.quantity) {
                throw new Error(`สินค้า "${item.name}" มีสต็อกไม่เพียงพอ`);
            }
            totalAmount += Number(item.price) * Number(item.quantity);
        }

        const initialStatus = slip_image ? 'รอตรวจสอบสลิป' : 'รอชำระเงิน';
        const [orderRes] = await conn.query(
            'INSERT INTO orders (user_id, total_amount, shipping_address, phone, status, slip_image) VALUES (?, ?, ?, ?, ?, ?)',
            [req.user.id, totalAmount, shipping_address, phone, initialStatus, slip_image || null]
        );
        const orderId = orderRes.insertId;

        for (const item of items) {
            await conn.query(
                'INSERT INTO order_items (order_id, product_id, variant_id, quantity, unit_price) VALUES (?, ?, ?, ?, ?)',
                [orderId, item.product_id, item.variant_id, item.quantity, item.price]
            );
            await conn.query(
                'UPDATE product_variants SET stock = stock - ? WHERE id = ?',
                [item.quantity, item.variant_id]
            );
        }

        await conn.commit();
        res.status(201).json({ message: 'สั่งซื้อสำเร็จ', orderId });
    } catch (err) {
        await conn.rollback();
        res.status(400).json({ message: err.message });
    } finally {
        conn.release();
    }
});

// ดึงประวัติคำสั่งซื้อของลูกค้า
router.get('/my-orders', verifyToken, async (req, res) => {
    try {
        const [orders] = await db.query(
            'SELECT * FROM orders WHERE user_id = ? ORDER BY created_at DESC',
            [req.user.id]
        );
        for (const o of orders) {
            const [items] = await db.query(
                `SELECT oi.*, p.name AS product_name, p.name_en, p.name_zh, p.image_url, pv.option_name
                 FROM order_items oi
                 LEFT JOIN products p ON oi.product_id = p.id
                 LEFT JOIN product_variants pv ON oi.variant_id = pv.id
                 WHERE oi.order_id = ?`,
                [o.id]
            );
            o.items = items;
        }
        res.json(orders);
    } catch (err) {
        res.status(500).json({ message: 'ไม่สามารถโหลดประวัติคำสั่งซื้อได้', error: err.message });
    }
});

// ลูกค้าอัปโหลดสลิปโอนเงิน
router.put('/:id/slip', verifyToken, async (req, res) => {
    try {
        const { slip_image } = req.body;
        if (!slip_image) return res.status(400).json({ message: 'กรุณาเลือกรูปสลิปโอนเงิน' });
        await db.query(
            'UPDATE orders SET slip_image = ?, status = ? WHERE id = ? AND user_id = ?',
            [slip_image, 'รอตรวจสอบสลิป', req.params.id, req.user.id]
        );
        res.json({ message: 'แนบสลิปโอนเงินเรียบร้อยแล้ว' });
    } catch (err) {
        res.status(500).json({ message: 'อัปโหลดสลิปไม่สำเร็จ', error: err.message });
    }
});

module.exports = router;