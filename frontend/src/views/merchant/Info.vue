<template>
  <div>
    <h2>店铺设置</h2>
    <el-card style="max-width:600px">
      <el-form :model="form" label-width="90px">
        <el-form-item label="店铺名称"><el-input v-model="form.shopName" /></el-form-item>
        <el-form-item label="店铺简介"><el-input v-model="form.shopDesc" type="textarea" :rows="4" /></el-form-item>
        <el-form-item label="联系人"><el-input v-model="form.nickname" /></el-form-item>
        <el-form-item label="联系电话"><el-input v-model="form.phone" /></el-form-item>
        <el-form-item>
          <el-button type="primary" @click="save">保存</el-button>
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
import { getMerchantInfo, updateMerchantInfo, changeMerchantPassword } from '../../api'
import { ElMessage } from 'element-plus'

const form = ref({})
const showPwd = ref(false)
const pwdForm = reactive({ oldPassword: '', newPassword: '' })

const load = async () => {
  const res = await getMerchantInfo()
  form.value = { ...res.data.user, ...res.data.merchant }
}

const save = async () => {
  await updateMerchantInfo(form.value)
  ElMessage.success('保存成功')
}

const changePwd = async () => {
  if (!pwdForm.oldPassword || !pwdForm.newPassword) { ElMessage.warning('请填写完整'); return }
  await changeMerchantPassword(pwdForm)
  ElMessage.success('密码修改成功')
  showPwd.value = false
}

onMounted(load)
</script>
