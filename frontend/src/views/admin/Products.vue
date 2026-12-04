<template>
  <div>
    <h2>商品查看</h2>
    <el-table :data="list" style="width:100%" v-loading="loading">
      <el-table-column label="ID" prop="product.id" width="60" />
      <el-table-column label="图片" width="80">
        <template #default="{ row }">
          <img :src="row.product.mainImage" style="width:50px;height:50px;object-fit:cover;border-radius:4px" />
        </template>
      </el-table-column>
      <el-table-column label="商品名称" prop="product.name" min-width="200" />
      <el-table-column label="品牌" prop="product.brand" width="100" />
      <el-table-column label="分类" width="100">
        <template #default="{ row }">{{ row.category?.name || '-' }}</template>
      </el-table-column>
      <el-table-column label="店铺" prop="shopName" width="150" />
      <el-table-column label="价格" width="100">
        <template #default="{ row }">¥{{ row.product.price }}</template>
      </el-table-column>
      <el-table-column label="库存" prop="product.stock" width="80" />
      <el-table-column label="销量" prop="product.sales" width="80" />
      <el-table-column label="状态" width="80">
        <template #default="{ row }">
          <el-tag :type="row.product.status === 1 ? 'success' : 'info'">{{ row.product.status === 1 ? '上架' : '下架' }}</el-tag>
        </template>
      </el-table-column>
    </el-table>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getAdminProducts } from '../../api'

const list = ref([])
const loading = ref(false)

onMounted(async () => {
  loading.value = true
  try {
    const res = await getAdminProducts()
    list.value = res.data
  } finally { loading.value = false }
})
</script>
