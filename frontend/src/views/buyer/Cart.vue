<template>
  <div class="cart-page">
    <h2>购物车</h2>
    <el-empty v-if="cartList.length === 0" description="购物车空空如也">
      <el-button type="primary" @click="$router.push('/products')">去逛逛</el-button>
    </el-empty>
    <template v-else>
      <el-table :data="cartList" @selection-change="handleSelection" style="width:100%">
        <el-table-column type="selection" width="50" />
        <el-table-column label="商品" min-width="300">
          <template #default="{ row }">
            <div class="cart-product">
              <img :src="row.product.mainImage" class="cart-img" @click="$router.push('/product/' + row.product.id)" />
              <div>
                <p class="cart-name" @click="$router.push('/product/' + row.product.id)">{{ row.product.name }}</p>
                <p class="cart-brand">{{ row.product.brand }}</p>
              </div>
            </div>
          </template>
        </el-table-column>
        <el-table-column label="单价" width="120">
          <template #default="{ row }"><span class="price">¥{{ row.product.price }}</span></template>
        </el-table-column>
        <el-table-column label="数量" width="160">
          <template #default="{ row }">
            <el-input-number v-model="row.cart.quantity" :min="1" :max="row.product.stock" size="small"
              @change="updateCart(row)" />
          </template>
        </el-table-column>
        <el-table-column label="小计" width="120">
          <template #default="{ row }">
            <span class="price">¥{{ (row.product.price * row.cart.quantity).toFixed(2) }}</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="80">
          <template #default="{ row }">
            <el-button type="danger" link @click="removeItem(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <div class="cart-footer">
        <div class="selected-info">
          已选 <span class="count">{{ selectedItems.length }}</span> 件
        </div>
        <div class="total-info">
          合计：<span class="total-price">¥{{ totalPrice }}</span>
        </div>
        <el-button type="danger" size="large" :disabled="selectedItems.length === 0" @click="handleCheckout">
          去结算
        </el-button>
      </div>
    </template>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { getCart, updateCart, deleteCart, checkout, getAddresses } from '../../api'
import { ElMessage, ElMessageBox } from 'element-plus'

const router = useRouter()
const cartList = ref([])
const selectedItems = ref([])

const totalPrice = computed(() => {
  return selectedItems.value.reduce((sum, item) => sum + item.product.price * item.cart.quantity, 0).toFixed(2)
})

const loadCart = async () => {
  const res = await getCart()
  cartList.value = res.data
}

const handleSelection = (val) => { selectedItems.value = val }

const updateCartItem = async (row) => {
  await updateCart(row.cart.id, { quantity: row.cart.quantity })
}

const removeItem = async (row) => {
  await ElMessageBox.confirm('确定删除该商品？', '提示', { type: 'warning' })
  await deleteCart(row.cart.id)
  ElMessage.success('已删除')
  loadCart()
}

const handleCheckout = async () => {
  const cartIds = selectedItems.value.map(i => i.cart.id)
  const addrRes = await getAddresses()
  if (addrRes.data.length === 0) {
    ElMessage.warning('请先添加收货地址')
    router.push('/addresses')
    return
  }
  await checkout({ cartIds, addressId: addrRes.data[0].id })
  ElMessage.success('下单成功，请支付')
  loadCart()
  router.push('/orders')
}

onMounted(loadCart)
</script>

<style scoped>
.cart-page h2 { margin-bottom: 20px; }
.cart-product { display: flex; gap: 12px; align-items: center; }
.cart-img { width: 60px; height: 60px; object-fit: cover; border-radius: 4px; cursor: pointer; }
.cart-name { cursor: pointer; color: #303133; }
.cart-name:hover { color: #409EFF; }
.cart-brand { font-size: 12px; color: #909399; }
.price { color: #f56c6c; font-weight: bold; }
.cart-footer {
  display: flex; align-items: center; justify-content: flex-end; gap: 20px;
  margin-top: 20px; padding: 16px; background: #fff; border-radius: 8px;
}
.count { color: #f56c6c; font-weight: bold; font-size: 18px; }
.total-price { color: #f56c6c; font-size: 24px; font-weight: bold; }
</style>
