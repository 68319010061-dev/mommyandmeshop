<script setup>
import { ref, onMounted, computed } from 'vue'
import axios from 'axios'
import { useCartStore } from '../stores/cart'
import { useLangStore } from '../stores/lang'

const cart = useCartStore()
const lang = useLangStore()

const products = ref([])
const searchQuery = ref('')
const selectedCategory = ref('all')
const selectedAge = ref('all')
const selectedVariants = ref({})

// Modal ดูรายละเอียดสินค้าและเลือกไซส์/ขนาด
const detailProduct = ref(null)
const detailQty = ref(1)

onMounted(async () => {
  try {
    const res = await axios.get('http://localhost:5000/api/products')
    products.value = res.data
    res.data.forEach(p => {
      if (p.variants && p.variants.length > 0) {
        selectedVariants.value[p.id] = p.variants[0]
      }
    })
  } catch (err) {
    console.error(err)
  }
})

const categories = computed(() => {
  const names = new Set(products.value.map(p => p.category_name).filter(Boolean))
  return Array.from(names)
})

const filteredProducts = computed(() => {
  const q = searchQuery.value.trim().toLowerCase()
  return products.value.filter(p => {
    const matchSearch = !q ||
      (p.name && p.name.toLowerCase().includes(q)) ||
      (p.name_en && p.name_en.toLowerCase().includes(q)) ||
      (p.name_zh && p.name_zh.toLowerCase().includes(q)) ||
      (p.description && p.description.toLowerCase().includes(q))
    const matchCat = selectedCategory.value === 'all' || p.category_name === selectedCategory.value
    let matchAge = true
    if (selectedAge.value === 'newborn') matchAge = p.age_range?.includes('แรกเกิด')
    else if (selectedAge.value === '0-12') matchAge = p.age_range?.includes('0-12') || p.age_range?.includes('0-9') || p.age_range?.includes('6-12')
    else if (selectedAge.value === 'mom') matchAge = p.age_range?.includes('คุณแม่')
    return matchSearch && matchCat && matchAge
  })
})

const getDisplayPrice = (product) => {
  const v = selectedVariants.value[product.id]
  return Number(v?.price || product.base_price || 0)
}

const openDetail = (product) => {
  detailProduct.value = product
  detailQty.value = 1
}

const addedToast = ref('')

const handleAddToCart = (product, qty = 1) => {
  const variant = selectedVariants.value[product.id]
  if (!variant || Number(variant.stock) <= 0) return
  let ok = false
  for (let i = 0; i < qty; i++) {
    ok = cart.addItem(product, variant)
  }
  if (ok) {
    addedToast.value = `${lang.getProductName(product)} (${lang.trDynamic(variant.option_name)})`
    setTimeout(() => { addedToast.value = '' }, 2500)
  }
}
</script>

