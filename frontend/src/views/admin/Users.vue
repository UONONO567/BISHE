<template>
  <div>
    <div class="page-header">
      <h2>用户管理</h2>
      <el-input v-model="keyword" placeholder="搜索用户名/昵称/手机" style="width:250px" clearable @keyup.enter="load">
        <template #append><el-button @click="load"><el-icon><Search /></el-icon></el-button></template>
      </el-input>
    </div>
    <el-table :data="list" style="width:100%" v-loading="loading">
      <el-table-column label="ID" prop="id" width="80" />
      <el-table-column label="用户名" prop="username" width="120" />
      <el-table-column label="昵称" prop="nickname" width="120" />
      <el-table-column label="手机" prop="phone" width="140" />
      <el-table-column label="邮箱" prop="email" />
      <el-table-column label="状态" width="100">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'danger'">{{ row.status === 1 ? '正常' : '已封禁' }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="注册时间" width="170" prop="createTime" />
      <el-table-column label="操作" width="180">
        <template #default="{ row }">
          <el-button link type="primary" @click="resetPwd(row.id)">重置密码</el-button>
          <el-button link :type="row.status === 1 ? 'danger' : 'success'" @click="toggleStatus(row)">
            {{ row.status === 1 ? '封禁' : '解封' }}
          </el-button>
        </template>
      </el-table-column>
    </el-table>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getUsers, resetPassword, updateUserStatus } from '../../api'
import { ElMessage, ElMessageBox } from 'element-plus'

const list = ref([])
const keyword = ref('')
const loading = ref(false)

const load = async () => {
  loading.value = true
  try {
    const res = await getUsers({ keyword: keyword.value })
    list.value = res.data
  } finally { loading.value = false }
}

const resetPwd = async (id) => {
  await ElMessageBox.confirm('确定将密码重置为123456？', '提示', { type: 'warning' })
  await resetPassword(id)
  ElMessage.success('密码已重置为123456')
}

const toggleStatus = async (row) => {
  const newStatus = row.status === 1 ? 0 : 1
  await ElMessageBox.confirm(newStatus === 0 ? '确定封禁该用户？' : '确定解封该用户？', '提示', { type: 'warning' })
  await updateUserStatus(row.id, { status: newStatus })
  ElMessage.success('操作成功')
  load()
}

onMounted(load)
</script>

<style scoped>
.page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
</style>
