import { defineStore } from 'pinia'
import { ref, computed } from 'vue'

export const useCartStore = defineStore('cart', () => {
  let initialItems = []
  try {
    const saved = JSON.parse(localStorage.getItem('mommy_cart') || '[]')
    if (Array.isArray(saved)) {
      initialItems = saved.filter(i => i && i.variant_id && i.quantity > 0)
    }
  } catch (e) {
    localStorage.removeItem('mommy_cart')
  }

  const items = ref(initialItems)

  const save = () => {
    try {
      localStorage.setItem('mommy_cart', JSON.stringify(items.value))
    } catch (e) {
      // กรณีรูปภาพใหญ่เกินโควต้า localStorage ให้ตัดรูปออกเฉพาะตอนบันทึก
      const lightItems = items.value.map(i => ({ ...i, image_url: '' }))
      localStorage.setItem('mommy_cart', JSON.stringify(lightItems))
    }
  }

  const totalItems = computed(() => items.value.reduce((sum, item) => sum + Number(item.quantity || 0), 0))
  const totalPrice = computed(() => items.value.reduce((sum, item) => sum + (Number(item.price || 0) * Number(item.quantity || 0)), 0))

  const addItem = (product, variant) => {
    if (!product || !variant) return false
    const existing = items.value.find(i => i.variant_id === variant.id)
    if (existing) {
      if (existing.quantity < Number(variant.stock)) {
        existing.quantity += 1
      } else {
        alert(`สินค้า "${product.name}" (${variant.option_name}) มีในสต็อกสูงสุด ${variant.stock} ชิ้น`)
        return false
      }
    } else {
      items.value.push({
        product_id: product.id,
        variant_id: variant.id,
        name: product.name,
        name_en: product.name_en || product.name,
        name_zh: product.name_zh || product.name,
        option_name: variant.option_name,
        price: Number(variant.price || product.base_price || 0),
        image_url: product.image_url || '',
        stock: Number(variant.stock || 0),
        quantity: 1
      })
    }
    save()
    return true
  }

  const updateQty = (variantId, delta) => {
    const idx = items.value.findIndex(i => i.variant_id === variantId)
    if (idx === -1) return
    const item = items.value[idx]
    const nextQty = item.quantity + delta
    if (nextQty <= 0) {
      items.value.splice(idx, 1)
    } else if (!item.stock || nextQty <= item.stock) {
      item.quantity = nextQty
    }
    save()
  }

  const removeItem = (variantId) => {
    items.value = items.value.filter(i => i.variant_id !== variantId)
    save()
  }

  const clearCart = () => {
    items.value = []
    localStorage.removeItem('mommy_cart')
  }

  return { items, totalItems, totalPrice, addItem, updateQty, removeItem, clearCart }
})