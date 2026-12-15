<script setup>
import { ref, onMounted, computed } from 'vue'
import axios from 'axios'
import { useAuthStore } from '../stores/auth'

const auth = useAuthStore()
const headers = computed(() => ({ Authorization: `Bearer ${auth.token}` }))

const activeTab = ref('overview')
const stats = ref({
  summary: { total_revenue: 0, total_orders: 0, pending_orders: 0, total_customers: 0, low_stock_count: 0 },
  low_stock_items: [],
  top_products: [],
  status_counts: []
})
const products = ref([])
const categories = ref([])
const orders = ref([])
const users = ref([])
const slipPreview = ref(null)

const showAddModal = ref(false)
const newProduct = ref({
  category_id: 1,
  name: '',
  brand: 'Mommy & Me',
  age_range: '0-12 เดือน',
  description: '',
  base_price: 0,
  image_url: '',
  variants: [{ option_name: 'ขนาดมาตรฐาน', stock: 10, sku: '' }]
})

const editingProduct = ref(null)
const adminPreviewSlip = ref(null)
const newVariantRow = ref({ option_name: '', size_detail: '', price: null, stock: 10, sku: '' })

const addVariantToProduct = async () => {
  if (!newVariantRow.value.option_name) return
  try {
    const res = await axios.post(
      `http://localhost:5000/api/admin/products/${editingProduct.value.id}/variants`,
      newVariantRow.value,
      { headers: headers.value }
    )
    editingProduct.value.variants.push(res.data)
    newVariantRow.value = { option_name: '', size_detail: '', price: null, stock: 10, sku: '' }
    await loadData()
  } catch (err) {
    alert('เพิ่มไซส์/ขนาดไม่สำเร็จ')
  }
}

const saveVariantRow = async (v) => {
  try {
    await axios.put(`http://localhost:5000/api/admin/variants/${v.id}`, v, { headers: headers.value })
    alert(`อัปเดตตัวเลือก "${v.option_name}" เรียบร้อย`)
    await loadData()
  } catch (err) {
    alert('อัปเดตไม่สำเร็จ')
  }
}

const removeVariantRow = async (variantId) => {
  if (!confirm('ยืนยันการลบตัวเลือกไซส์/ขนาดนี้?')) return
  try {
    await axios.delete(`http://localhost:5000/api/admin/variants/${variantId}`, { headers: headers.value })
    editingProduct.value.variants = editingProduct.value.variants.filter(item => item.id !== variantId)
    await loadData()
  } catch (err) {
    alert(err.response?.data?.message || 'ลบตัวเลือกไม่สำเร็จ')
  }
}

const statusLabels = {
  pending: { text: 'รอชำระเงิน', color: 'bg-warning text-dark' },
  paid: { text: 'ชำระเงินแล้ว (รอตรวจ)', color: 'bg-info text-dark' },
  processing: { text: 'กำลังแพ็คสินค้า', color: 'bg-primary' },
  shipped: { text: 'จัดส่งแล้ว', color: 'bg-secondary' },
  delivered: { text: 'ได้รับสินค้าแล้ว', color: 'bg-success' },
  cancelled: { text: 'ยกเลิก', color: 'bg-danger' }
}

const getStatusCount = (statusKey) => {
  const found = stats.value.status_counts.find(s => s.status === statusKey)
  return found ? Number(found.count) : 0
}

const loadData = async () => {
  try {
    const sRes = await axios.get('http://localhost:5000/api/admin/stats', { headers: headers.value })
    stats.value = sRes.data

    const pRes = await axios.get('http://localhost:5000/api/products')
    products.value = pRes.data

    if (['SuperAdmin', 'Admin'].includes(auth.user?.role)) {
      const cRes = await axios.get('http://localhost:5000/api/admin/categories', { headers: headers.value })
      categories.value = cRes.data
    }

    const oRes = await axios.get('http://localhost:5000/api/admin/orders', { headers: headers.value })
    orders.value = oRes.data

    if (auth.user?.role === 'SuperAdmin') {
      const uRes = await axios.get('http://localhost:5000/api/admin/users', { headers: headers.value })
      users.value = uRes.data
    }
  } catch (err) {
    console.error(err)
  }
}

