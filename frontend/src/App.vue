<script setup>
import { useAuthStore } from './stores/auth'
import { useCartStore } from './stores/cart'
import { useLangStore } from './stores/lang'
import { useRouter } from 'vue-router'

const auth = useAuthStore()
const cart = useCartStore()
const lang = useLangStore()
const router = useRouter()

const handleLogout = () => {
  auth.logout()
  router.push('/login')
}

const goToCheckout = () => {
  router.push('/checkout')
}
</script>

<template>
  <nav class="navbar navbar-expand-lg navbar-light bg-white shadow-sm sticky-top border-bottom border-pink">
    <div class="container">
      <router-link class="navbar-brand fw-bold text-pink fs-4 d-flex align-items-center" to="/">
        <span class="bg-pink-soft text-pink rounded-circle d-inline-flex align-items-center justify-content-center me-2" style="width: 38px; height: 38px;">
          <i class="bi bi-heart-fill"></i>
        </span>
        {{ lang.t('brand') }}
      </router-link>

      <div class="d-flex align-items-center gap-2 gap-md-3 flex-wrap">
        <!-- ปุ่มสลับภาษา TH / EN / 中文 -->
        <div class="btn-group btn-group-sm" role="group" aria-label="Language Switcher">
          <button type="button" @click="lang.setLang('th')" :class="['btn px-2', lang.current === 'th' ? 'btn-pink' : 'btn-outline-pink']">TH</button>
          <button type="button" @click="lang.setLang('en')" :class="['btn px-2', lang.current === 'en' ? 'btn-pink' : 'btn-outline-pink']">EN</button>
          <button type="button" @click="lang.setLang('zh')" :class="['btn px-2', lang.current === 'zh' ? 'btn-pink' : 'btn-outline-pink']">中文</button>
        </div>

        <!-- ปุ่ม Dashboard หลังบ้าน -->
        <router-link v-if="auth.isAuthenticated && ['SuperAdmin', 'Admin', 'staff'].includes(auth.user?.role)" to="/admin" class="btn btn-pink btn-sm rounded-pill px-3">
          <i class="bi bi-speedometer2 me-1"></i>{{ lang.t('admin_btn') }}
        </router-link>

        <router-link v-if="auth.isAuthenticated" to="/my-orders" class="btn btn-light border-pink text-pink btn-sm rounded-pill px-3">
          <i class="bi bi-receipt me-1"></i><span class="d-none d-sm-inline">{{ lang.t('my_orders') }}</span>
        </router-link>

        <button class="btn btn-outline-pink btn-sm rounded-pill position-relative px-3" type="button" data-bs-toggle="offcanvas" data-bs-target="#cartOffcanvas">
          <i class="bi bi-bag-heart-fill me-1"></i>{{ lang.t('cart') }}
          <span v-if="cart.totalItems > 0" class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger">
            {{ cart.totalItems }}
          </span>
        </button>

        <span v-if="auth.isAuthenticated" class="text-secondary small d-none d-lg-inline">
          <i class="bi bi-person-circle text-pink me-1"></i>
          {{ auth.user.full_name }}
          <span class="badge bg-pink-soft text-pink border border-pink ms-1">{{ auth.user.role }}</span>
        </span>

        <router-link v-if="!auth.isAuthenticated" to="/login" class="btn btn-pink btn-sm rounded-pill px-3">
          {{ lang.t('login') }}
        </router-link>
        <button v-else @click="handleLogout" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
          {{ lang.t('logout') }}
        </button>
      </div>
    </div>
  </nav>

  <main class="container py-4">
    <router-view />
  </main>

  <!-- Offcanvas ตะกร้าสินค้า -->
  <div class="offcanvas offcanvas-end" tabindex="-1" id="cartOffcanvas">
    <div class="offcanvas-header bg-pink-soft border-bottom border-pink">
      <h5 class="offcanvas-title fw-bold text-pink">
        <i class="bi bi-bag-heart-fill me-2"></i>{{ lang.t('cart_title') }} ({{ cart.totalItems }})
      </h5>
      <button type="button" class="btn-close" data-bs-dismiss="offcanvas"></button>
    </div>
    <div class="offcanvas-body d-flex flex-column">
      <div v-if="cart.items.length === 0" class="text-center my-auto text-muted">
        <i class="bi bi-cart-x display-4 text-pink opacity-50"></i>
        <p class="mt-2">{{ lang.t('cart_empty') }}</p>
      </div>
      <div v-else class="flex-grow-1 overflow-auto">
        <div v-for="item in cart.items" :key="item.variant_id" class="position-relative d-flex align-items-center gap-3 border-bottom pb-3 mb-3 pe-4">
          <button
            @click="cart.removeItem(item.variant_id)"
            type="button"
            class="btn btn-sm text-danger position-absolute top-0 end-0 p-0 lh-1"
            title="ลบรายการนี้"
            style="font-size: 1.25rem;"
          >
            <i class="bi bi-x-lg"></i>
          </button>
          <img :src="item.image_url" class="rounded-3 border" style="width: 64px; height: 64px; object-fit: cover;" />
          <div class="flex-grow-1">
            <h6 class="mb-0 small fw-bold">{{ lang.getProductName(item) }}</h6>
            <small class="text-muted d-block">{{ lang.t('cart_option') }}: {{ lang.trDynamic(item.option_name) }}</small>
            <span class="text-pink fw-bold small">฿{{ item.price.toLocaleString() }}</span>
          </div>
          <div class="d-flex align-items-center gap-1">
            <button @click="cart.updateQty(item.variant_id, -1)" class="btn btn-sm btn-outline-secondary px-2 py-0">-</button>
            <span class="px-2 small fw-bold">{{ item.quantity }}</span>
            <button @click="cart.updateQty(item.variant_id, 1)" class="btn btn-sm btn-outline-secondary px-2 py-0">+</button>
          </div>
        </div>
      </div>
      <div v-if="cart.items.length > 0" class="border-top pt-3">
        <div class="d-flex justify-content-between mb-3">
          <span class="fw-bold">{{ lang.t('cart_total') }}</span>
          <span class="fs-5 fw-bold text-pink">฿{{ cart.totalPrice.toLocaleString() }}</span>
        </div>
        <button @click="goToCheckout" data-bs-dismiss="offcanvas" class="btn btn-pink w-100 rounded-pill py-2 fw-bold">
          <i class="bi bi-credit-card me-1"></i>{{ lang.t('checkout_btn') }}
        </button>
      </div>
    </div>
  </div>

  <footer class="bg-white border-top border-pink py-4 mt-5">
    <div class="container">
      <div class="row g-4 text-muted small">
        <div class="col-md-4">
          <h6 class="fw-bold text-pink"><i class="bi bi-heart-fill me-1"></i>{{ lang.t('brand') }}</h6>
          <p class="mb-1">{{ lang.t('footer_desc') }}</p>
        </div>
        <div class="col-md-4">
          <h6 class="fw-bold text-dark">{{ lang.t('footer_service') }}</h6>
          <ul class="list-unstyled mb-0">
            <li><i class="bi bi-check2-circle text-pink me-1"></i>{{ lang.t('footer_s1') }}</li>
            <li><i class="bi bi-check2-circle text-pink me-1"></i>{{ lang.t('footer_s2') }}</li>
            <li><i class="bi bi-check2-circle text-pink me-1"></i>{{ lang.t('footer_s3') }}</li>
          </ul>
        </div>
        <div class="col-md-4">
          <h6 class="fw-bold text-dark">{{ lang.t('footer_contact') }}</h6>
          <p class="mb-1"><i class="bi bi-telephone-fill text-pink me-2"></i>02-007-0007 (09:00 - 20:00)</p>
          <p class="mb-0"><i class="bi bi-line text-success me-2"></i>Line Official: @mommyandme_shop</p>
        </div>
      </div>
      <hr class="border-pink my-3" />
      <div class="text-center text-muted small">
        © 2026 <strong>{{ lang.t('brand') }}</strong>. All rights reserved.
      </div>
    </div>
  </footer>
</template>