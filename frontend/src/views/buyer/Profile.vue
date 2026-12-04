<template>
  <div class="profile-page">
    <h2>个人信息</h2>
    <el-card style="max-width:600px">
      <el-form :model="form" label-width="80px">
        <el-form-item label="头像">
          <el-avatar :size="80" :src="form.avatar">{{ form.nickname?.[0] }}</el-avatar>
        </el-form-item>
        <el-form-item label="用户名">
          <el-input v-model="form.username" disabled />
        </el-form-item>
        <el-form-item label="昵称">
          <el-input v-model="form.nickname" />
        </el-form-item>
        <el-form-item label="邮箱">
          <el-input v-model="form.email" />
        </el-form-item>
        <el-form-item label="手机号">
          <el-input v-model="form.phone" />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="save">保存修改</el-button>
          <el-button @click="showPwd = true">修改密码</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-dialog v-model="showPwd" title="修改密码" width="420px">
      <el-form :model="pwdForm" label-width="80px">
        <el-form-item label="原密码"><el-input v-model="pwdForm.oldPassword" type="password" show-password /></el-form-item>
        <el-form-item label="新密码"><el-input v-model="pwdForm.newPassword" type="password" show-password /></el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="showPwd = false">取消</el-button>
        <el-button type="primary" @click="changePwd">确认</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { getProfile, updateProfile, changePassword } from '../../api'
import { ElMessage } from 'element-plus'

const form = ref({})
const showPwd = ref(false)
const pwdForm = reactive({ oldPassword: '', newPassword: '' })

const load = async () => {
  const res = await getProfile()
  form.value = res.data
}

const save = async () => {
  await updateProfile(form.value)
  ElMessage.success('保存成功')
  load()
}

const changePwd = async () => {
  if (!pwdForm.oldPassword || !pwdForm.newPassword) { ElMessage.warning('请填写完整'); return }
  await changePassword(pwdForm)
  ElMessage.success('密码修改成功')
  showPwd.value = false
  pwdForm.oldPassword = ''
  pwdForm.newPassword = ''
}

onMounted(load)
</script>
