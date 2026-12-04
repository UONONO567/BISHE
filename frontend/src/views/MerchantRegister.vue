<template>
  <div class="register-page">
    <div class="register-box">
      <h2>商户入驻</h2>
      <el-form :model="form" label-width="90px">
        <el-form-item label="登录账号">
          <el-input v-model="form.username" placeholder="请输入登录账号" />
        </el-form-item>
        <el-form-item label="登录密码">
          <el-input v-model="form.password" type="password" placeholder="请输入密码" show-password />
        </el-form-item>
        <el-form-item label="店铺名称">
          <el-input v-model="form.shopName" placeholder="请输入店铺名称" />
        </el-form-item>
        <el-form-item label="店铺简介">
          <el-input v-model="form.shopDesc" type="textarea" :rows="3" placeholder="请输入店铺简介" />
        </el-form-item>
        <el-form-item label="联系人">
          <el-input v-model="form.nickname" placeholder="请输入联系人姓名" />
        </el-form-item>
        <el-form-item label="联系电话">
          <el-input v-model="form.phone" placeholder="请输入联系电话" />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="handleRegister" style="width:100%">提交申请</el-button>
        </el-form-item>
      </el-form>
      <div class="footer">
        已有商户账号？<el-link type="primary" @click="$router.push('/login')">去登录</el-link>
      </div>
    </div>
  </div>
</template>

<script setup>
import { reactive } from 'vue'
import { useRouter } from 'vue-router'
import { merchantRegister } from '../api'
import { ElMessage } from 'element-plus'

const router = useRouter()
const form = reactive({ username: '', password: '', shopName: '', shopDesc: '', nickname: '', phone: '' })

const handleRegister = async () => {
  if (!form.username || !form.password || !form.shopName) {
    ElMessage.warning('请填写必填项')
    return
  }
  try {
    await merchantRegister(form)
    ElMessage.success('入驻申请已提交，请等待管理员审核')
    router.push('/login')
  } catch (e) {}
}
</script>

<style scoped>
.register-page {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}
.register-box {
  width: 460px;
  background: #fff;
  border-radius: 12px;
  padding: 40px;
  box-shadow: 0 20px 60px rgba(0,0,0,0.3);
}
.register-box h2 { text-align: center; margin-bottom: 24px; }
.footer { text-align: center; margin-top: 12px; }
</style>
