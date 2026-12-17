<template>
  <div class="product-list">
    <div class="filter-bar">
      <el-select v-model="filters.categoryId" placeholder="全部分类" clearable @change="applyFilter" style="width:150px">
        <el-option v-for="c in categories" :key="c.id" :label="c.name" :value="c.id" />
      </el-select>
      <el-input v-model="filters.keyword" placeholder="搜索商品" clearable @keyup.enter="applyFilter" style="width:250px">
        <template #append><el-button @click="applyFilter"><el-icon><Search /></el-icon></el-button></template>
      </el-input>
      <el-radio-group v-model="filters.sort" @change="applyFilter">
        <el-radio-button value="sales">销量优先</el-radio-button>
        <el-radio-button value="price_asc">价格从低到高</el-radio-button>
        <el-radio-button value="price_desc">价格从高到低</el-radio-button>
        <el-radio-button value="newest">最新上架</el-radio-button>
      </el-radio-group>
    </div>

    <div class="product-grid" v-loading="loading">
      <div v-for="p in products" :key="p.id" class="product-card" @click="$router.push('/product/' + p.id)">
        <div class="product-img"><img :src="p.mainImage" :alt="p.name" loading="lazy" /></div>
        <div class="product-info">
          <h3>{{ p.name }}</h3>
          <p class="brand">{{ p.brand }} | {{ p.model }}</p>
          <div class="bottom">
            <span class="price">¥{{ p.price }}</span>
            <span class="sales">已售{{ p.sales }}</span>
          </div>
        </div>
      </div>
    </div>

    <el-empty v-if="!loading && products.length === 0" description="暂无商品" />

    <div class="pagination" v-if="total > filters.size">
      <el-pagination
        v-model:current-page="filters.page"
        :page-size="filters.size"
        :total="total"
        layout="prev, pager, next"
        @current-change="loadProducts"
      />
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, watch } from 'vue'
import { useRoute } from 'vue-router'
import { getProducts, getCategories } from '../../api'

const route = useRoute()
const products = ref([])
const categories = ref([])
const total = ref(0)
const loading = ref(false)
const filters = reactive({
  categoryId: null,
  keyword: '',
  sort: 'sales',
  page: 1,
  size: 12
})

const loadProducts = async () => {
  loading.value = true
  try {
    const res = await getProducts(filters)
    products.value = res.data.list
    total.value = res.data.total
  } finally { loading.value = false }
}

const applyFilter = () => {
  filters.page = 1
  loadProducts()
}

onMounted(async () => {
  const cats = await getCategories()
  categories.value = cats.data
  if (route.query.categoryId) filters.categoryId = Number(route.query.categoryId)
  if (route.query.keyword) filters.keyword = route.query.keyword
  loadProducts()
})

watch(() => route.query, (q) => {
  filters.categoryId = q.categoryId ? Number(q.categoryId) : null
  filters.keyword = q.keyword || ''
  filters.page = 1
  loadProducts()
})
</script>

<style scoped>
.filter-bar { display: flex; gap: 12px; margin-bottom: 20px; flex-wrap: wrap; }
.product-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; }
.product-card {
  background: #fff; border-radius: 8px; overflow: hidden; cursor: pointer;
  border: 1px solid #ebeef5; transition: all 0.3s;
}
.product-card:hover { box-shadow: 0 4px 16px rgba(0,0,0,0.12); transform: translateY(-2px); }
.product-img { width: 100%; height: 200px; overflow: hidden; background: #f5f7fa; }
.product-img img { width: 100%; height: 100%; object-fit: cover; }
.product-info { padding: 12px; }
.product-info h3 { font-size: 14px; color: #303133; margin-bottom: 6px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.brand { font-size: 12px; color: #909399; margin-bottom: 8px; }
.bottom { display: flex; justify-content: space-between; align-items: center; }
.price { color: #f56c6c; font-size: 18px; font-weight: bold; }
.sales { font-size: 12px; color: #909399; }
.pagination { margin-top: 20px; text-align: center; }
</style>
