<script setup>
import { ref } from 'vue'
import { useCartStore } from '../stores/cart'
import { useAuthStore } from '../stores/auth'
import { useRouter } from 'vue-router'
import axios from 'axios'

const cart = useCartStore()
const auth = useAuthStore()
const router = useRouter()

const shippingAddress = ref('')
const loading = ref(false)
const error = ref('')

const submitOrder = async () => {
  if (!auth.isAuthenticated) {
    alert('กรุณาเข้าสู่ระบบก่อนทำการสั่งซื้อ')
    router.push('/login')
    return
  }

  error.value = ''
  loading.value = true
  try {
    const payload = {
      shipping_address: shippingAddress.value,
      items: cart.items.map(i => ({
        variant_id: i.variant_id,
        quantity: i.quantity
      }))
    }

    const res = await axios.post('http://localhost:5000/api/orders', payload, {
      headers: { Authorization: `Bearer ${auth.token}` }
    })

    cart.clearCart()
    alert(`สั่งซื้อสำเร็จ! หมายเลขคำสั่งซื้อ #${res.data.orderId}`)
    router.push('/my-orders')
  } catch (err) {
    error.value = err.response?.data?.message || 'เกิดข้อผิดพลาดในการสั่งซื้อ'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="row justify-content-center">
    <div class="col-lg-8">
      <h4 class="fw-bold text-pink mb-4">
        <i class="bi bi-bag-check-fill me-2"></i>ยืนยันคำสั่งซื้อและที่อยู่จัดส่ง
      </h4>

      <div v-if="cart.items.length === 0" class="bg-white rounded-4 p-5 text-center border border-pink">
        <p class="text-muted">ไม่มีสินค้าในตะกร้า</p>
        <router-link to="/" class="btn btn-pink rounded-pill px-4">กลับไปเลือกสินค้า</router-link>
      </div>

      <div v-else class="row g-4">
        <div class="col-md-7">
          <div class="card border-pink rounded-4 shadow-sm bg-white">
            <div class="card-body p-4">
              <h6 class="fw-bold mb-3"><i class="bi bi-geo-alt-fill text-pink me-1"></i>ข้อมูลการจัดส่ง</h6>
              <div v-if="error" class="alert alert-danger small py-2">{{ error }}</div>

              <div v-if="!auth.isAuthenticated" class="alert alert-warning small">
                กรุณา <router-link to="/login" class="fw-bold text-pink">เข้าสู่ระบบ</router-link> หรือ
                <router-link to="/register" class="fw-bold text-pink">สมัครสมาชิก</router-link> ก่อนยืนยันคำสั่งซื้อ
              </div>

              <form @submit.prevent="submitOrder">
                <div class="mb-3">
                  <label class="form-label small fw-bold">ชื่อผู้รับ</label>
                  <input type="text" class="form-control bg-light" :value="auth.user?.full_name || 'กรุณาเข้าสู่ระบบ'" disabled />
                </div>
                <div class="mb-3">
                  <label class="form-label small fw-bold">ที่อยู่จัดส่ง (พร้อมเบอร์โทรติดต่อ) *</label>
                  <textarea
                    v-model="shippingAddress"
                    class="form-control border-pink"
                    rows="4"
                    placeholder="กรอกชื่อ-นามสกุลผู้รับ, เบอร์โทรศัพท์, บ้านเลขที่, ถนน, ตำบล/แขวง, อำเภอ/เขต, จังหวัด และรหัสไปรษณีย์"
                    required
                  ></textarea>
                </div>

                <div class="bg-pink-soft rounded-3 p-3 mb-3 border border-pink small">
                  <div class="fw-bold text-pink mb-1"><i class="bi bi-bank me-1"></i>ช่องทางการชำระเงิน (โอนผ่านบัญชีธนาคาร)</div>
                  <div>ธนาคารกสิกรไทย: <strong>007-2-88990-1</strong></div>
                  <div>ชื่อบัญชี: <strong>บจก. ร้านแม่และเด็ก</strong></div>
                  <div class="text-muted mt-1">* สามารถอัปโหลดสลิปโอนเงินได้ในหน้า "ประวัติคำสั่งซื้อ" หลังกดยืนยัน</div>
                </div>

                <button type="submit" :disabled="loading || !auth.isAuthenticated" class="btn btn-pink w-100 rounded-pill py-2 fw-bold">
                  {{ loading ? 'กำลังดำเนินการ...' : `ยืนยันคำสั่งซื้อ (฿${cart.totalPrice.toLocaleString()})` }}
                </button>
              </form>
            </div>
          </div>
        </div>

        <div class="col-md-5">
          <div class="card border-pink rounded-4 shadow-sm bg-white">
            <div class="card-body p-4">
              <h6 class="fw-bold mb-3">สรุปรายการสินค้า ({{ cart.totalItems }} ชิ้น)</h6>
              <div v-for="item in cart.items" :key="item.variant_id" class="d-flex justify-content-between align-items-center border-bottom pb-2 mb-2 small">
                <div>
                  <div class="fw-bold">{{ item.name }}</div>
                  <div class="text-muted">{{ item.option_name }} x {{ item.quantity }}</div>
                </div>
                <div class="fw-bold text-pink">฿{{ (item.price * item.quantity).toLocaleString() }}</div>
              </div>
              <div class="d-flex justify-content-between pt-2">
                <span class="fw-bold">ยอดชำระสุทธิ</span>
                <span class="fs-5 fw-bold text-pink">฿{{ cart.totalPrice.toLocaleString() }}</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>