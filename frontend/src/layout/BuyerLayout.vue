<template>
  <el-container class="buyer-layout">
    <el-header class="header">
      <div class="header-inner">
        <div class="logo" @click="$router.push('/')">
          <el-icon size="28" color="#409EFF"><Camera /></el-icon>
          <span>镜界摄影器材</span>
        </div>
        <el-menu mode="horizontal" :default-active="activeMenu" router class="nav-menu" :ellipsis="false">
          <el-menu-item index="/">首页</el-menu-item>
          <el-menu-item index="/products">全部商品</el-menu-item>
        </el-menu>
        <div class="header-right">
          <el-input v-model="searchKey" placeholder="搜索相机、镜头..." style="width: 220px" @keyup.enter="doSearch">
            <template #append><el-button @click="doSearch"><el-icon><Search /></el-icon></el-button></template>
          </el-input>
          <el-badge :value="cartCount" :hidden="cartCount === 0" class="cart-icon">
            <el-button text @click="goCart"><el-icon size="22"><ShoppingCart /></el-icon></el-button>
          </el-badge>
          <template v-if="store.token && store.role === 0">
            <el-dropdown @command="handleCommand">
              <span class="user-info">
                <el-avatar :size="32" :src="store.avatar">{{ store.nickname?.[0] }}</el-avatar>
                <span>{{ store.nickname }}</span>
              </span>
              <template #dropdown>
                <el-dropdown-menu>
                  <el-dropdown-item command="profile">个人中心</el-dropdown-item>
                  <el-dropdown-item command="orders">我的订单</el-dropdown-item>
                  <el-dropdown-item command="addresses">收货地址</el-dropdown-item>
                  <el-dropdown-item command="messages">留言反馈</el-dropdown-item>
                  <el-dropdown-item divided command="logout">退出登录</el-dropdown-item>
                </el-dropdown-menu>
              </template>
            </el-dropdown>
          </template>
          <template v-else>
            <el-button type="primary" text @click="$router.push('/login')">登录</el-button>
            <el-button type="primary" @click="$router.push('/register')">注册</el-button>
          </template>
        </div>
      </div>
    </el-header>
    <el-main class="main">
      <router-view />
    </el-main>
    <el-footer class="footer">
      <p>镜界摄影器材销售网站 &copy; {{ new Date().getFullYear() }} | 基于 Spring Boot + Vue 开发</p>
    </el-footer>
  </el-container>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useUserStore } from '../store/user'
import { getCart } from '../api'
import { ElMessageBox } from 'element-plus'

const router = useRouter()
const route = useRoute()
const store = useUserStore()
const searchKey = ref('')
const cartCount = ref(0)

const activeMenu = computed(() => route.path)

const doSearch = () => {
  router.push({ path: '/products', query: { keyword: searchKey.value } })
}

const goCart = () => {
  if (!store.token) router.push('/login')
  else router.push('/cart')
}

const handleCommand = (cmd) => {
  if (cmd === 'logout') {
    ElMessageBox.confirm('确定退出登录？', '提示', { type: 'warning' }).then(() => {
      store.logout()
      router.push('/login')
    }).catch(() => {})
  } else {
    router.push('/' + cmd)
  }
}

const loadCartCount = async () => {
  if (store.token && store.role === 0) {
    try {
      const res = await getCart()
      cartCount.value = res.data.length
    } catch (e) {}
  }
}

onMounted(loadCartCount)
</script>

<style scoped>
.buyer-layout { min-height: 100vh; }
.header {
  background: #fff;
  border-bottom: 1px solid #e4e7ed;
  padding: 0;
  height: 64px;
  position: sticky;
  top: 0;
  z-index: 100;
}
.header-inner {
  max-width: 1600px;
  margin: 0 auto;
  padding: 0 20px;
  display: flex;
  align-items: center;
  height: 100%;
  gap: 20px;
}
.logo {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 20px;
  font-weight: bold;
  color: #303133;
  cursor: pointer;
  white-space: nowrap;
}
.nav-menu { flex: 1; border-bottom: none; }
.header-right { display: flex; align-items: center; gap: 12px; }
.user-info { display: flex; align-items: center; gap: 8px; cursor: pointer; }
.main { max-width: 1600px; margin: 0 auto; width: 100%; padding: 20px; min-height: calc(100vh - 64px - 60px); }
.footer {
  background: #2c3e50;
  color: #999;
  text-align: center;
  line-height: 60px;
  height: 60px;
}
</style>
