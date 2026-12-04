<template>
  <div>
    <h2>订单管理</h2>
    <el-radio-group v-model="status" @change="load" style="margin-bottom:16px">
      <el-radio-button :value="null">全部</el-radio-button>
      <el-radio-button :value="0">待付款</el-radio-button>
      <el-radio-button :value="1">待发货</el-radio-button>
      <el-radio-button :value="2">待收货</el-radio-button>
      <el-radio-button :value="3">已完成</el-radio-button>
    </el-radio-group>
    <el-table :data="list" style="width:100%" v-loading="loading">
      <el-table-column label="订单号" prop="order.orderNo" width="200" />
      <el-table-column label="买家" prop="buyerName" width="100" />
      <el-table-column label="商品">
        <template #default="{ row }">
          <div v-for="item in row.items" :key="item.id" class="order-item">
            {{ item.productName }} × {{ item.quantity }}
          </div>
        </template>
      </el-table-column>
      <el-table-column label="金额" width="120">
        <template #default="{ row }">¥{{ row.order.totalAmount }}</template>
      </el-table-column>
      <el-table-column label="状态" width="100">
        <template #default="{ row }">
          <el-tag :type="statusType(row.order.status)">{{ statusText(row.order.status) }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="下单时间" width="170">
        <template #default="{ row }">{{ row.order.createTime }}</template>
      </el-table-column>
      <el-table-column label="操作" width="100">
        <template #default="{ row }">
          <el-button v-if="row.order.status === 1" type="primary" link @click="ship(row.order.id)">发货</el-button>
        </template>
      </el-table-column>
    </el-table>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getMerchantOrders, shipOrder } from '../../api'
import { ElMessage, ElMessageBox } from 'element-plus'

const list = ref([])
const status = ref(null)
const loading = ref(false)

const statusText = (s) => ['待付款', '待发货', '待收货', '已完成', '已取消', '退货中', '已退货'][s] || '未知'
const statusType = (s) => ['warning', 'primary', 'success', 'info', 'danger', 'warning', 'danger'][s] || ''

const load = async () => {
  loading.value = true
  try {
    const params = status.value !== null ? { status: status.value } : {}
    const res = await getMerchantOrders(params)
    list.value = res.data
  } finally { loading.value = false }
}

const ship = async (id) => {
  await ElMessageBox.confirm('确认发货？', '提示', { type: 'warning' })
  await shipOrder(id)
  ElMessage.success('发货成功')
  load()
}

onMounted(load)
</script>

<style scoped>
.order-item { font-size: 13px; padding: 2px 0; }
</style>
