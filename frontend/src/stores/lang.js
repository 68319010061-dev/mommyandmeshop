import { defineStore } from 'pinia'
import { ref, computed } from 'vue'

const messages = {
  th: {
    brand: 'Mommy & Me',
    admin_btn: 'หลังบ้าน',
    my_orders: 'คำสั่งซื้อของฉัน',
    cart: 'ตะกร้า',
    login: 'เข้าสู่ระบบ',
    logout: 'ออกจากระบบ',
    cart_title: 'ตะกร้าสินค้าของคุณ',
    cart_empty: 'ยังไม่มีสินค้าในตะกร้า',
    cart_option: 'ตัวเลือก',
    cart_total: 'ยอดรวมทั้งหมด',
    checkout_btn: 'ดำเนินการสั่งซื้อ',
    hero_badge1: 'ผ่านมาตรฐานแม่และเด็ก',
    hero_badge2: 'แท้อย่างดี ปลอดเชื้อ',
    hero_badge3: 'เปลี่ยนไซส์ได้ภายใน 7 วัน',
    hero_badge4: 'ดูแลโดยผู้เชี่ยวชาญ',
    shop_by_age: 'ช้อปตามช่วงวัยของลูกน้อย',
    age_all: 'ทั้งหมด',
    age_newborn: 'แรกเกิด',
    age_0_12: '0-12 เดือน',
    age_mom: 'คุณแม่',
    search_placeholder: 'ค้นหาชื่อสินค้า เช่น ขวดนม, ผ้าอ้อม, ชุดนอน...',
    category_label: 'หมวดหมู่สินค้า:',
    cat_all: 'ทั้งหมด',
    featured_title: 'สินค้าแนะนำสำหรับคุณแม่และลูกน้อย',
    found_items: 'พบ {count} รายการ',
    select_option: 'เลือกแบบ/ขนาด:',
    size_spec: 'รายละเอียดขนาด/สัดส่วน:',
    in_stock: 'คงเหลือ: {stock} ชิ้น',
    out_of_stock: 'สินค้าหมด',
    add_to_cart: 'ใส่ตะกร้า',
    footer_desc: 'ศูนย์รวมของใช้แม่และเด็กคัดสรรพิเศษ ปลอดภัย อ่อนโยน ผ่านมาตรฐานสากลเพื่อลูกน้อยที่คุณรัก',
    footer_service: 'บริการลูกค้า',
    footer_s1: 'รับประกันสินค้าของแท้ 100%',
    footer_s2: 'เปลี่ยนไซส์ได้ภายใน 7 วัน',
    footer_s3: 'จัดส่งด่วนทั่วประเทศทุกวัน',
    footer_contact: 'ติดต่อเรา'
  },
  en: {
    brand: 'Mommy & Me',
    admin_btn: 'Dashboard',
    my_orders: 'My Orders',
    cart: 'Cart',
    login: 'Sign In',
    logout: 'Logout',
    cart_title: 'Your Shopping Cart',
    cart_empty: 'Your cart is empty',
    cart_option: 'Option',
    cart_total: 'Total Amount',
    checkout_btn: 'Proceed to Checkout',
    hero_badge1: 'Mother & Baby Certified',
    hero_badge2: '100% Authentic & Sterile',
    hero_badge3: '7-Day Size Exchange',
    hero_badge4: 'Expert Baby Care',
    shop_by_age: 'Shop by Baby Age',
    age_all: 'All Ages',
    age_newborn: 'Newborn',
    age_0_12: '0-12 Months',
    age_mom: 'For Mom',
    search_placeholder: 'Search products e.g. bottle, diaper, pajama...',
    category_label: 'Categories:',
    cat_all: 'All',
    featured_title: 'Recommended for Mom & Baby',
    found_items: '{count} items found',
    select_option: 'Select Option/Size:',
    size_spec: 'Size Measurements:',
    in_stock: 'In stock: {stock} pcs',
    out_of_stock: 'Out of stock',
    add_to_cart: 'Add to Cart',
    footer_desc: 'Curated essentials for mothers and babies. Safe, gentle, and certified to international standards.',
    footer_service: 'Customer Service',
    footer_s1: '100% Authentic Product Guarantee',
    footer_s2: '7-Day Easy Size Exchange',
    footer_s3: 'Fast Nationwide Daily Shipping',
    footer_contact: 'Contact Us'
  },
  zh: {
    brand: 'Mommy & Me',
    admin_btn: '后台管理',
    my_orders: '我的订单',
    cart: '购物车',
    login: '登录',
    logout: '退出登录',
    cart_title: '您的购物车',
    cart_empty: '购物车暂无商品',
    cart_option: '规格',
    cart_total: '总计金额',
    checkout_btn: '去结算',
    hero_badge1: '母婴安全认证',
    hero_badge2: '正品保障 无菌安全',
    hero_badge3: '7天无忧换尺码',
    hero_badge4: '专业母婴护理顾问',
    shop_by_age: '按宝宝月龄选购',
    age_all: '全部',
    age_newborn: '新生儿',
    age_0_12: '0-12个月',
    age_mom: '孕产妈妈',
    search_placeholder: '搜索商品名称，例如：奶瓶、纸尿裤、睡衣...',
    category_label: '商品分类:',
    cat_all: '全部商品',
    featured_title: '母婴精选推荐',
    found_items: '共找到 {count} 件商品',
    select_option: '选择款式/尺码:',
    size_spec: '尺码规格说明:',
    in_stock: '库存: {stock} 件',
    out_of_stock: '暂时缺货',
    add_to_cart: '加入购物车',
    footer_desc: '精选母婴用品中心，安全温和，通过国际标准认证，呵护您和宝宝的每一天。',
    footer_service: '客户服务',
    footer_s1: '100% 正品保证',
    footer_s2: '收货7天内可更换尺码',
    footer_s3: '全国每日极速发货',
    footer_contact: '联系我们'
  }
}

