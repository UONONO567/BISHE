<template>
  <div>
    <div class="page-header">
      <h2>公告管理</h2>
      <el-button type="primary" @click="openAdd">新增公告</el-button>
    </div>
    <el-table :data="list" style="width:100%">
      <el-table-column label="ID" prop="id" width="60" />
      <el-table-column label="标题" prop="title" width="250" />
      <el-table-column label="内容" prop="content" min-width="300" show-overflow-tooltip />
      <el-table-column label="置顶" width="80">
        <template #default="{ row }">
          <el-tag v-if="row.isTop" type="danger" size="small">置顶</el-tag>
          <span v-else>-</span>
        </template>
      </el-table-column>
      <el-table-column label="发布时间" width="170" prop="createTime" />
      <el-table-column label="操作" width="160">
        <template #default="{ row }">
          <el-button link type="primary" @click="openEdit(row)">编辑</el-button>
          <el-button link type="danger" @click="remove(row.id)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <el-dialog v-model="dialogVisible" :title="editing.id ? '编辑公告' : '新增公告'" width="550px">
      <el-form :model="editing" label-width="80px">
        <el-form-item label="标题"><el-input v-model="editing.title" /></el-form-item>
        <el-form-item label="内容"><el-input v-model="editing.content" type="textarea" :rows="4" /></el-form-item>
        <el-form-item label="置顶">
          <el-switch v-model="editing.isTop" :active-value="1" :inactive-value="0" />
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
import { getAdminAnnouncements, addAnnouncement, updateAnnouncement, deleteAnnouncement } from '../../api'
import { ElMessage, ElMessageBox } from 'element-plus'

const list = ref([])
const dialogVisible = ref(false)
const editing = reactive({ isTop: 0 })

const load = async () => {
  const res = await getAdminAnnouncements()
  list.value = res.data
}

const openAdd = () => {
  Object.keys(editing).forEach(k => delete editing[k])
  editing.isTop = 0
  dialogVisible.value = true
}

const openEdit = (row) => {
  Object.assign(editing, row)
  dialogVisible.value = true
}

const save = async () => {
  if (!editing.title || !editing.content) { ElMessage.warning('请填写标题和内容'); return }
  if (editing.id) await updateAnnouncement(editing.id, editing)
  else await addAnnouncement(editing)
  ElMessage.success('保存成功')
  dialogVisible.value = false
  load()
}

const remove = async (id) => {
  await ElMessageBox.confirm('确定删除该公告？', '提示', { type: 'warning' })
  await deleteAnnouncement(id)
  ElMessage.success('已删除')
  load()
}

onMounted(load)
</script>

<style scoped>
.page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
</style>