onMounted(loadData)

const handleImageFile = (targetObj, event) => {
  const file = event.target.files[0]
  if (!file) return
  const reader = new FileReader()
  reader.onload = (e) => {
    targetObj.image_url = e.target.result
  }
  reader.readAsDataURL(file)
}

const createProduct = async () => {
  try {
    await axios.post('http://localhost:5000/api/admin/products', newProduct.value, { headers: headers.value })
    alert('เพิ่มสินค้าใหม่สำเร็จ!')
    showAddModal.value = false
    newProduct.value = { category_id: 1, name: '', brand: 'Mommy & Me', age_range: '0-12 เดือน', description: '', base_price: 0, image_url: '', variants: [{ option_name: 'ขนาดมาตรฐาน', stock: 10, sku: '' }] }
    await loadData()
  } catch (err) {
    alert(err.response?.data?.message || 'เพิ่มสินค้าไม่สำเร็จ')
  }
}

const saveEditProduct = async () => {
  try {
    await axios.put(`http://localhost:5000/api/admin/products/${editingProduct.value.id}`, editingProduct.value, { headers: headers.value })
    alert('บันทึกการแก้ไขสินค้าและรูปภาพเรียบร้อย!')
    editingProduct.value = null
    await loadData()
  } catch (err) {
    alert('บันทึกไม่สำเร็จ')
  }
}

const updateStock = async (variant) => {
  await axios.patch(`http://localhost:5000/api/admin/variants/${variant.id}/stock`, { stock: variant.stock }, { headers: headers.value })
  alert(`อัปเดตสต็อก "${variant.option_name}" เป็น ${variant.stock} ชิ้นแล้ว`)
  await loadData()
}

const deleteProduct = async (id) => {
  if (!confirm('ยืนยันการลบสินค้านี้?')) return
  await axios.delete(`http://localhost:5000/api/admin/products/${id}`, { headers: headers.value })
  await loadData()
}

const updateOrderStatus = async (order) => {
  await axios.patch(`http://localhost:5000/api/admin/orders/${order.id}/status`, { status: order.status }, { headers: headers.value })
  alert(`อัปเดตสถานะออเดอร์ #${order.id} เรียบร้อย`)
  await loadData()
}

const updateUserRole = async (user) => {
  await axios.patch(`http://localhost:5000/api/admin/users/${user.id}/role`, { role: user.role, is_active: user.is_active }, { headers: headers.value })
  alert(`อัปเดตสิทธิ์ของ ${user.username} เรียบร้อย`)
}
</script>

