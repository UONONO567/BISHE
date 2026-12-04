<template>
  <div>
    <div class="page-header">
      <h2>分类管理</h2>
      <el-button type="primary" @click="openAdd">新增分类</el-button>
    </div>
    <el-table :data="list" style="width:100%">
      <el-table-column label="ID" prop="id" width="80" />
      <el-table-column label="分类名称" prop="name" width="200" />
      <el-table-column label="图标" prop="icon" width="150" />
      <el-table-column label="排序" prop="sortOrder" width="100" />
      <el-table-column label="操作" width="160">
        <template #default="{ row }">
          <el-button link type="primary" @click="openEdit(row)">编辑</el-button>
          <el-button link type="danger" @click="remove(row.id)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <el-dialog v-model="dialogVisible" :title="editing.id ? '编辑分类' : '新增分类'" width="420px">
      <el-form :model="editing" label-width="80px">
        <el-form-item label="名称"><el-input v-model="editing.name" /></el-form-item>
        <el-form-item label="图标"><el-input v-model="editing.icon" placeholder="图标URL（可选）" /></el-form-item>
        <el-form-item label="排序"><el-input-number v-model="editing.sortOrder" :min="0" /></el-form-item>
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
import { getAdminCategories, addCategory, updateCategory, deleteCategory } from '../../api'
import { ElMessage, ElMessageBox } from 'element-plus'

const list = ref([])
const dialogVisible = ref(false)
const editing = reactive({ sortOrder: 0 })

const load = async () => {
  const res = await getAdminCategories()
  list.value = res.data
}

const openAdd = () => {
  Object.keys(editing).forEach(k => delete editing[k])
  editing.sortOrder = 0
  dialogVisible.value = true
}

const openEdit = (row) => {
  Object.assign(editing, row)
  dialogVisible.value = true
}

const save = async () => {
  if (!editing.name) { ElMessage.warning('请输入分类名称'); return }
  if (editing.id) await updateCategory(editing.id, editing)
  else await addCategory(editing)
  ElMessage.success('保存成功')
  dialogVisible.value = false
  load()
}

const remove = async (id) => {
  await ElMessageBox.confirm('确定删除该分类？', '提示', { type: 'warning' })
  await deleteCategory(id)
  ElMessage.success('已删除')
  load()
}

onMounted(load)
</script>

<style scoped>
.page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
</style>
