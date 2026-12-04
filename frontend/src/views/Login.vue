<template>
  <div class="login-page">
    <div class="login-box">
      <div class="login-left">
        <el-icon size="60" color="#fff"><Camera /></el-icon>
        <h1>镜界摄影器材</h1>
        <p>专业摄影器材在线销售平台</p>
      </div>
      <div class="login-right">
        <h2>欢迎登录</h2>
        <el-tabs v-model="activeTab" class="login-tabs">
          <el-tab-pane label="买家登录" name="buyer">
            <el-form :model="form" @keyup.enter="handleLogin">
              <el-form-item>
                <el-input v-model="form.username" prefix-icon="User" placeholder="用户名" size="large" />
              </el-form-item>
              <el-form-item>
                <el-input v-model="form.password" prefix-icon="Lock" type="password" placeholder="密码" size="large" show-password />
              </el-form-item>
              <el-button type="primary" size="large" style="width:100%" :loading="loading" @click="handleLogin">登 录</el-button>
            </el-form>
          </el-tab-pane>
          <el-tab-pane label="商户登录" name="merchant">
            <el-form :model="form" @keyup.enter="handleLogin">
              <el-form-item>
                <el-input v-model="form.username" prefix-icon="User" placeholder="商户账号" size="large" />
              </el-form-item>
              <el-form-item>
                <el-input v-model="form.password" prefix-icon="Lock" type="password" placeholder="密码" size="large" show-password />
              </el-form-item>
              <el-button type="primary" size="large" style="width:100%" :loading="loading" @click="handleLogin">商户登录</el-button>
            </el-form>
          </el-tab-pane>
          <el-tab-pane label="管理员登录" name="admin">
            <el-form :model="form" @keyup.enter="handleLogin">
              <el-form-item>
                <el-input v-model="form.username" prefix-icon="User" placeholder="管理员账号" size="large" />
              </el-form-item>
              <el-form-item>
                <el-input v-model="form.password" prefix-icon="Lock" type="password" placeholder="密码" size="large" show-password />
              </el-form-item>
              <el-button type="danger" size="large" style="width:100%" :loading="loading" @click="handleLogin">管理员登录</el-button>
            </el-form>
          </el-tab-pane>
        </el-tabs>
        <div class="login-footer">
          <span v-if="activeTab === 'buyer'">
            还没有账号？<el-link type="primary" @click="$router.push('/register')">立即注册</el-link>
          </span>
          <span v-else-if="activeTab === 'merchant'">
            想入驻平台？<el-link type="primary" @click="$router.push('/merchant/register')">商户入驻</el-link>
          </span>
          <span v-else class="tip">测试账号：admin / 123456</span>
        </div>
        <div class="test-accounts">
          <el-divider>测试账号</el-divider>
          <p>买家：buyer / 123456</p>
          <p>商户：merchant / 123456</p>
          <p>管理员：admin / 123456</p>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '../store/user'
import { login } from '../api'
import { ElMessage } from 'element-plus'

const router = useRouter()
const store = useUserStore()
const activeTab = ref('buyer')
const loading = ref(false)
const form = reactive({ username: '', password: '' })

const handleLogin = async () => {
  if (!form.username || !form.password) {
    ElMessage.warning('请输入用户名和密码')
    return
  }
  loading.value = true
  try {
    const res = await login(form)
    store.setUserInfo(res.data)
    ElMessage.success('登录成功')
    if (res.data.role === 0) router.push('/')
    else if (res.data.role === 1) router.push('/merchant')
    else router.push('/admin')
  } catch (e) {
    // error handled by interceptor
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.login-page {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}
.login-box {
  display: flex;
  width: 800px;
  height: 520px;
  background: #fff;
  border-radius: 12px;
  overflow: hidden;
  box-shadow: 0 20px 60px rgba(0,0,0,0.3);
}
.login-left {
  width: 350px;
  background: linear-gradient(135deg, #409EFF 0%, #1d6fd1 100%);
  color: #fff;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 40px;
}
.login-left h1 { font-size: 28px; margin: 16px 0 8px; }
.login-left p { opacity: 0.85; }
.login-right {
  flex: 1;
  padding: 40px;
  display: flex;
  flex-direction: column;
}
.login-right h2 { text-align: center; margin-bottom: 20px; color: #303133; }
.login-tabs { flex: 1; }
.login-footer { text-align: center; margin-top: 12px; }
.test-accounts { margin-top: 12px; text-align: center; color: #909399; font-size: 13px; }
.test-accounts p { margin: 4px 0; }
.tip { color: #909399; font-size: 13px; }
</style>
