<template>
  <div class="dashboard">
    <el-row :gutter="20">
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-icon" style="background:#409EFF"><el-icon size="28"><Money /></el-icon></div>
          <div class="stat-info">
            <p class="stat-label">总销售额</p>
            <p class="stat-value">¥{{ data.totalSales || 0 }}</p>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-icon" style="background:#67C23A"><el-icon size="28"><List /></el-icon></div>
          <div class="stat-info">
            <p class="stat-label">订单总数</p>
            <p class="stat-value">{{ data.orderCount || 0 }}</p>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-icon" style="background:#E6A23C"><el-icon size="28"><Van /></el-icon></div>
          <div class="stat-info">
            <p class="stat-label">待发货</p>
            <p class="stat-value">{{ data.pendingShip || 0 }}</p>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-icon" style="background:#F56C6C"><el-icon size="28"><Goods /></el-icon></div>
          <div class="stat-info">
            <p class="stat-label">商品数量</p>
            <p class="stat-value">{{ data.productCount || 0 }}</p>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <el-card style="margin-top:20px">
      <template #header><span>商品销量排行</span></template>
      <el-table :data="data.topProducts || []" style="width:100%">
        <el-table-column type="index" label="排名" width="80" />
        <el-table-column label="商品名称" prop="name" />
        <el-table-column label="价格" width="120">
          <template #default="{ row }">¥{{ row.price }}</template>
        </el-table-column>
        <el-table-column label="库存" prop="stock" width="100" />
        <el-table-column label="销量" prop="sales" width="100" />
      </el-table>
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getDashboard } from '../../api'

const data = ref({})
onMounted(async () => {
  const res = await getDashboard()
  data.value = res.data
})
</script>

<style scoped>
.stat-card { display: flex; align-items: center; }
.stat-card :deep(.el-card__body) { display: flex; align-items: center; gap: 16px; padding: 20px; }
.stat-icon { width: 56px; height: 56px; border-radius: 8px; display: flex; align-items: center; justify-content: center; color: #fff; }
.stat-label { color: #909399; font-size: 14px; margin-bottom: 4px; }
.stat-value { font-size: 24px; font-weight: bold; color: #303133; }
</style>
