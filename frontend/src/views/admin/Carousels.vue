<template>
  <div>
    <div class="page-header">
      <h2>轮播图管理</h2>
      <el-button type="primary" @click="openAdd">新增轮播图</el-button>
    </div>
    <el-table :data="list" style="width:100%">
      <el-table-column label="ID" prop="id" width="60" />
      <el-table-column label="预览" width="120">
        <template #default="{ row }">
          <img :src="row.imageUrl" style="width:80px;height:40px;object-fit:cover;border-radius:4px" />
        </template>
      </el-table-column>
      <el-table-column label="标题" prop="title" width="200" />
      <el-table-column label="链接" prop="linkUrl" min-width="200" />
      <el-table-column label="排序" prop="sortOrder" width="80" />
      <el-table-column label="状态" width="80">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'info'">{{ row.status === 1 ? '启用' : '禁用' }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="160">
        <template #default="{ row }">
          <el-button link type="primary" @click="openEdit(row)">编辑</el-button>
          <el-button link type="danger" @click="remove(row.id)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <el-dialog v-model="dialogVisible" :title="editing.id ? '编辑轮播图' : '新增轮播图'" width="500px">
      <el-form :model="editing" label-width="80px">
        <el-form-item label="标题"><el-input v-model="editing.title" /></el-form-item>
        <el-form-item label="图片URL"><el-input v-model="editing.imageUrl" placeholder="https://..." /></el-form-item>
        <el-form-item label="链接"><el-input v-model="editing.linkUrl" placeholder="/products 等" /></el-form-item>
        <el-form-item label="排序"><el-input-number v-model="editing.sortOrder" :min="0" /></el-form-item>
        <el-form-item label="状态">
          <el-switch v-model="editing.status" :active-value="1" :inactive-value="0" />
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
import { getCarousels, addCarousel, updateCarousel, deleteCarousel } from '../../api'
import { ElMessage, ElMessageBox } from 'element-plus'

const list = ref([])
const dialogVisible = ref(false)
const editing = reactive({ sortOrder: 0, status: 1 })

const load = async () => {
  const res = await getCarousels()
  list.value = res.data
}

const openAdd = () => {
  Object.keys(editing).forEach(k => delete editing[k])
  editing.sortOrder = 0
  editing.status = 1
  dialogVisible.value = true
}

const openEdit = (row) => {
  Object.assign(editing, row)
  dialogVisible.value = true
}

const save = async () => {
  if (!editing.title || !editing.imageUrl) { ElMessage.warning('请填写标题和图片URL'); return }
  if (editing.id) await updateCarousel(editing.id, editing)
  else await addCarousel(editing)
  ElMessage.success('保存成功')
  dialogVisible.value = false
  load()
}

const remove = async (id) => {
  await ElMessageBox.confirm('确定删除该轮播图？', '提示', { type: 'warning' })
  await deleteCarousel(id)
  ElMessage.success('已删除')
  load()
}

onMounted(load)
</script>

<style scoped>
.page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
</style>
