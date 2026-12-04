<template>
  <div>
    <h2>退货处理</h2>
    <el-table :data="list" style="width:100%" v-loading="loading">
      <el-table-column label="订单号" width="200">
        <template #default="{ row }">{{ row.order.orderNo }}</template>
      </el-table-column>
      <el-table-column label="退货原因" prop="returnRequest.reason" min-width="200" />
      <el-table-column label="申请时间" width="170">
        <template #default="{ row }">{{ row.returnRequest.createTime }}</template>
      </el-table-column>
      <el-table-column label="状态" width="100">
        <template #default="{ row }">
          <el-tag v-if="row.returnRequest.status === 0" type="warning">待处理</el-tag>
          <el-tag v-else-if="row.returnRequest.status === 1" type="success">已同意</el-tag>
          <el-tag v-else type="danger">已拒绝</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="180">
        <template #default="{ row }">
          <template v-if="row.returnRequest.status === 0">
            <el-button type="success" link @click="handle(row, 1)">同意</el-button>
            <el-button type="danger" link @click="handle(row, 2)">拒绝</el-button>
          </template>
        </template>
      </el-table-column>
    </el-table>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getReturns, handleReturn } from '../../api'
import { ElMessage, ElMessageBox } from 'element-plus'

const list = ref([])
const loading = ref(false)

const load = async () => {
  loading.value = true
  try {
    const res = await getReturns()
    list.value = res.data
  } finally { loading.value = false }
}

const handle = async (row, action) => {
  const { value } = await ElMessageBox.prompt(
    action === 1 ? '请输入处理备注（可选）' : '请输入拒绝原因',
    action === 1 ? '同意退货' : '拒绝退货',
    { inputType: 'textarea' }
  ).catch(() => ({}))
  await handleReturn(row.returnRequest.id, { action, remark: value || '' })
  ElMessage.success('处理成功')
  load()
}

onMounted(load)
</script>
