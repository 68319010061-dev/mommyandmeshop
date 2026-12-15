<script setup>
import { ref } from 'vue'
import { useAuthStore } from '../stores/auth'
import { useRouter } from 'vue-router'

const username = ref('')
const password = ref('')
const error = ref('')
const auth = useAuthStore()
const router = useRouter()

const submitLogin = async () => {
  error.value = ''
  try {
    await auth.login(username.value, password.value)
    router.push('/')
  } catch (err) {
    error.value = err.response?.data?.message || 'เข้าสู่ระบบไม่สำเร็จ'
  }
}
</script>

<template>
  <div class="row justify-content-center my-5">
    <div class="col-md-4">
      <div class="card border-pink shadow-sm rounded-4 bg-white">
        <div class="card-body p-4">
          <div class="text-center mb-3">
            <span class="bg-pink-soft text-pink rounded-circle d-inline-flex align-items-center justify-content-center" style="width: 56px; height: 56px;">
              <i class="bi bi-heart-fill fs-3"></i>
            </span>
          </div>
          <h4 class="text-center mb-4 fw-bold text-pink">เข้าสู่ระบบ ร้านแม่และเด็ก</h4>
          <div v-if="error" class="alert alert-danger py-2 small">{{ error }}</div>
          <form @submit.prevent="submitLogin">
            <div class="mb-3">
              <label class="form-label small fw-bold">ชื่อผู้ใช้ (Username)</label>
              <input v-model="username" type="text" class="form-control border-pink" required />
            </div>
            <div class="mb-3">
              <label class="form-label small fw-bold">รหัสผ่าน</label>
              <input v-model="password" type="password" class="form-control border-pink" required />
            </div>
            <button type="submit" class="btn btn-pink w-100 rounded-pill py-2 fw-bold">เข้าสู่ระบบ</button>
          </form>
          <div class="mt-3 text-center small">
            ยังไม่มีบัญชี? <router-link to="/register" class="text-pink fw-bold text-decoration-none">สมัครสมาชิกใหม่</router-link>
          </div>
          <hr class="border-pink" />
          <div class="text-muted small text-center">
            ทดสอบ SuperAdmin: <code>superadmin</code> / <code>admin1234</code>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>