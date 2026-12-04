<template>
  <div class="orders-page">
    <h2>我的订单</h2>
    <el-tabs v-model="activeStatus" @tab-change="loadOrders">
      <el-tab-pane label="全部" name="" />
      <el-tab-pane label="待付款" name="0" />
      <el-tab-pane label="待发货" name="1" />
      <el-tab-pane label="待收货" name="2" />
      <el-tab-pane label="已完成" name="3" />
      <el-tab-pane label="退货中" name="5" />
    </el-tabs>
    <el-empty v-if="orders.length === 0" description="暂无订单" />
    <div v-for="o in orders" :key="o.order.id" class="order-card">
      <div class="order-header">
        <span class="order-no">订单号：{{ o.order.orderNo }}</span>
        <span class="order-time">{{ o.order.createTime }}</span>
        <el-tag :type="statusType(o.order.status)" class="status-tag">{{ statusText(o.order.status) }}</el-tag>
      </div>
      <div class="order-body">
        <div v-for="item in o.items" :key="item.id" class="order-item">
          <img :src="item.productImage" class="item-img" @click="$router.push('/product/' + item.productId)" />
          <div class="item-info">
            <p class="item-name" @click="$router.push('/product/' + item.productId)">{{ item.productName }}</p>
            <p class="item-price">¥{{ item.price }} × {{ item.quantity }}</p>
          </div>
        </div>
      </div>
      <div class="order-footer">
        <span class="order-total">共{{ o.items.length }}件 合计：<span class="total-price">¥{{ o.order.totalAmount }}</span></span>
        <div class="order-actions">
          <el-button size="small" @click="$router.push('/order/' + o.order.id)">订单详情</el-button>
          <el-button v-if="o.order.status === 0" type="primary" size="small" @click="pay(o.order.id)">立即付款</el-button>
          <el-button v-if="o.order.status === 0" size="small" @click="cancel(o.order.id)">取消订单</el-button>
          <el-button v-if="o.order.status === 2" type="success" size="small" @click="confirm(o.order.id)">确认收货</el-button>
          <el-button v-if="o.order.status === 3 && !hasReview(o)" type="warning" size="small" @click="showReview(o)">评价</el-button>
          <el-button v-if="o.order.status === 2 || o.order.status === 3" size="small" @click="showReturn(o.order.id)">申请退货</el-button>
        </div>
      </div>
    </div>

    <el-dialog v-model="reviewVisible" title="订单评价" width="500px">
      <el-rate v-model="reviewForm.rating" show-text />
      <el-input v-model="reviewForm.content" type="textarea" :rows="4" placeholder="请输入评价内容" style="margin-top:12px" />
      <template #footer>
        <el-button @click="reviewVisible = false">取消</el-button>
        <el-button type="primary" @click="submitReview">提交</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="returnVisible" title="申请退货" width="500px">
      <el-input v-model="returnReason" type="textarea" :rows="4" placeholder="请输入退货原因" />
      <template #footer>
        <el-button @click="returnVisible = false">取消</el-button>
        <el-button type="primary" @click="submitReturn">提交</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getOrders, payOrder, cancelOrder, confirmOrder, reviewOrder, returnOrder } from '../../api'
import { ElMessage, ElMessageBox } from 'element-plus'

const orders = ref([])
const activeStatus = ref('')
const reviewVisible = ref(false)
const returnVisible = ref(false)
const reviewForm = ref({ orderId: null, rating: 5, content: '' })
const returnOrderId = ref(null)
const returnReason = ref('')

const statusText = (s) => ['待付款', '待发货', '待收货', '已完成', '已取消', '退货中', '已退货'][s] || '未知'
const statusType = (s) => ['warning', 'primary', 'success', 'info', 'danger', 'warning', 'danger'][s] || ''

const loadOrders = async () => {
  const params = activeStatus.value !== '' ? { status: activeStatus.value } : {}
  const res = await getOrders(params)
  orders.value = res.data
}

const hasReview = (o) => o.items && o.items.length > 0 && o.items[0].id

const pay = async (id) => {
  await payOrder(id)
  ElMessage.success('支付成功')
  loadOrders()
}

const cancel = async (id) => {
  await ElMessageBox.confirm('确定取消该订单？', '提示', { type: 'warning' })
  await cancelOrder(id)
  ElMessage.success('已取消')
  loadOrders()
}

const confirm = async (id) => {
  await ElMessageBox.confirm('确认已收到商品？', '提示', { type: 'warning' })
  await confirmOrder(id)
  ElMessage.success('已确认收货')
  loadOrders()
}

const showReview = (o) => {
  reviewForm.value = { orderId: o.order.id, rating: 5, content: '' }
  reviewVisible.value = true
}

const submitReview = async () => {
  await reviewOrder(reviewForm.value.orderId, { rating: reviewForm.value.rating, content: reviewForm.value.content })
  ElMessage.success('评价成功')
  reviewVisible.value = false
  loadOrders()
}

const showReturn = (id) => {
  returnOrderId.value = id
  returnReason.value = ''
  returnVisible.value = true
}

const submitReturn = async () => {
  if (!returnReason.value) { ElMessage.warning('请输入退货原因'); return }
  await returnOrder(returnOrderId.value, { reason: returnReason.value })
  ElMessage.success('退货申请已提交')
  returnVisible.value = false
  loadOrders()
}

onMounted(loadOrders)
</script>

<style scoped>
.orders-page h2 { margin-bottom: 16px; }
.order-card { background: #fff; border-radius: 8px; margin-bottom: 16px; overflow: hidden; border: 1px solid #ebeef5; }
.order-header { display: flex; align-items: center; gap: 16px; padding: 12px 16px; background: #f5f7fa; }
.order-no { font-weight: bold; }
.order-time { color: #909399; font-size: 13px; }
.status-tag { margin-left: auto; }
.order-body { padding: 16px; }
.order-item { display: flex; gap: 12px; padding: 8px 0; }
.item-img { width: 60px; height: 60px; object-fit: cover; border-radius: 4px; cursor: pointer; }
.item-name { cursor: pointer; }
.item-name:hover { color: #409EFF; }
.item-price { color: #909399; font-size: 13px; margin-top: 4px; }
.order-footer { display: flex; align-items: center; justify-content: space-between; padding: 12px 16px; border-top: 1px solid #f0f0f0; }
.total-price { color: #f56c6c; font-size: 18px; font-weight: bold; }
.order-actions { display: flex; gap: 8px; }
</style>
