import { createRouter, createWebHistory } from 'vue-router'
import HomeView from '../views/HomeView.vue'
import LoginView from '../views/LoginView.vue'
import RegisterView from '../views/RegisterView.vue'
import CheckoutView from '../views/CheckoutView.vue'
import MyOrdersView from '../views/MyOrdersView.vue'
import AdminDashboardView from '../views/AdminDashboardView.vue'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/', name: 'home', component: HomeView },
    { path: '/login', name: 'login', component: LoginView },
    { path: '/register', name: 'register', component: RegisterView },
    { path: '/checkout', name: 'checkout', component: CheckoutView },
    { path: '/my-orders', name: 'my-orders', component: MyOrdersView },
    { path: '/admin', name: 'admin', component: AdminDashboardView }
  ]
})

export default router