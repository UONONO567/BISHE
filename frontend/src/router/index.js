import { createRouter, createWebHistory, createWebHashHistory } from 'vue-router'
import { useUserStore } from '../store/user'
import { DEMO } from '../demo'

const routes = [
  { path: '/login', name: 'Login', component: () => import('../views/Login.vue') },
  { path: '/register', name: 'Register', component: () => import('../views/Register.vue') },
  { path: '/merchant/register', name: 'MerchantRegister', component: () => import('../views/MerchantRegister.vue') },
  {
    path: '/',
    component: () => import('../layout/BuyerLayout.vue'),
    children: [
      { path: '', name: 'Home', component: () => import('../views/buyer/Home.vue') },
      { path: 'products', name: 'ProductList', component: () => import('../views/buyer/ProductList.vue') },
      { path: 'product/:id', name: 'ProductDetail', component: () => import('../views/buyer/ProductDetail.vue') },
      { path: 'cart', name: 'Cart', component: () => import('../views/buyer/Cart.vue'), meta: { role: 0 } },
      { path: 'orders', name: 'Orders', component: () => import('../views/buyer/Orders.vue'), meta: { role: 0 } },
      { path: 'order/:id', name: 'OrderDetail', component: () => import('../views/buyer/OrderDetail.vue'), meta: { role: 0 } },
      { path: 'profile', name: 'Profile', component: () => import('../views/buyer/Profile.vue'), meta: { role: 0 } },
      { path: 'addresses', name: 'Addresses', component: () => import('../views/buyer/Addresses.vue'), meta: { role: 0 } },
      { path: 'messages', name: 'Messages', component: () => import('../views/buyer/Messages.vue'), meta: { role: 0 } }
    ]
  },
  {
    path: '/merchant',
    component: () => import('../layout/MerchantLayout.vue'),
    meta: { role: 1 },
    children: [
      { path: '', redirect: '/merchant/dashboard' },
      { path: 'dashboard', name: 'MerchantDashboard', component: () => import('../views/merchant/Dashboard.vue') },
      { path: 'products', name: 'MerchantProducts', component: () => import('../views/merchant/Products.vue') },
      { path: 'orders', name: 'MerchantOrders', component: () => import('../views/merchant/Orders.vue') },
      { path: 'returns', name: 'MerchantReturns', component: () => import('../views/merchant/Returns.vue') },
      { path: 'reviews', name: 'MerchantReviews', component: () => import('../views/merchant/Reviews.vue') },
      { path: 'info', name: 'MerchantInfo', component: () => import('../views/merchant/Info.vue') }
    ]
  },
  {
    path: '/admin',
    component: () => import('../layout/AdminLayout.vue'),
    meta: { role: 2 },
    children: [
      { path: '', redirect: '/admin/users' },
      { path: 'users', name: 'AdminUsers', component: () => import('../views/admin/Users.vue') },
      { path: 'merchants', name: 'AdminMerchants', component: () => import('../views/admin/Merchants.vue') },
      { path: 'categories', name: 'AdminCategories', component: () => import('../views/admin/Categories.vue') },
      { path: 'messages', name: 'AdminMessages', component: () => import('../views/admin/Messages.vue') },
      { path: 'carousels', name: 'AdminCarousels', component: () => import('../views/admin/Carousels.vue') },
      { path: 'announcements', name: 'AdminAnnouncements', component: () => import('../views/admin/Announcements.vue') },
      { path: 'products', name: 'AdminProducts', component: () => import('../views/admin/Products.vue') }
    ]
  }
]

const router = createRouter({
  history: DEMO ? createWebHashHistory() : createWebHistory(),
  routes
})

router.beforeEach((to, from, next) => {
  const store = useUserStore()
  if (to.meta.role !== undefined) {
    if (!store.token) {
      next('/login')
    } else if (store.role !== to.meta.role) {
      if (store.role === 0) next('/')
      else if (store.role === 1) next('/merchant')
      else if (store.role === 2) next('/admin')
    } else {
      next()
    }
  } else {
    next()
  }
})

export default router
