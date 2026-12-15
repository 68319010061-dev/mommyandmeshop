# Mommy & Me E-Commerce Platform

ระบบร้านค้าออนไลน์สินค้าแม่และเด็ก (Vue 3 + Express + MySQL + Docker)

## วิธีติดตั้งและรันโปรเจกต์
1. รันคำสั่ง: docker-compose up -d --build
2. นำเข้าฐานข้อมูล: docker exec -i mom007_db mysql -uroot -prootpassword123 rproduct_db < rproduct_db_latest.sql
3. เปิดเว็บ: http://localhost:5173