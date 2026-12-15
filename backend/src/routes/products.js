const express = require('express');
const db = require('../config/db');
const router = express.Router();

router.get('/', async (req, res) => {
    try {
        const [products] = await db.query(
            `SELECT p.*, c.name AS category_name 
             FROM products p 
             LEFT JOIN categories c ON p.category_id = c.id 
             WHERE p.is_active = TRUE 
             ORDER BY p.id DESC`
        );
        for (const p of products) {
            const [variants] = await db.query(
                'SELECT * FROM product_variants WHERE product_id = ?',
                [p.id]
            );
            p.variants = variants;
        }
        res.json(products);
    } catch (err) {
        res.status(500).json({ message: 'ไม่สามารถโหลดรายการสินค้าได้', error: err.message });
    }
});

module.exports = router;