<template>
  <div>
    <!-- แถบจุดเด่นด้านบน -->
    <div class="row g-2 mb-4 text-center small">
      <div class="col-6 col-md-3">
        <div class="bg-white border border-pink rounded-4 py-2 px-3 shadow-sm text-secondary">
          <i class="bi bi-shield-check text-pink me-1"></i>{{ lang.t('hero_badge1') }}
        </div>
      </div>
      <div class="col-6 col-md-3">
        <div class="bg-white border border-pink rounded-4 py-2 px-3 shadow-sm text-secondary">
          <i class="bi bi-stars text-pink me-1"></i>{{ lang.t('hero_badge2') }}
        </div>
      </div>
      <div class="col-6 col-md-3">
        <div class="bg-white border border-pink rounded-4 py-2 px-3 shadow-sm text-secondary">
          <i class="bi bi-arrow-repeat text-pink me-1"></i>{{ lang.t('hero_badge3') }}
        </div>
      </div>
      <div class="col-6 col-md-3">
        <div class="bg-white border border-pink rounded-4 py-2 px-3 shadow-sm text-secondary">
          <i class="bi bi-heart-pulse text-pink me-1"></i>{{ lang.t('hero_badge4') }}
        </div>
      </div>
    </div>

    <!-- กล่องค้นหาสินค้า + กรองช่วงวัยและหมวดหมู่ -->
    <div class="card border-pink rounded-4 shadow-sm p-3 p-md-4 mb-4 bg-white">
      <div class="mb-3">
        <div class="input-group">
          <span class="input-group-text bg-pink-soft border-pink text-pink rounded-start-pill ps-3">
            <i class="bi bi-search"></i>
          </span>
          <input
            v-model="searchQuery"
            type="text"
            class="form-control border-pink"
            :placeholder="lang.t('search_placeholder')"
          />
          <button
            v-if="searchQuery"
            @click="searchQuery = ''"
            class="btn btn-outline-pink rounded-end-pill px-3"
            type="button"
          >
            <i class="bi bi-x-lg"></i>
          </button>
          <span v-else class="input-group-text bg-white border-pink rounded-end-pill pe-3"></span>
        </div>
      </div>

      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 pb-3 border-bottom border-pink">
        <h6 class="fw-bold mb-0 text-dark">
          <i class="bi bi-emoji-smile-fill text-pink me-2"></i>{{ lang.t('shop_by_age') }}
        </h6>
        <div class="d-flex flex-wrap gap-2">
          <button @click="selectedAge = 'all'" :class="['btn btn-sm rounded-pill px-3', selectedAge === 'all' ? 'btn-pink' : 'btn-outline-pink']">
            {{ lang.t('age_all') }}
          </button>
          <button @click="selectedAge = 'newborn'" :class="['btn btn-sm rounded-pill px-3', selectedAge === 'newborn' ? 'btn-pink' : 'btn-outline-pink']">
            {{ lang.t('age_newborn') }}
          </button>
          <button @click="selectedAge = '0-12'" :class="['btn btn-sm rounded-pill px-3', selectedAge === '0-12' ? 'btn-pink' : 'btn-outline-pink']">
            {{ lang.t('age_0_12') }}
          </button>
          <button @click="selectedAge = 'mom'" :class="['btn btn-sm rounded-pill px-3', selectedAge === 'mom' ? 'btn-pink' : 'btn-outline-pink']">
            {{ lang.t('age_mom') }}
          </button>
        </div>
      </div>

      <div class="d-flex flex-wrap align-items-center gap-2 pt-3">
        <span class="small fw-bold text-secondary me-2">{{ lang.t('category_label') }}</span>
        <button @click="selectedCategory = 'all'" :class="['btn btn-sm rounded-pill px-3', selectedCategory === 'all' ? 'btn-pink' : 'btn-light border']">
          {{ lang.t('cat_all') }}
        </button>
        <button v-for="cat in categories" :key="cat" @click="selectedCategory = cat" :class="['btn btn-sm rounded-pill px-3', selectedCategory === cat ? 'btn-pink' : 'btn-light border']">
          {{ lang.trDynamic(cat) }}
        </button>
      </div>
    </div>

    <!-- หัวข้อรายการสินค้า -->
    <div class="d-flex justify-content-between align-items-center mb-3">
      <h5 class="fw-bold text-dark mb-0">
        <i class="bi bi-bag-heart-fill text-pink me-2"></i>{{ lang.t('featured_title') }}
      </h5>
      <span class="text-muted small">{{ lang.t('found_items', { count: filteredProducts.length }) }}</span>
    </div>

    <!-- การ์ดรายการสินค้า -->
    <div class="row g-4">
      <div v-for="product in filteredProducts" :key="product.id" class="col-12 col-sm-6 col-lg-3">
        <div class="card h-100 border-pink rounded-4 shadow-sm overflow-hidden bg-white">
          <div @click="openDetail(product)" class="position-relative bg-pink-soft" style="height: 210px; cursor: pointer;">
            <img :src="product.image_url" :alt="lang.getProductName(product)" class="w-100 h-100" style="object-fit: cover;" />
            <span class="position-absolute top-0 end-0 m-2 badge rounded-pill bg-white text-pink border border-pink shadow-sm">
              {{ lang.trDynamic(product.age_range) }}
            </span>
          </div>

          <div class="card-body d-flex flex-column">
            <div class="mb-1">
              <span class="badge bg-pink-soft text-pink small">{{ lang.trDynamic(product.category_name) }}</span>
            </div>
            <h6 @click="openDetail(product)" class="card-title fw-bold text-dark mb-1" style="cursor: pointer;">
              {{ lang.getProductName(product) }}
            </h6>
            <p class="card-text text-muted small flex-grow-1" style="display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;">
              {{ lang.getProductDesc(product) }}
            </p>

            <!-- ปุ่มเลือกไซส์ / ขนาด -->
            <div v-if="product.variants && product.variants.length > 0" class="mt-2 pt-2 border-top">
              <small class="text-muted d-block mb-1">{{ lang.t('select_option') }}</small>
              <div class="d-flex flex-wrap gap-1 mb-2">
                <button
                  v-for="v in product.variants"
                  :key="v.id"
                  @click="selectedVariants[product.id] = v"
                  :class="['btn btn-sm rounded-pill py-0 px-2 small', selectedVariants[product.id]?.id === v.id ? 'btn-pink' : 'btn-outline-secondary']"
                  style="font-size: 0.75rem;"
                >
                  {{ lang.trDynamic(v.option_name) }}
                </button>
              </div>
                            <div v-if="selectedVariants[product.id]?.size_detail" class="bg-pink-soft text-dark rounded-3 px-2 py-1 mb-2 border border-pink" style="font-size: 0.72rem; line-height: 1.35;">
                <i class="bi bi-rulers text-pink me-1"></i>{{ lang.trSizeDetail(selectedVariants[product.id].size_detail) }}
              </div>
              <small v-if="selectedVariants[product.id]" class="text-muted d-block mb-2" style="font-size: 0.75rem;">
                {{ selectedVariants[product.id].stock > 0 ? lang.t('in_stock', { stock: selectedVariants[product.id].stock }) : lang.t('out_of_stock') }}
              </small>
            </div>

            <div class="d-flex justify-content-between align-items-center mt-auto pt-2">
              <span class="fs-5 fw-bold text-pink">฿{{ getDisplayPrice(product).toLocaleString() }}</span>
              <button
                @click="handleAddToCart(product, 1)"
                :disabled="!selectedVariants[product.id] || selectedVariants[product.id].stock <= 0"
                class="btn btn-pink btn-sm rounded-pill px-3"
              >
                <i class="bi bi-cart-plus me-1"></i>{{ lang.t('add_to_cart') }}
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Modal ดูรายละเอียดสินค้าและเลือกไซส์/ขนาด -->
    <div v-if="detailProduct" class="position-fixed top-0 start-0 w-100 h-100 bg-dark bg-opacity-50 d-flex align-items-center justify-content-center p-3" style="z-index: 1050;" @click="detailProduct = null">
      <div class="card border-pink rounded-4 shadow-lg bg-white overflow-hidden" style="max-width: 820px; width: 100%;" @click.stop>
        <div class="row g-0">
          <div class="col-md-5 bg-pink-soft d-flex align-items-center justify-content-center">
            <div class="d-flex align-items-center justify-content-center p-3 w-100 h-100" style="min-height: 380px;"><img :src="detailProduct.image_url" class="img-fluid rounded-3" style="max-height: 350px; object-fit: contain; width: auto;" /></div>
          </div>
          <div class="col-md-7 p-4 d-flex flex-column">
            <div class="d-flex justify-content-between align-items-start mb-2">
              <span class="badge bg-pink-soft text-pink border border-pink">{{ lang.trDynamic(detailProduct.category_name) }}</span>
              <button @click="detailProduct = null" class="btn-close"></button>
            </div>
            <h5 class="fw-bold text-dark mb-1">{{ lang.getProductName(detailProduct) }}</h5>
            <small class="text-muted mb-3">{{ lang.trDynamic(detailProduct.age_range) }}</small>
            <p class="small text-secondary mb-3">{{ lang.getProductDesc(detailProduct) }}</p>

            <!-- เลือกไซส์ / ขนาด -->
            <div class="mb-3">
              <label class="small fw-bold text-dark d-block mb-2">{{ lang.t('select_option') }}</label>
              <div class="d-flex flex-wrap gap-2">
                <button
                  v-for="v in detailProduct.variants"
                  :key="v.id"
                  @click="selectedVariants[detailProduct.id] = v; detailQty = 1"
                  :class="['btn btn-sm rounded-pill px-3', selectedVariants[detailProduct.id]?.id === v.id ? 'btn-pink' : 'btn-outline-secondary']"
                >
                  {{ lang.trDynamic(v.option_name) }}
                </button>
              </div>
                            <div v-if="selectedVariants[detailProduct.id]?.size_detail" class="bg-pink-soft border border-pink rounded-3 p-2 mt-2 small">
                <div class="fw-bold text-pink mb-1"><i class="bi bi-rulers me-1"></i>{{ lang.t('size_spec') }}</div>
                <div class="text-dark">{{ lang.trSizeDetail(selectedVariants[detailProduct.id].size_detail) }}</div>
              </div>
              <small v-if="selectedVariants[detailProduct.id]" class="text-muted d-block mt-2">
                {{ selectedVariants[detailProduct.id].stock > 0 ? lang.t('in_stock', { stock: selectedVariants[detailProduct.id].stock }) : lang.t('out_of_stock') }}
              </small>
            </div>

            <!-- เลือกจำนวน -->
            <div class="d-flex align-items-center gap-3 mb-4">
              <div class="input-group input-group-sm" style="width: 115px;">
                <button @click="detailQty = Math.max(1, detailQty - 1)" class="btn btn-outline-pink">-</button>
                <input type="text" class="form-control text-center border-pink fw-bold" :value="detailQty" readonly />
                <button @click="detailQty = Math.min(selectedVariants[detailProduct.id]?.stock || 1, detailQty + 1)" class="btn btn-outline-pink">+</button>
              </div>
              <span class="fs-4 fw-bold text-pink ms-auto">฿{{ (getDisplayPrice(detailProduct) * detailQty).toLocaleString() }}</span>
            </div>

            <button
              @click="handleAddToCart(detailProduct, detailQty); detailProduct = null"
              :disabled="!selectedVariants[detailProduct.id] || selectedVariants[detailProduct.id].stock <= 0"
              class="btn btn-pink w-100 rounded-pill py-2 fw-bold mt-auto"
            >
              <i class="bi bi-cart-plus me-1"></i>{{ lang.t('add_to_cart') }}
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>