<template>
  <div>
    <div class="page-header">
      <h2>商品管理</h2>
      <el-button type="primary" @click="openAdd">新增商品</el-button>
    </div>
    <el-table :data="list" style="width:100%" v-loading="loading">
      <el-table-column label="图片" width="80">
        <template #default="{ row }">
          <img :src="row.mainImage" style="width:50px;height:50px;object-fit:cover;border-radius:4px" />
        </template>
      </el-table-column>
      <el-table-column label="商品名称" prop="name" min-width="200" />
      <el-table-column label="品牌" prop="brand" width="100" />
      <el-table-column label="价格" width="100">
        <template #default="{ row }">¥{{ row.price }}</template>
      </el-table-column>
      <el-table-column label="库存" prop="stock" width="80" />
      <el-table-column label="销量" prop="sales" width="80" />
      <el-table-column label="状态" width="80">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'info'">{{ row.status === 1 ? '上架' : '下架' }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="160">
        <template #default="{ row }">
          <el-button link type="primary" @click="openEdit(row)">编辑</el-button>
          <el-button link type="danger" @click="remove(row.id)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <el-dialog v-model="dialogVisible" :title="editing.id ? '编辑商品' : '新增商品'" width="650px">
      <el-form :model="editing" label-width="90px">
        <el-form-item label="商品名称"><el-input v-model="editing.name" /></el-form-item>
        <el-form-item label="品牌"><el-input v-model="editing.brand" /></el-form-item>
        <el-form-item label="型号"><el-input v-model="editing.model" /></el-form-item>
        <el-form-item label="分类">
          <el-select v-model="editing.categoryId" placeholder="选择分类" style="width:100%">
            <el-option v-for="c in categories" :key="c.id" :label="c.name" :value="c.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="价格"><el-input-number v-model="editing.price" :min="0" :precision="2" /></el-form-item>
        <el-form-item label="原价"><el-input-number v-model="editing.originalPrice" :min="0" :precision="2" /></el-form-item>
        <el-form-item label="库存"><el-input-number v-model="editing.stock" :min="0" /></el-form-item>
        <el-form-item label="主图URL"><el-input v-model="editing.mainImage" placeholder="https://..." /></el-form-item>
        <el-form-item label="商品描述"><el-input v-model="editing.description" type="textarea" :rows="3" /></el-form-item>
        <el-form-item label="规格参数"><el-input v-model="editing.specs" type="textarea" :rows="2" placeholder='JSON格式，如 {"sensor":"全画幅"}' /></el-form-item>
        <el-form-item label="状态">
          <el-switch v-model="editing.status" :active-value="1" :inactive-value="0" active-text="上架" inactive-text="下架" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="save">保存</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { getMerchantProducts, addProduct, updateProduct, deleteProduct, getCategories } from '../../api'
import { ElMessage, ElMessageBox } from 'element-plus'

const list = ref([])
const categories = ref([])
const loading = ref(false)
const dialogVisible = ref(false)
const editing = reactive({ status: 1, stock: 0 })

const load = async () => {
  loading.value = true
  try {
    const res = await getMerchantProducts()
    list.value = res.data
  } finally { loading.value = false }
}

const openAdd = () => {
  Object.keys(editing).forEach(k => delete editing[k])
  editing.status = 1
  editing.stock = 0
  dialogVisible.value = true
}

const openEdit = (row) => {
  Object.assign(editing, row)
  dialogVisible.value = true
}

const save = async () => {
  if (!editing.name || !editing.price) { ElMessage.warning('请填写商品名称和价格'); return }
  if (editing.id) {
    await updateProduct(editing.id, editing)
  } else {
    await addProduct(editing)
  }
  ElMessage.success('保存成功')
  dialogVisible.value = false
  load()
}

const remove = async (id) => {
  await ElMessageBox.confirm('确定删除该商品？', '提示', { type: 'warning' })
  await deleteProduct(id)
  ElMessage.success('已删除')
  load()
}

onMounted(async () => {
  const cats = await getCategories()
  categories.value = cats.data
  load()
})
</script>

<style scoped>
.page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
</style>
