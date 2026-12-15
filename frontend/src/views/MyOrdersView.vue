<script setup>
import { ref, onMounted } from 'vue'
import axios from 'axios'
import { useAuthStore } from '../stores/auth'
import { useLangStore } from '../stores/lang'

const auth = useAuthStore()
const lang = useLangStore()
const orders = ref([])
const previewSlip = ref(null)

const loadOrders = async () => {
  try {
    const res = await axios.get('http://localhost:5000/api/orders/my-orders', {
      headers: { Authorization: `Bearer ${auth.token}` }
    })
    orders.value = res.data
  } catch (err) {
    console.error(err)
  }
}

onMounted(loadOrders)

const handleUploadSlip = (orderId, event) => {
  const file = event.target.files[0]
  if (!file) return
  const reader = new FileReader()
  reader.onload = async (e) => {
    try {
      await axios.put(
        `http://localhost:5000/api/orders/${orderId}/slip`,
        { slip_image: e.target.result },
        { headers: { Authorization: `Bearer ${auth.token}` } }
      )
      alert('แนบสลิปโอนเงินเรียบร้อยแล้ว! รอเจ้าหน้าที่ตรวจสอบสักครู่')
      await loadOrders()
    } catch (err) {
      alert('อัปโหลดสลิปไม่สำเร็จ กรุณาลองใหม่')
    }
  }
  reader.readAsDataURL(file)
}

const statusBadge = (status) => {
  if (status === 'รอชำระเงิน') return 'bg-warning text-dark'
  if (status === 'รอตรวจสอบสลิป') return 'bg-info text-dark'
  if (status === 'กำลังจัดส่ง') return 'bg-primary text-white'
  if (status === 'จัดส่งสำเร็จ') return 'bg-success text-white'
  return 'bg-secondary text-white'
}
</script>

<template>
  <div class="mx-auto" style="max-width: 900px;">
    <h4 class="fw-bold text-pink mb-3">
      <i class="bi bi-receipt-cutoff me-2"></i>{{ lang.t('my_orders') }}
    </h4>

    <!-- ข้อมูลบัญชีสำหรับโอนชำระเงิน -->
    <div class="card border-pink rounded-4 shadow-sm p-3 mb-4 bg-pink-soft">
      <div class="d-flex flex-wrap align-items-center justify-content-between gap-2">
        <div>
          <span class="badge bg-pink mb-1">ช่องทางชำระเงิน / Payment Info</span>
          <div class="fw-bold text-dark">ธนาคารกสิกรไทย (KBank) : 007-8-99007-1</div>
          <small class="text-secondary">ชื่อบัญชี: บจก. มัมมี่ แอนด์ มี ช็อป (Mommy & Me Shop Co., Ltd.)</small>
        </div>
        <div class="text-md-end small text-muted">
          <div><i class="bi bi-qr-code-scan text-pink me-1"></i>พร้อมเพย์ (PromptPay): <strong>0105566007007</strong></div>
          <div>โอนเงินแล้วกดปุ่ม <strong>"แนบสลิปโอนเงิน"</strong> ที่รายการสั่งซื้อด้านล่าง</div>
        </div>
      </div>
    </div>

    <div v-if="orders.length === 0" class="card border-pink rounded-4 p-5 text-center text-muted bg-white">
      <i class="bi bi-bag-x display-4 text-pink opacity-50 mb-2"></i>
      <p class="mb-0">ยังไม่มีประวัติคำสั่งซื้อ</p>
    </div>

    <div v-for="order in orders" :key="order.id" class="card border-pink rounded-4 shadow-sm mb-3 overflow-hidden bg-white">
      <div class="card-header bg-white border-bottom border-pink d-flex flex-wrap justify-content-between align-items-center gap-2 py-3">
        <div>
          <span class="fw-bold text-dark me-2">คำสั่งซื้อ #ORD-{{ String(order.id).padStart(4, '0') }}</span>
          <small class="text-muted">{{ new Date(order.created_at).toLocaleString('th-TH') }}</small>
        </div>
        <span :class="['badge rounded-pill px-3 py-2', statusBadge(order.status)]">
          {{ order.status }}
        </span>
      </div>

      <div class="card-body">
        <div v-for="item in order.items" :key="item.id" class="d-flex align-items-center gap-3 border-bottom pb-2 mb-2">
          <img :src="item.image_url" class="rounded-3 border" style="width: 54px; height: 54px; object-fit: cover;" />
          <div class="flex-grow-1">
            <div class="fw-bold small text-dark">{{ lang.getProductName({ name: item.product_name, name_en: item.name_en, name_zh: item.name_zh }) }}</div>
            <small class="text-muted">{{ lang.trDynamic(item.option_name) }} x {{ item.quantity }}</small>
          </div>
          <div class="fw-bold text-pink small">฿{{ (Number(item.unit_price) * Number(item.quantity)).toLocaleString() }}</div>
        </div>

        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 pt-2">
          <div class="small text-muted">
            <div><i class="bi bi-geo-alt-fill text-pink me-1"></i>{{ order.shipping_address }} ({{ order.phone }})</div>
          </div>

          <div class="d-flex flex-wrap align-items-center gap-2 ms-auto">
            <span class="fw-bold text-dark me-2">ยอดสุทธิ: <span class="fs-5 text-pink">฿{{ Number(order.total_amount).toLocaleString() }}</span></span>

            <!-- ปุ่มดูสลิปที่อัปโหลดแล้ว -->
            <button
              v-if="order.slip_image"
              @click="previewSlip = order.slip_image"
              class="btn btn-sm btn-outline-success rounded-pill px-3"
            >
              <i class="bi bi-image me-1"></i>ดูสลิปที่แนบ
            </button>

            <!-- ปุ่มอัปโหลด/เปลี่ยนสลิปโอนเงิน -->
            <label v-if="order.status !== 'จัดส่งสำเร็จ'" class="btn btn-sm btn-pink rounded-pill px-3 mb-0" style="cursor: pointer;">
              <i class="bi bi-upload me-1"></i>{{ order.slip_image ? 'เปลี่ยนสลิปใหม่' : 'แนบสลิปโอนเงิน' }}
              <input type="file" accept="image/*" class="d-none" @change="handleUploadSlip(order.id, $event)" />
            </label>
          </div>
        </div>
      </div>
    </div>

    <!-- Modal แสดงรูปสลิปขนาดเต็ม -->
    <div v-if="previewSlip" class="position-fixed top-0 start-0 w-100 h-100 bg-dark bg-opacity-75 d-flex align-items-center justify-content-center p-3" style="z-index: 1060;" @click="previewSlip = null">
      <div class="bg-white rounded-4 p-3 shadow-lg text-center" style="max-width: 420px; width: 100%;" @click.stop>
        <div class="d-flex justify-content-between align-items-center mb-2">
          <h6 class="fw-bold text-pink mb-0"><i class="bi bi-receipt me-1"></i>หลักฐานการโอนเงิน</h6>
          <button @click="previewSlip = null" class="btn-close"></button>
        </div>
        <img :src="previewSlip" class="img-fluid rounded-3 border" style="max-height: 70vh; object-fit: contain;" />
      </div>
    </div>
  </div>
</template>