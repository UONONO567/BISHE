<template>
  <div class="order-detail" v-loading="loading">
    <el-page-header @back="$router.back()" content="订单详情" style="margin-bottom:20px" />
    <div v-if="order">
      <el-card>
        <template #header><span>订单信息</span></template>
        <el-descriptions :column="2" border>
          <el-descriptions-item label="订单编号">{{ order.orderNo }}</el-descriptions-item>
          <el-descriptions-item label="订单状态">
            <el-tag :type="statusType(order.status)">{{ statusText(order.status) }}</el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="下单时间">{{ order.createTime }}</el-descriptions-item>
          <el-descriptions-item label="支付时间">{{ order.payTime || '-' }}</el-descriptions-item>
          <el-descriptions-item label="发货时间">{{ order.shipTime || '-' }}</el-descriptions-item>
          <el-descriptions-item label="收货时间">{{ order.receiveTime || '-' }}</el-descriptions-item>
          <el-descriptions-item label="收货人">{{ order.receiver }}</el-descriptions-item>
          <el-descriptions-item label="联系电话">{{ order.phone }}</el-descriptions-item>
          <el-descriptions-item label="收货地址" :span="2">{{ order.addressDetail }}</el-descriptions-item>
          <el-descriptions-item label="备注" :span="2">{{ order.remark || '-' }}</el-descriptions-item>
        </el-descriptions>
      </el-card>

      <el-card style="margin-top:16px">
        <template #header><span>商品清单</span></template>
        <el-table :data="items" style="width:100%">
          <el-table-column label="商品">
            <template #default="{ row }">
              <div style="display:flex;gap:12px;align-items:center">
                <img :src="row.productImage" style="width:50px;height:50px;object-fit:cover;border-radius:4px" />
                <span>{{ row.productName }}</span>
              </div>
            </template>
          </el-table-column>
          <el-table-column label="单价" width="120">
            <template #default="{ row }">¥{{ row.price }}</template>
          </el-table-column>
          <el-table-column label="数量" width="100" prop="quantity" />
          <el-table-column label="小计" width="120">
            <template #default="{ row }">¥{{ (row.price * row.quantity).toFixed(2) }}</template>
          </el-table-column>
        </el-table>
        <div style="text-align:right;margin-top:16px;font-size:18px">
          订单总额：<span style="color:#f56c6c;font-weight:bold">¥{{ order.totalAmount }}</span>
        </div>
      </el-card>

      <div style="margin-top:16px;text-align:center">
        <el-button v-if="order.status === 0" type="primary" @click="pay">立即付款</el-button>
        <el-button v-if="order.status === 0" @click="cancel">取消订单</el-button>
        <el-button v-if="order.status === 2" type="success" @click="confirm">确认收货</el-button>
        <el-button v-if="order.status === 2 || order.status === 3" @click="showReturn">申请退货</el-button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { getOrderDetail, payOrder, cancelOrder, confirmOrder, returnOrder } from '../../api'
import { ElMessage, ElMessageBox } from 'element-plus'

const route = useRoute()
const order = ref(null)
const items = ref([])
const loading = ref(false)

const statusText = (s) => ['待付款', '待发货', '待收货', '已完成', '已取消', '退货中', '已退货'][s] || '未知'
const statusType = (s) => ['warning', 'primary', 'success', 'info', 'danger', 'warning', 'danger'][s] || ''

const load = async () => {
  loading.value = true
  try {
    const res = await getOrderDetail(route.params.id)
    order.value = res.data.order
    items.value = res.data.items
  } finally { loading.value = false }
}

const pay = async () => { await payOrder(order.value.id); ElMessage.success('支付成功'); load() }
const cancel = async () => {
  await ElMessageBox.confirm('确定取消该订单？', '提示', { type: 'warning' })
  await cancelOrder(order.value.id); ElMessage.success('已取消'); load()
}
const confirm = async () => {
  await ElMessageBox.confirm('确认已收到商品？', '提示', { type: 'warning' })
  await confirmOrder(order.value.id); ElMessage.success('已确认收货'); load()
}
const showReturn = async () => {
  const { value } = await ElMessageBox.prompt('请输入退货原因', '申请退货', {
    inputType: 'textarea', inputPlaceholder: '退货原因'
  })
  if (value) { await returnOrder(order.value.id, { reason: value }); ElMessage.success('退货申请已提交'); load() }
}

onMounted(load)
</script>
