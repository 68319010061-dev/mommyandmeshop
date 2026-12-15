const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const db = require('./config/db');
require('dotenv').config();

const authRoutes = require('./routes/auth');
const productRoutes = require('./routes/products');
const orderRoutes = require('./routes/orders');
const adminRoutes = require('./routes/admin');

const app = express();
app.use(cors());
app.use(express.json({ limit: '15mb' }));

async function seedSuperAdmin() {
    try {
        const [rows] = await db.query("SELECT id FROM users WHERE role = 'SuperAdmin' LIMIT 1");
        if (rows.length === 0) {
            const hash = await bcrypt.hash('admin1234', 10);
            await db.query(
                "INSERT INTO users (username, email, password_hash, full_name, role) VALUES (?, ?, ?, ?, ?)",
                ['superadmin', 'admin@mom007.com', hash, 'ผู้ดูแลระบบสูงสุด (SuperAdmin)', 'SuperAdmin']
            );
        }
    } catch (err) {
        setTimeout(seedSuperAdmin, 3000);
    }
}

app.use('/api/auth', authRoutes);
app.use('/api/products', productRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/admin', adminRoutes);

app.get('/api/health', (req, res) => res.json({ status: 'OK' }));

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
    console.log('Backend running on port ' + PORT);
    seedSuperAdmin();
});