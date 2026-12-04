<template>
  <div class="product-detail" v-loading="loading">
    <div class="detail-main" v-if="product">
      <div class="detail-img">
        <img :src="product.mainImage" />
      </div>
      <div class="detail-info">
        <h1>{{ product.name }}</h1>
        <p class="brand">{{ product.brand }} | {{ product.model }}</p>
        <div class="price-box">
          <span class="price">¥{{ product.price }}</span>
          <span class="original" v-if="product.originalPrice">¥{{ product.originalPrice }}</span>
        </div>
        <p class="sales">已售 {{ product.sales }} 件 | 库存 {{ product.stock }} 件</p>
        <p class="desc">{{ product.description }}</p>
        <div class="specs" v-if="specs">
          <el-descriptions title="规格参数" :column="2" border size="small">
            <el-descriptions-item v-for="(v, k) in specs" :key="k" :label="k">{{ v }}</el-descriptions-item>
          </el-descriptions>
        </div>
        <div class="quantity">
          <span>数量：</span>
          <el-input-number v-model="quantity" :min="1" :max="product.stock" />
        </div>
        <div class="actions">
          <el-button type="warning" size="large" @click="handleAddCart">加入购物车</el-button>
          <el-button type="danger" size="large" @click="handleBuyNow">立即购买</el-button>
        </div>
      </div>
    </div>

    <div class="detail-section">
      <el-tabs v-model="activeTab">
        <el-tab-pane label="商品评价" name="reviews">
          <div v-if="reviews.length === 0" class="empty-reviews">暂无评价</div>
          <div v-for="r in reviews" :key="r.id" class="review-item">
            <div class="review-header">
              <el-rate v-model="r.rating" disabled size="small" />
              <span class="review-time">{{ r.createTime }}</span>
            </div>
            <p class="review-content">{{ r.content }}</p>
            <div class="review-reply" v-if="r.reply">
              <span class="reply-label">商家回复：</span>{{ r.reply }}
            </div>
          </div>
        </el-tab-pane>
      </el-tabs>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { getProductDetail, addToCart, buyNow } from '../../api'
import { ElMessage } from 'element-plus'
import { useUserStore } from '../../store/user'

const route = useRoute()
const router = useRouter()
const store = useUserStore()
const product = ref(null)
const reviews = ref([])
const quantity = ref(1)
const loading = ref(false)
const activeTab = ref('reviews')

const specs = computed(() => {
  if (!product.value || !product.value.specs) return null
  try { return JSON.parse(product.value.specs) } catch { return null }
})

const load = async () => {
  loading.value = true
  try {
    const res = await getProductDetail(route.params.id)
    product.value = res.data.product
    reviews.value = res.data.reviews
  } finally { loading.value = false }
}

const handleAddCart = async () => {
  if (!store.token) { router.push('/login'); return }
  await addToCart({ productId: product.value.id, quantity: quantity.value })
  ElMessage.success('已加入购物车')
}

const handleBuyNow = async () => {
  if (!store.token) { router.push('/login'); return }
  const res = await buyNow({ productId: product.value.id, quantity: quantity.value })
  ElMessage.success('下单成功，请支付')
  router.push('/order/' + res.data.orderIds[0])
}

onMounted(load)
</script>

<style scoped>
.detail-main { display: flex; gap: 30px; background: #fff; padding: 24px; border-radius: 8px; margin-bottom: 20px; }
.detail-img { width: 420px; height: 420px; flex-shrink: 0; }
.detail-img img { width: 100%; height: 100%; object-fit: cover; border-radius: 8px; }
.detail-info { flex: 1; }
.detail-info h1 { font-size: 22px; margin-bottom: 8px; }
.brand { color: #909399; margin-bottom: 16px; }
.price-box { background: #fef0f0; padding: 16px; border-radius: 6px; margin-bottom: 16px; }
.price { color: #f56c6c; font-size: 32px; font-weight: bold; }
.original { color: #909399; text-decoration: line-through; margin-left: 12px; }
.sales { color: #606266; margin-bottom: 12px; }
.desc { color: #606266; line-height: 1.6; margin-bottom: 16px; }
.specs { margin-bottom: 20px; }
.quantity { margin-bottom: 20px; display: flex; align-items: center; gap: 12px; }
.actions { display: flex; gap: 16px; }
.detail-section { background: #fff; padding: 24px; border-radius: 8px; }
.review-item { padding: 16px 0; border-bottom: 1px solid #f0f0f0; }
.review-header { display: flex; align-items: center; gap: 12px; margin-bottom: 8px; }
.review-time { color: #909399; font-size: 13px; }
.review-content { color: #303133; margin-bottom: 8px; }
.review-reply { background: #f5f7fa; padding: 8px 12px; border-radius: 4px; font-size: 13px; color: #606266; }
.reply-label { color: #409EFF; font-weight: bold; }
.empty-reviews { text-align: center; color: #909399; padding: 40px; }
</style>