<template>
  <div>
    <!-- แถบหัวข้อ Dashboard -->
    <div class="d-flex flex-wrap justify-content-between align-items-center mb-4 gap-2">
      <div>
        <h4 class="fw-bold text-pink mb-0"><i class="bi bi-speedometer2 me-2"></i>ระบบจัดการหลังบ้าน (Back-Office)</h4>
        <small class="text-muted">เข้าใช้งานในสิทธิ์: <strong class="text-pink">{{ auth.user?.role }}</strong></small>
      </div>
      <div class="d-flex flex-wrap gap-2">
        <button @click="activeTab = 'overview'" :class="['btn btn-sm rounded-pill px-3', activeTab === 'overview' ? 'btn-pink' : 'btn-outline-pink']">
          <i class="bi bi-graph-up-arrow me-1"></i>ภาพรวมยอดขาย
        </button>
        <button v-if="['SuperAdmin', 'Admin'].includes(auth.user?.role)" @click="activeTab = 'products'" :class="['btn btn-sm rounded-pill px-3', activeTab === 'products' ? 'btn-pink' : 'btn-outline-pink']">
          <i class="bi bi-box-seam me-1"></i>จัดการสินค้า & รูปภาพ
        </button>
        <button @click="activeTab = 'orders'" :class="['btn btn-sm rounded-pill px-3', activeTab === 'orders' ? 'btn-pink' : 'btn-outline-pink']">
          <i class="bi bi-receipt me-1"></i>คำสั่งซื้อ ({{ orders.length }})
        </button>
        <button v-if="auth.user?.role === 'SuperAdmin'" @click="activeTab = 'users'" :class="['btn btn-sm rounded-pill px-3', activeTab === 'users' ? 'btn-pink' : 'btn-outline-pink']">
          <i class="bi bi-people-fill me-1"></i>สิทธิ์ผู้ใช้
        </button>
      </div>
    </div>

    <!-- TAB 0: ภาพรวมยอดขาย & สถิติร้านค้า -->
    <div v-if="activeTab === 'overview'">
      <!-- 4 การ์ดสรุป KPI -->
      <div class="row g-3 mb-4">
        <div class="col-sm-6 col-xl-3">
          <div class="card border-pink rounded-4 shadow-sm h-100 p-3 bg-white">
            <div class="d-flex justify-content-between align-items-start">
              <div>
                <div class="text-muted small fw-bold">ยอดขายรวม (ชำระแล้ว)</div>
                <h3 class="fw-bold text-pink mt-1 mb-0">฿{{ stats.summary.total_revenue.toLocaleString() }}</h3>
              </div>
              <span class="bg-pink-soft text-pink rounded-circle d-flex align-items-center justify-content-center" style="width: 44px; height: 44px;">
                <i class="bi bi-currency-dollar fs-5"></i>
              </span>
            </div>
            <small class="text-success mt-2 d-block"><i class="bi bi-check-circle-fill me-1"></i>อัปเดตเรียลไทม์</small>
          </div>
        </div>

        <div class="col-sm-6 col-xl-3">
          <div class="card border-pink rounded-4 shadow-sm h-100 p-3 bg-white">
            <div class="d-flex justify-content-between align-items-start">
              <div>
                <div class="text-muted small fw-bold">คำสั่งซื้อทั้งหมด</div>
                <h3 class="fw-bold text-dark mt-1 mb-0">{{ stats.summary.total_orders }} <span class="fs-6 fw-normal text-muted">รายการ</span></h3>
              </div>
              <span class="bg-pink-soft text-pink rounded-circle d-flex align-items-center justify-content-center" style="width: 44px; height: 44px;">
                <i class="bi bi-bag-check-fill fs-5"></i>
              </span>
            </div>
            <small class="text-warning-emphasis mt-2 d-block">
              <i class="bi bi-clock-history me-1"></i>รอดำเนินการ {{ stats.summary.pending_orders }} รายการ
            </small>
          </div>
        </div>

        <div class="col-sm-6 col-xl-3">
          <div class="card border-pink rounded-4 shadow-sm h-100 p-3 bg-white">
            <div class="d-flex justify-content-between align-items-start">
              <div>
                <div class="text-muted small fw-bold">ลูกค้าสมาชิก</div>
                <h3 class="fw-bold text-dark mt-1 mb-0">{{ stats.summary.total_customers }} <span class="fs-6 fw-normal text-muted">คน</span></h3>
              </div>
              <span class="bg-pink-soft text-pink rounded-circle d-flex align-items-center justify-content-center" style="width: 44px; height: 44px;">
                <i class="bi bi-people-fill fs-5"></i>
              </span>
            </div>
            <small class="text-muted mt-2 d-block">บัญชีระดับ Customer</small>
          </div>
        </div>

        <div class="col-sm-6 col-xl-3">
          <div class="card border-pink rounded-4 shadow-sm h-100 p-3 bg-white">
            <div class="d-flex justify-content-between align-items-start">
              <div>
                <div class="text-muted small fw-bold">สินค้าใกล้หมดสต็อก</div>
                <h3 class="fw-bold mt-1 mb-0" :class="stats.summary.low_stock_count > 0 ? 'text-danger' : 'text-success'">
                  {{ stats.summary.low_stock_count }} <span class="fs-6 fw-normal text-muted">แบบ</span>
                </h3>
              </div>
              <span class="bg-pink-soft text-pink rounded-circle d-flex align-items-center justify-content-center" style="width: 44px; height: 44px;">
                <i class="bi bi-exclamation-triangle-fill fs-5"></i>
              </span>
            </div>
            <small class="text-muted mt-2 d-block">แจ้งเตือนเมื่อเหลือน้อยกว่า 10 ชิ้น</small>
          </div>
        </div>
      </div>

      <div class="row g-4">
        <!-- ตารางสินค้าขายดี Top 5 -->
        <div class="col-lg-7">
          <div class="card border-pink rounded-4 shadow-sm bg-white p-4 h-100">
            <h6 class="fw-bold text-pink mb-3"><i class="bi bi-trophy-fill me-2"></i>อันดับสินค้าขายดี (Top Best Sellers)</h6>
            <div v-if="stats.top_products.length === 0" class="text-center py-5 text-muted">
              <i class="bi bi-bar-chart fs-1 text-pink opacity-50"></i>
              <p class="mt-2 mb-0">ยังไม่มีข้อมูลการสั่งซื้อสินค้าในระบบ</p>
            </div>
            <div v-else class="table-responsive">
              <table class="table align-middle mb-0 small">
                <thead class="bg-pink-soft text-pink">
                  <tr>
                    <th style="width: 60px;">อันดับ</th>
                    <th>สินค้า</th>
                    <th class="text-center">ขายได้ (ชิ้น)</th>
                    <th class="text-end">ยอดขายรวม</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="(item, index) in stats.top_products" :key="item.id">
                    <td>
                      <span class="badge rounded-pill px-2 py-1" :class="index === 0 ? 'bg-pink text-white' : 'bg-pink-soft text-pink border border-pink'">
                        #{{ index + 1 }}
                      </span>
                    </td>
                    <td>
                      <div class="d-flex align-items-center gap-2">
                        <img :src="item.image_url" class="rounded-2 border" style="width: 42px; height: 42px; object-fit: cover;" />
                        <span class="fw-bold">{{ item.name }}</span>
                      </div>
                    </td>
                    <td class="text-center fw-bold">{{ item.total_sold }} ชิ้น</td>
                    <td class="text-end fw-bold text-pink">฿{{ Number(item.revenue).toLocaleString() }}</td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
        </div>

        <!-- สรุปสถานะออเดอร์ & แจ้งเตือนสต็อก -->
        <div class="col-lg-5 d-flex flex-column gap-4">
          <div class="card border-pink rounded-4 shadow-sm bg-white p-4">
            <h6 class="fw-bold text-pink mb-3"><i class="bi bi-pie-chart-fill me-2"></i>สรุปสถานะคำสั่งซื้อ</h6>
            <div class="d-flex flex-column gap-2 small">
              <div v-for="(info, key) in statusLabels" :key="key" class="d-flex justify-content-between align-items-center border-bottom pb-2">
                <span><span class="badge me-2" :class="info.color">{{ info.text }}</span></span>
                <span class="fw-bold">{{ getStatusCount(key) }} รายการ</span>
              </div>
            </div>
          </div>

          <div class="card border-pink rounded-4 shadow-sm bg-white p-4">
            <h6 class="fw-bold text-danger mb-3"><i class="bi bi-box-seam-fill me-2"></i>รายการสินค้าใกล้หมดสต็อก</h6>
            <div v-if="stats.low_stock_items.length === 0" class="text-success small">
              <i class="bi bi-check-circle me-1"></i>สต็อกสินค้าทุกรายการอยู่ในเกณฑ์ปกติ
            </div>
            <ul v-else class="list-group list-group-flush small">
              <li v-for="low in stats.low_stock_items" :key="low.id" class="list-group-item px-0 d-flex justify-content-between align-items-center">
                <span>{{ low.product_name }} <span class="text-muted">({{ low.option_name }})</span></span>
                <span class="badge bg-danger rounded-pill">เหลือ {{ low.stock }} ชิ้น</span>
              </li>
            </ul>
          </div>
        </div>
      </div>
    </div>

    <!-- TAB 1: จัดการสินค้า & รูปภาพ & สต็อก -->
    <div v-if="activeTab === 'products' && ['SuperAdmin', 'Admin'].includes(auth.user?.role)">
      <div class="d-flex justify-content-between align-items-center mb-3">
        <h6 class="fw-bold mb-0">รายการสินค้าทั้งหมด ({{ products.length }} รายการ)</h6>
        <button @click="showAddModal = !showAddModal" class="btn btn-pink btn-sm rounded-pill px-3">
          <i class="bi bi-plus-circle me-1"></i>เพิ่มสินค้าใหม่
        </button>
      </div>

      <!-- ฟอร์มเพิ่มสินค้าใหม่ -->
      <div v-if="showAddModal" class="card border-pink rounded-4 shadow-sm p-4 mb-4 bg-white">
        <h6 class="fw-bold text-pink mb-3">เพิ่มสินค้าแม่และเด็กใหม่</h6>
        <form @submit.prevent="createProduct" class="row g-3">
          <div class="col-md-6">
            <label class="form-label small fw-bold">ชื่อสินค้า *</label>
            <input v-model="newProduct.name" type="text" class="form-control border-pink" required />
          </div>
          <div class="col-md-3">
            <label class="form-label small fw-bold">หมวดหมู่</label>
            <select v-model="newProduct.category_id" class="form-select border-pink">
              <option v-for="c in categories" :key="c.id" :value="c.id">{{ c.name }}</option>
            </select>
          </div>
          <div class="col-md-3">
            <label class="form-label small fw-bold">ราคา (บาท) *</label>
            <input v-model.number="newProduct.base_price" type="number" class="form-control border-pink" required />
          </div>
          <div class="col-md-4">
            <label class="form-label small fw-bold">ช่วงวัยแนะนำ</label>
            <input v-model="newProduct.age_range" type="text" class="form-control border-pink" placeholder="เช่น 0-12 เดือน" />
          </div>
          <div class="col-md-8">
            <label class="form-label small fw-bold">เลือกรูปภาพสินค้าจากเครื่อง (หรือวาง URL)</label>
            <div class="input-group">
              <input type="file" accept="image/*" @change="handleImageFile(newProduct, $event)" class="form-control border-pink" />
              <input v-model="newProduct.image_url" type="text" class="form-control border-pink" placeholder="หรือวางลิงก์รูปภาพ..." />
            </div>
          </div>
          <div class="col-12">
            <label class="form-label small fw-bold">รายละเอียดสินค้า</label>
            <textarea v-model="newProduct.description" class="form-control border-pink" rows="2"></textarea>
          </div>
          <div class="col-12">
            <label class="form-label small fw-bold">ตัวเลือกสินค้า & สต็อกเริ่มต้น</label>
            <div v-for="(v, idx) in newProduct.variants" :key="idx" class="row g-2 mb-2">
              <div class="col-5"><input v-model="v.option_name" class="form-control form-control-sm border-pink" placeholder="ชื่อตัวเลือก เช่น ไซส์ S" required /></div>
              <div class="col-3"><input v-model.number="v.stock" type="number" class="form-control form-control-sm border-pink" placeholder="จำนวนสต็อก" required /></div>
              <div class="col-3"><input v-model="v.sku" class="form-control form-control-sm border-pink" placeholder="รหัส SKU" /></div>
              <div class="col-1"><button type="button" @click="newProduct.variants.splice(idx, 1)" v-if="newProduct.variants.length > 1" class="btn btn-sm btn-outline-danger">x</button></div>
            </div>
            <button type="button" @click="newProduct.variants.push({ option_name: '', stock: 10, sku: '' })" class="btn btn-sm btn-outline-pink">+ เพิ่มตัวเลือก</button>
          </div>
          <div class="col-12 text-end">
            <button type="button" @click="showAddModal = false" class="btn btn-light me-2">ยกเลิก</button>
            <button type="submit" class="btn btn-pink px-4">บันทึกสินค้า</button>
          </div>
        </form>
      </div>

      <!-- ฟอร์มแก้ไขสินค้า -->
      <div v-if="editingProduct" class="card border-pink rounded-4 shadow p-4 mb-4 bg-pink-soft">
        <h6 class="fw-bold text-pink mb-3"><i class="bi bi-pencil-square me-1"></i>แก้ไขข้อมูล & เปลี่ยนรูปภาพสินค้า: {{ editingProduct.name }}</h6>
        <div class="row g-3 align-items-center">
          <div class="col-md-3 text-center">
            <img :src="editingProduct.image_url" class="img-fluid rounded-3 border bg-white" style="max-height: 140px; object-fit: contain;" />
          </div>
          <div class="col-md-9">
            <div class="row g-2">
              <div class="col-md-6">
                <label class="form-label small fw-bold">ชื่อสินค้า</label>
                <input v-model="editingProduct.name" class="form-control form-control-sm border-pink" />
              </div>
              <div class="col-md-3">
                <label class="form-label small fw-bold">ราคา (บาท)</label>
                <input v-model.number="editingProduct.base_price" type="number" class="form-control form-control-sm border-pink" />
              </div>
              <div class="col-md-3">
                <label class="form-label small fw-bold">ช่วงวัย</label>
                <input v-model="editingProduct.age_range" class="form-control form-control-sm border-pink" />
              </div>
                              <div class="col-12">
                  <label class="form-label small fw-bold text-pink">อัปโหลดไฟล์รูปภาพสินค้าจริงจากคอมพิวเตอร์:</label>
                  <input type="file" accept="image/*" @change="handleImageFile(editingProduct, $event)" class="form-control form-control-sm border-pink bg-white" />
                </div>
                <div class="col-12 mt-3 pt-2 border-top border-pink">
                  <label class="form-label small fw-bold text-dark">จัดการตัวเลือก ไซส์ / ขนาด / สี ของสินค้านี้:</label>
                  <div v-for="v in editingProduct.variants" :key="v.id" class="border border-pink rounded-3 p-2 mb-2 bg-white">
                    <div class="row g-1 align-items-center mb-1">
                      <div class="col-4"><input v-model="v.option_name" class="form-control form-control-sm border-pink" placeholder="ขนาด/กรัม เช่น 200 กรัม" /></div>
                      <div class="col-3"><input v-model.number="v.price" type="number" class="form-control form-control-sm border-pink text-center" placeholder="ราคา (บาท)" /></div>
                      <div class="col-2"><input v-model.number="v.stock" type="number" class="form-control form-control-sm border-pink text-center" placeholder="สต็อก" /></div>
                      <div class="col-3 d-flex gap-1">
                        <button type="button" @click="saveVariantRow(v)" class="btn btn-sm btn-outline-pink w-100">บันทึก</button>
                        <button type="button" @click="removeVariantRow(v.id)" v-if="editingProduct.variants.length > 1" class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></button>
                      </div>
                    </div>
                    <input v-model="v.size_detail" class="form-control form-control-sm border-pink" placeholder="คำอธิบายขนาด/สัดส่วน (ซม. / นิ้ว / ปริมาณ)" />
                  </div>
                  <div class="border border-pink rounded-3 p-2 mt-2 bg-white">
                    <div class="row g-1 align-items-center mb-1">
                      <div class="col-4"><input v-model="newVariantRow.option_name" class="form-control form-control-sm border-pink" placeholder="+ ขนาดใหม่ เช่น 300 กรัม" /></div>
                      <div class="col-3"><input v-model.number="newVariantRow.price" type="number" class="form-control form-control-sm border-pink text-center" placeholder="ราคา (บาท)" /></div>
                      <div class="col-2"><input v-model.number="newVariantRow.stock" type="number" class="form-control form-control-sm border-pink text-center" placeholder="สต็อก" /></div>
                      <div class="col-3"><button type="button" @click="addVariantToProduct" class="btn btn-sm btn-pink w-100">+ เพิ่ม</button></div>
                    </div>
                    <input v-model="newVariantRow.size_detail" class="form-control form-control-sm border-pink" placeholder="สัดส่วน / ปริมาณเพิ่มเติม (ถ้ามี)" />
                  </div>
                </div>
              <div class="col-12 text-end mt-2">
                <button @click="editingProduct = null" class="btn btn-sm btn-light me-2">ปิด</button>
                <button @click="saveEditProduct" class="btn btn-sm btn-pink px-4">บันทึกการแก้ไข</button>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- ตารางรายการสินค้า -->
      <div class="table-responsive bg-white rounded-4 border border-pink shadow-sm">
        <table class="table align-middle mb-0">
          <thead class="bg-pink-soft text-pink small">
            <tr>
              <th>รูปภาพ</th>
              <th>ชื่อสินค้า</th>
              <th>ราคา</th>
              <th>จัดการสต็อกตามตัวเลือก</th>
              <th class="text-end">จัดการ</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="p in products" :key="p.id">
              <td><img :src="p.image_url" class="rounded-3 border" style="width: 60px; height: 60px; object-fit: cover;" /></td>
              <td>
                <div class="fw-bold small">{{ p.name }}</div>
                <span class="badge bg-pink-soft text-pink border border-pink">{{ p.age_range }}</span>
              </td>
              <td class="fw-bold text-pink">฿{{ Number(p.base_price).toLocaleString() }}</td>
              <td>
                <div v-for="v in p.variants" :key="v.id" class="d-flex align-items-center gap-2 mb-1 small">
                  <span style="min-width: 120px;">{{ v.option_name }}:</span>
                  <input v-model.number="v.stock" type="number" class="form-control form-control-sm border-pink text-center" style="width: 70px;" />
                  <button @click="updateStock(v)" class="btn btn-outline-pink btn-sm py-0 px-2">บันทึก</button>
                </div>
              </td>
              <td class="text-end">
                <button @click="editingProduct = { ...p }" class="btn btn-sm btn-outline-primary me-1"><i class="bi bi-image me-1"></i>แก้ไข/เปลี่ยนรูป</button>
                <button @click="deleteProduct(p.id)" class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- TAB 2: จัดการคำสั่งซื้อและตรวจสลิป -->
    <div v-if="activeTab === 'orders'">
      <div class="table-responsive bg-white rounded-4 border border-pink shadow-sm">
        <table class="table align-middle mb-0 small">
          <thead class="bg-pink-soft text-pink">
            <tr>
              <th>รหัส</th>
              <th>ลูกค้า & ที่อยู่จัดส่ง</th>
              <th>รายการสินค้า</th>
              <th>ยอดรวม</th>
              <th>หลักฐานโอนเงิน</th>
              <th>สถานะออเดอร์</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="o in orders" :key="o.id">
              <td class="fw-bold text-pink">#{{ o.id }}</td>
              <td>
                <div class="fw-bold">{{ o.full_name }}</div>
                <div class="text-muted">{{ o.shipping_address }}</div>
              </td>
              <td>
                <div v-for="i in o.items" :key="i.id">- {{ i.product_name }} ({{ i.option_name }}) x{{ i.quantity }}</div>
              </td>
              <td class="fw-bold text-pink">฿{{ Number(o.total_amount).toLocaleString() }}</td>
              <td>
                <button v-if="o.slip_image" @click="slipPreview = o.slip_image" class="btn btn-sm btn-outline-success rounded-pill">
                  <i class="bi bi-image me-1"></i>ดูสลิป
                </button>
                <span v-else class="text-muted">ยังไม่แนบสลิป</span>
              </td>
              <td>
                <div class="d-flex gap-1">
                  <select v-model="o.status" class="form-select form-select-sm border-pink">
                    <option value="pending">รอชำระเงิน</option>
                    <option value="paid">ชำระเงินแล้ว</option>
                    <option value="processing">กำลังแพ็คสินค้า</option>
                    <option value="shipped">จัดส่งแล้ว</option>
                    <option value="delivered">ได้รับสินค้าแล้ว</option>
                    <option value="cancelled">ยกเลิก</option>
                  </select>
                  <button @click="updateOrderStatus(o)" class="btn btn-sm btn-pink">บันทึก</button>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <div v-if="slipPreview" class="position-fixed top-0 start-0 w-100 h-100 bg-dark bg-opacity-75 d-flex align-items-center justify-content-center" style="z-index: 2000;" @click="slipPreview = null">
        <div class="bg-white p-3 rounded-4 text-center" @click.stop>
          <img :src="slipPreview" class="img-fluid rounded-3 mb-2" style="max-height: 75vh;" />
          <div><button @click="slipPreview = null" class="btn btn-pink btn-sm rounded-pill px-4">ปิดหน้าต่าง</button></div>
        </div>
      </div>
    </div>

    <!-- TAB 3: จัดการสิทธิ์ผู้ใช้งาน (เฉพาะ SuperAdmin) -->
    <div v-if="activeTab === 'users' && auth.user?.role === 'SuperAdmin'">
      <div class="table-responsive bg-white rounded-4 border border-pink shadow-sm">
        <table class="table align-middle mb-0 small">
          <thead class="bg-pink-soft text-pink">
            <tr>
              <th>ID</th>
              <th>ชื่อผู้ใช้</th>
              <th>ชื่อ-นามสกุล</th>
              <th>อีเมล</th>
              <th>ระดับสิทธิ์ (Role)</th>
              <th>สถานะบัญชี</th>
              <th>บันทึก</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="u in users" :key="u.id">
              <td>{{ u.id }}</td>
              <td class="fw-bold">{{ u.username }}</td>
              <td>{{ u.full_name }}</td>
              <td>{{ u.email }}</td>
              <td>
                <select v-model="u.role" class="form-select form-select-sm border-pink">
                  <option value="SuperAdmin">SuperAdmin</option>
                  <option value="Admin">Admin</option>
                  <option value="staff">staff</option>
                  <option value="customer">customer</option>
                </select>
              </td>
              <td>
                <select v-model="u.is_active" class="form-select form-select-sm border-pink">
                  <option :value="1">เปิดใช้งาน</option>
                  <option :value="0">ระงับบัญชี</option>
                </select>
              </td>
              <td>
                <button @click="updateUserRole(u)" class="btn btn-sm btn-pink">อัปเดต</button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
    <!-- Modal ตรวจสลิปโอนเงิน (หลังบ้าน) -->
    <div v-if="adminPreviewSlip" class="position-fixed top-0 start-0 w-100 h-100 bg-dark bg-opacity-75 d-flex align-items-center justify-content-center p-3" style="z-index: 1060;" @click="adminPreviewSlip = null">
      <div class="bg-white rounded-4 p-3 shadow-lg text-center" style="max-width: 420px; width: 100%;" @click.stop>
        <div class="d-flex justify-content-between align-items-center mb-2">
          <h6 class="fw-bold text-pink mb-0"><i class="bi bi-check-circle-fill me-1"></i>ตรวจสอบสลิปโอนเงินลูกค้า</h6>
          <button @click="adminPreviewSlip = null" class="btn-close"></button>
        </div>
        <img :src="adminPreviewSlip" class="img-fluid rounded-3 border" style="max-height: 70vh; object-fit: contain;" />
      </div>
    </div>
  </div>
</template>