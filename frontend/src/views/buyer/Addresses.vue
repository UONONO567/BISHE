<template>
  <div class="addresses-page">
    <div class="page-header">
      <h2>收货地址</h2>
      <el-button type="primary" @click="openAdd">新增地址</el-button>
    </div>
    <el-empty v-if="list.length === 0" description="暂无收货地址" />
    <el-table v-else :data="list" style="width:100%">
      <el-table-column label="收货人" prop="receiver" width="100" />
      <el-table-column label="电话" prop="phone" width="140" />
      <el-table-column label="地址">
        <template #default="{ row }">
          {{ row.province }}{{ row.city }}{{ row.district }}{{ row.detail }}
          <el-tag v-if="row.isDefault" type="danger" size="small" style="margin-left:8px">默认</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="160">
        <template #default="{ row }">
          <el-button link type="primary" @click="openEdit(row)">编辑</el-button>
          <el-button link type="danger" @click="remove(row.id)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <el-dialog v-model="dialogVisible" :title="editing.id ? '编辑地址' : '新增地址'" width="500px">
      <el-form :model="editing" label-width="80px">
        <el-form-item label="收货人"><el-input v-model="editing.receiver" /></el-form-item>
        <el-form-item label="电话"><el-input v-model="editing.phone" /></el-form-item>
        <el-form-item label="省份"><el-input v-model="editing.province" /></el-form-item>
        <el-form-item label="城市"><el-input v-model="editing.city" /></el-form-item>
        <el-form-item label="区县"><el-input v-model="editing.district" /></el-form-item>
        <el-form-item label="详细地址"><el-input v-model="editing.detail" type="textarea" /></el-form-item>
        <el-form-item label="默认地址">
          <el-switch v-model="editing.isDefault" :active-value="1" :inactive-value="0" />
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
import { getAddresses, addAddress, updateAddress, deleteAddress } from '../../api'
import { ElMessage, ElMessageBox } from 'element-plus'

const list = ref([])
const dialogVisible = ref(false)
const editing = reactive({})

const load = async () => {
  const res = await getAddresses()
  list.value = res.data
}

const openAdd = () => {
  Object.keys(editing).forEach(k => delete editing[k])
  editing.isDefault = 0
  dialogVisible.value = true
}

const openEdit = (row) => {
  Object.assign(editing, row)
  dialogVisible.value = true
}

const save = async () => {
  if (!editing.receiver || !editing.phone || !editing.detail) {
    ElMessage.warning('请填写必填项')
    return
  }
  if (editing.id) {
    await updateAddress(editing.id, editing)
  } else {
    await addAddress(editing)
  }
  ElMessage.success('保存成功')
  dialogVisible.value = false
  load()
}

const remove = async (id) => {
  await ElMessageBox.confirm('确定删除该地址？', '提示', { type: 'warning' })
  await deleteAddress(id)
  ElMessage.success('已删除')
  load()
}

onMounted(load)
</script>

<style scoped>
.page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
</style>