const dynamicMap = {
  // หมวดหมู่ & ช่วงวัย
  'ขวดนมและอุปกรณ์ทานอาหาร': { en: 'Feeding & Bottles', zh: '奶瓶与喂养用品' },
  'ผ้าอ้อมและสุขอนามัย': { en: 'Diapers & Hygiene', zh: '纸尿裤与洗护卫生' },
  'เสื้อผ้าเด็กอ่อน': { en: 'Baby Apparel', zh: '婴儿服饰' },
  'ผลิตภัณฑ์สำหรับคุณแม่': { en: 'Maternity Care', zh: '孕产妈妈专区' },
  'แรกเกิด - 6 เดือน': { en: 'Newborn - 6 Mos', zh: '新生儿 - 6个月' },
  '0-9 เดือน': { en: '0-9 Months', zh: '0-9个月' },
  '0-12 เดือน': { en: '0-12 Months', zh: '0-12个月' },
  '6-12 เดือน': { en: '6-12 Months', zh: '6-12个月' },
  'คุณแม่ให้นมบุตร': { en: 'Nursing Mom', zh: '哺乳期妈妈' },
  'ทุกช่วงวัย': { en: 'All Ages', zh: '全阶段适用' },

  // ตัวเลือกสินค้า (Variants)
    'ไซส์ S': { en: 'Size S', zh: 'S码' },
  'ไซส์ M': { en: 'Size M', zh: 'M码' },
  'ไซส์ L': { en: 'Size L', zh: 'L码' },
  'ไซส์ XL': { en: 'Size XL', zh: 'XL码' },
  'ไซส์ XXL': { en: 'Size XXL', zh: 'XXL码' },
  'ไซส์ NB': { en: 'Size NB', zh: 'NB新生儿码' },
  'สีชมพู': { en: 'Pink', zh: '粉色' },
  'สีฟ้า': { en: 'Blue', zh: '蓝色' },
  'สีขาว': { en: 'White', zh: '白色' },
  'สีครีม': { en: 'Cream', zh: '米白色' },
  'ขนาดเล็ก': { en: 'Small Size', zh: '小号' },
  'ขนาดกลาง': { en: 'Medium Size', zh: '中号' },
  'ขนาดใหญ่': { en: 'Large Size', zh: '大号' },
  'ขนาดมาตรฐาน': { en: 'Standard Size', zh: '标准款' },
  'ขนาด 5 ออนซ์': { en: '5 oz (150 ml)', zh: '5盎司 (150ml)' },
  'ขนาด 8 ออนซ์': { en: '8 oz (240 ml)', zh: '8盎司 (240ml)' },
  '0-3 เดือน (โทนพาสเทล)': { en: '0-3 Mos (Pastel)', zh: '0-3个月 (粉彩色)' },
  '3-6 เดือน (โทนพาสเทล)': { en: '3-6 Mos (Pastel)', zh: '3-6个月 (粉彩色)' },
  'ไซส์ NB (60 ชิ้น)': { en: 'Size NB (60 pcs)', zh: 'NB码 (60片)' },
  'ไซส์ S (56 ชิ้น)': { en: 'Size S (56 pcs)', zh: 'S码 (56片)' },
  'กรวย 24 มม.': { en: '24mm Shield', zh: '24mm护罩' },
  'กรวย 27 มม.': { en: '27mm Shield', zh: '27mm护罩' },
  'สีขาวมินิมอล': { en: 'Minimal White', zh: '简约白' },
  'สีชมพูพาสเทล': { en: 'Pastel Pink', zh: '柔粉色' },
  'ชุดสีชมพูพีช': { en: 'Peach Pink Set', zh: '蜜桃粉套装' },
  'ชุดสีครีมลาเต้': { en: 'Cream Latte Set', zh: '奶油拿铁套装' },
  'ขนาด 5 ออนซ์ (30 ถุง)': { en: '5 oz (30 bags)', zh: '5盎司 (30片)' },
  'ขนาด 8 ออนซ์ (30 ถุง)': { en: '8 oz (30 bags)', zh: '8盎司 (30片)' },
  'สูตรไม่มีน้ำหอม (12 ห่อ)': { en: 'Fragrance-Free (12 packs)', zh: '无香型 (12包)' },
  'สูตรออร์แกนิกคาโมมายล์ (12 ห่อ)': { en: 'Organic Chamomile (12 packs)', zh: '有机洋甘菊 (12包)' },
  'ขวดปั๊ม 400 มล.': { en: 'Pump Bottle 400ml', zh: '按压瓶 400ml' },
  'ถุงเติม 350 มล.': { en: 'Refill Pack 350ml', zh: '补充装 350ml' },
  'ลายหมีน้อยพาสเทล': { en: 'Pastel Bear', zh: '粉彩小熊款' },
  'ลายกระต่ายชมพู': { en: 'Pink Bunny', zh: '粉红小兔款' },
  'ลายดอกไม้ชมพู (2 ผืน)': { en: 'Pink Floral (2 pcs)', zh: '粉色碎花 (2条)' },
  'ลายดาวพาสเทล (2 ผืน)': { en: 'Pastel Stars (2 pcs)', zh: '粉彩星星 (2条)' },
  'เซ็ต 3 ชิ้น สีชมพูอ่อน': { en: '3-Pc Set Soft Pink', zh: '3件套 柔粉色' },
  'เซ็ต 3 ชิ้น สีขาวครีม': { en: '3-Pc Set Cream White', zh: '3件套 奶白色' },
  'ไซส์ 6-12 เดือน': { en: 'Size 6-12 Mos', zh: '6-12个月尺码' },
  'ไซส์ 1-2 ปี': { en: 'Size 1-2 Yrs', zh: '1-2岁尺码' },
  'สีชมพูอ่อนพาสเทล': { en: 'Soft Pastel Pink', zh: '浅柔粉色' },
  'สีเทาอ่อนมินิมอล': { en: 'Minimal Light Grey', zh: '简约浅灰色' },
  'หลอดขนาด 100 กรัม': { en: '100g Tube', zh: '100克支装' },
  'กระปุกขนาด 200 กรัม': { en: '200g Jar', zh: '200克罐装' },
  'สีเบจครีม': { en: 'Cream Beige', zh: '奶油米色' }
}

