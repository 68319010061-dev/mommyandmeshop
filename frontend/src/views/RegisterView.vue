<script setup>
import { ref } from 'vue'
import axios from 'axios'
import { useRouter } from 'vue-router'

const router = useRouter()
const form = ref({
  username: '',
  email: '',
  password: '',
  full_name: '',
  phone: '',
  address: ''
})
const error = ref('')
const loading = ref(false)

const submitRegister = async () => {
  error.value = ''
  loading.value = true
  try {
    await axios.post('http://localhost:5000/api/auth/register', form.value)
    alert('สมัครสมาชิกสำเร็จ! กรุณาเข้าสู่ระบบ')
    router.push('/login')
  } catch (err) {
    error.value = err.response?.data?.message || 'สมัครสมาชิกไม่สำเร็จ (ชื่อผู้ใช้หรืออีเมลอาจซ้ำ)'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="row justify-content-center my-4">
    <div class="col-md-6 col-lg-5">
      <div class="card border-pink shadow-sm rounded-4 bg-white">
        <div class="card-body p-4">
          <div class="text-center mb-3">
            <span class="bg-pink-soft text-pink rounded-circle d-inline-flex align-items-center justify-content-center" style="width: 56px; height: 56px;">
              <i class="bi bi-person-heart fs-3"></i>
            </span>
          </div>
          <h4 class="text-center mb-1 fw-bold text-pink">สมัครสมาชิกใหม่</h4>
          <p class="text-center text-muted small mb-4">ร้านแม่และเด็ก ยินดีต้อนรับคุณแม่และครอบครัว</p>

          <div v-if="error" class="alert alert-danger py-2 small">{{ error }}</div>

          <form @submit.prevent="submitRegister">
            <div class="mb-3">
              <label class="form-label small fw-bold">ชื่อ-นามสกุล *</label>
              <input v-model="form.full_name" type="text" class="form-control border-pink" placeholder="เช่น คุณแม่สมใจ ใจดี" required />
            </div>
            <div class="row g-2 mb-3">
              <div class="col-6">
                <label class="form-label small fw-bold">ชื่อผู้ใช้ (Username) *</label>
                <input v-model="form.username" type="text" class="form-control border-pink" required />
              </div>
              <div class="col-6">
                <label class="form-label small fw-bold">เบอร์โทรศัพท์</label>
                <input v-model="form.phone" type="tel" class="form-control border-pink" placeholder="08x-xxx-xxxx" />
              </div>
            </div>
            <div class="mb-3">
              <label class="form-label small fw-bold">อีเมล *</label>
              <input v-model="form.email" type="email" class="form-control border-pink" required />
            </div>
            <div class="mb-3">
              <label class="form-label small fw-bold">รหัสผ่าน *</label>
              <input v-model="form.password" type="password" class="form-control border-pink" minlength="4" required />
            </div>
            <div class="mb-3">
              <label class="form-label small fw-bold">ที่อยู่สำหรับจัดส่งสินค้า</label>
              <textarea v-model="form.address" class="form-control border-pink" rows="2" placeholder="บ้านเลขที่ ถนน ตำบล อำเภอ จังหวัด รหัสไปรษณีย์"></textarea>
            </div>
            <button type="submit" :disabled="loading" class="btn btn-pink w-100 rounded-pill py-2 fw-bold">
              {{ loading ? 'กำลังบันทึกข้อมูล...' : 'สมัครสมาชิก' }}
            </button>
          </form>

          <div class="mt-3 text-center small">
            มีบัญชีอยู่แล้ว? <router-link to="/login" class="text-pink fw-bold text-decoration-none">เข้าสู่ระบบที่นี่</router-link>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>