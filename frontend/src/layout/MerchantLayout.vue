<template>
  <el-container class="merchant-layout">
    <el-aside width="220px" class="aside">
      <div class="logo">
        <el-icon size="24"><Shop /></el-icon>
        <span>商户管理后台</span>
      </div>
      <el-menu :default-active="route.path" router background-color="#304156" text-color="#bfcbd9" active-text-color="#409EFF">
        <el-menu-item index="/merchant/dashboard"><el-icon><DataAnalysis /></el-icon><span>数据概览</span></el-menu-item>
        <el-menu-item index="/merchant/products"><el-icon><Goods /></el-icon><span>商品管理</span></el-menu-item>
        <el-menu-item index="/merchant/orders"><el-icon><List /></el-icon><span>订单管理</span></el-menu-item>
        <el-menu-item index="/merchant/returns"><el-icon><RefreshLeft /></el-icon><span>退货处理</span></el-menu-item>
        <el-menu-item index="/merchant/reviews"><el-icon><ChatDotRound /></el-icon><span>评价管理</span></el-menu-item>
        <el-menu-item index="/merchant/info"><el-icon><Setting /></el-icon><span>店铺设置</span></el-menu-item>
      </el-menu>
    </el-aside>
    <el-container>
      <el-header class="header">
        <span class="title">镜界摄影器材 - 商户中心</span>
        <el-dropdown @command="handleCommand">
          <span class="user-info">
            <el-avatar :size="30">{{ store.nickname?.[0] }}</el-avatar>
            <span>{{ store.nickname }}</span>
          </span>
          <template #dropdown>
            <el-dropdown-menu>
              <el-dropdown-item command="info">店铺设置</el-dropdown-item>
              <el-dropdown-item command="home">返回前台</el-dropdown-item>
              <el-dropdown-item divided command="logout">退出登录</el-dropdown-item>
            </el-dropdown-menu>
          </template>
        </el-dropdown>
      </el-header>
      <el-main class="main"><router-view /></el-main>
    </el-container>
  </el-container>
</template>

<script setup>
import { useRoute, useRouter } from 'vue-router'
import { useUserStore } from '../store/user'
import { ElMessageBox } from 'element-plus'

const route = useRoute()
const router = useRouter()
const store = useUserStore()

const handleCommand = (cmd) => {
  if (cmd === 'logout') {
    ElMessageBox.confirm('确定退出登录？', '提示', { type: 'warning' }).then(() => {
      store.logout()
      router.push('/login')
    }).catch(() => {})
  } else if (cmd === 'home') {
    router.push('/')
  } else {
    router.push('/merchant/' + cmd)
  }
}
</script>

<style scoped>
.merchant-layout { height: 100vh; }
.aside { background: #304156; overflow-y: auto; }
.logo {
  height: 60px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  color: #fff;
  font-size: 16px;
  font-weight: bold;
  border-bottom: 1px solid #1f2d3d;
}
.header {
  background: #fff;
  border-bottom: 1px solid #e4e7ed;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 20px;
}
.title { font-size: 16px; font-weight: bold; }
.user-info { display: flex; align-items: center; gap: 8px; cursor: pointer; }
.main { background: #f0f2f5; padding: 20px; }
</style>