export const useLangStore = defineStore('lang', () => {
  const current = ref(localStorage.getItem('mommy_lang') || 'th')

  const setLang = (code) => {
    current.value = code
    localStorage.setItem('mommy_lang', code)
  }

  const t = computed(() => (key, params = {}) => {
    let text = messages[current.value]?.[key] || messages.th[key] || key
    for (const [k, v] of Object.entries(params)) {
      text = text.replace(`{${k}}`, v)
    }
    return text
  })

  const trDynamic = computed(() => (text) => {
    if (!text || current.value === 'th') return text
    return dynamicMap[text]?.[current.value] || text
  })

  // ดึงชื่อและรายละเอียดสินค้าตามภาษาที่เลือก
  const getProductName = computed(() => (product) => {
    if (!product) return ''
    if (current.value === 'en' && product.name_en) return product.name_en
    if (current.value === 'zh' && product.name_zh) return product.name_zh
    return product.name
  })

  const getProductDesc = computed(() => (product) => {
    if (!product) return ''
    if (current.value === 'en' && product.description_en) return product.description_en
    if (current.value === 'zh' && product.description_zh) return product.description_zh
    return product.description
  })

    const trSizeDetail = computed(() => (text) => {
    if (!text) return ''
    if (current.value === 'en') {
      return text
        .replace(/รอบเอวคุณแม่/g, 'Mom Waist')
        .replace(/รอบเอว/g, 'Waist')
        .replace(/ความยาวกางเกง/g, 'Pants Length')
        .replace(/ความยาวชุด/g, 'Length')
        .replace(/ความยาวแผ่น/g, 'Pad Length')
        .replace(/ความยาว/g, 'Length')
        .replace(/รอบอก/g, 'Chest')
        .replace(/น้ำหนักแนะนำ/g, 'Rec. Weight')
        .replace(/น้ำหนักแรกเกิด/g, 'Newborn')
        .replace(/น้ำหนัก/g, 'Weight')
        .replace(/ขนาดผืนผ้า/g, 'Dimensions')
        .replace(/ขนาดเบาะกางออก/g, 'Unfolded')
        .replace(/พับเก็บ/g, 'Folded')
        .replace(/ความกว้างฐานนั่ง/g, 'Seat Width')
        .replace(/ซม\./g, 'cm')
        .replace(/นิ้ว/g, 'in')
        .replace(/กก\./g, 'kg')
    }
    if (current.value === 'zh') {
      return text
        .replace(/รอบเอวคุณแม่/g, '妈妈腰围')
        .replace(/รอบเอว/g, '腰围')
        .replace(/ความยาวกางเกง/g, '裤长')
        .replace(/ความยาวชุด/g, '衣长')
        .replace(/ความยาวแผ่น/g, '尿裤长度')
        .replace(/ความยาว/g, '长度')
        .replace(/รอบอก/g, '胸围')
        .replace(/น้ำหนักแนะนำ/g, '建议体重')
        .replace(/น้ำหนักแรกเกิด/g, '新生儿')
        .replace(/น้ำหนัก/g, '适用体重')
        .replace(/ขนาดผืนผ้า/g, '展开尺寸')
        .replace(/ขนาดเบาะกางออก/g, '展开尺寸')
        .replace(/พับเก็บ/g, '折叠尺寸')
        .replace(/ความกว้างฐานนั่ง/g, '凳面宽度')
        .replace(/ซม\./g, '厘米')
        .replace(/นิ้ว/g, '英寸')
        .replace(/กก\./g, '公斤')
    }
    return text
  })

  return { current, setLang, t, trDynamic, trSizeDetail, getProductName, getProductDesc }
})