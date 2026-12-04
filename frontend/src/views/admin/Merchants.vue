<template>
  <div>
    <h2>商户管理</h2>
    <el-radio-group v-model="auditStatus" @change="load" style="margin-bottom:16px">
      <el-radio-button :value="null">全部</el-radio-button>
      <el-radio-button :value="0">待审核</el-radio-button>
      <el-radio-button :value="1">已通过</el-radio-button>
      <el-radio-button :value="2">已拒绝</el-radio-button>
    </el-radio-group>
    <el-table :data="list" style="width:100%" v-loading="loading">
      <el-table-column label="ID" prop="merchant.id" width="60" />
      <el-table-column label="店铺名称" prop="merchant.shopName" width="150" />
      <el-table-column label="账号" prop="user.username" width="100" />
      <el-table-column label="联系人" prop="user.nickname" width="100" />
      <el-table-column label="电话" prop="user.phone" width="130" />
      <el-table-column label="店铺简介" prop="merchant.shopDesc" min-width="200" />
      <el-table-column label="审核状态" width="100">
        <template #default="{ row }">
          <el-tag v-if="row.merchant.auditStatus === 0" type="warning">待审核</el-tag>
          <el-tag v-else-if="row.merchant.auditStatus === 1" type="success">已通过</el-tag>
          <el-tag v-else type="danger">已拒绝</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="账号状态" width="90">
        <template #default="{ row }">
          <el-tag :type="row.user.status === 1 ? 'success' : 'danger'">{{ row.user.status === 1 ? '正常' : '封禁' }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="220">
        <template #default="{ row }">
          <template v-if="row.merchant.auditStatus === 0">
            <el-button link type="success" @click="audit(row.merchant.id, 1)">通过</el-button>
            <el-button link type="danger" @click="audit(row.merchant.id, 2)">拒绝</el-button>
          </template>
          <el-button link :type="row.user.status === 1 ? 'danger' : 'success'" @click="toggleStatus(row)">
            {{ row.user.status === 1 ? '封禁' : '解封' }}
          </el-button>
          <el-button link type="danger" @click="remove(row.merchant.id)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getMerchants, auditMerchant, updateMerchantStatus, deleteMerchant } from '../../api'
import { ElMessage, ElMessageBox } from 'element-plus'

const list = ref([])
const auditStatus = ref(null)
const loading = ref(false)

const load = async () => {
  loading.value = true
  try {
    const params = auditStatus.value !== null ? { auditStatus: auditStatus.value } : {}
    const res = await getMerchants(params)
    list.value = res.data
  } finally { loading.value = false }
}

const audit = async (id, status) => {
  await ElMessageBox.confirm(status === 1 ? '确定通过该商户入驻申请？' : '确定拒绝该商户入驻申请？', '提示', { type: 'warning' })
  await auditMerchant(id, { auditStatus: status })
  ElMessage.success('操作成功')
  load()
}

const toggleStatus = async (row) => {
  const newStatus = row.user.status === 1 ? 0 : 1
  await ElMessageBox.confirm(newStatus === 0 ? '确定封禁该商户？' : '确定解封该商户？', '提示', { type: 'warning' })
  await updateMerchantStatus(row.merchant.id, { status: newStatus })
  ElMessage.success('操作成功')
  load()
}

const remove = async (id) => {
  await ElMessageBox.confirm('确定删除该商户？此操作不可恢复', '警告', { type: 'error' })
  await deleteMerchant(id)
  ElMessage.success('已删除')
  load()
}

onMounted(load)
</script>
