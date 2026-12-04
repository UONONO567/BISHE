<template>
  <div>
    <h2>留言管理</h2>
    <el-table :data="list" style="width:100%" v-loading="loading">
      <el-table-column label="ID" prop="message.id" width="60" />
      <el-table-column label="用户" prop="userName" width="120" />
      <el-table-column label="留言内容" prop="message.content" min-width="250" />
      <el-table-column label="回复" min-width="200">
        <template #default="{ row }">
          <span v-if="row.message.reply">{{ row.message.reply }}</span>
          <el-button v-else type="primary" link @click="openReply(row)">回复</el-button>
        </template>
      </el-table-column>
      <el-table-column label="时间" width="170">
        <template #default="{ row }">{{ row.message.createTime }}</template>
      </el-table-column>
      <el-table-column label="操作" width="100">
        <template #default="{ row }">
          <el-button link type="danger" @click="remove(row.message.id)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <el-dialog v-model="replyVisible" title="回复留言" width="500px">
      <el-input v-model="replyContent" type="textarea" :rows="4" placeholder="请输入回复内容" />
      <template #footer>
        <el-button @click="replyVisible = false">取消</el-button>
        <el-button type="primary" @click="submitReply">提交</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getAdminMessages, replyMessage, deleteMessage } from '../../api'
import { ElMessage, ElMessageBox } from 'element-plus'

const list = ref([])
const loading = ref(false)
const replyVisible = ref(false)
const replyContent = ref('')
const currentId = ref(null)

const load = async () => {
  loading.value = true
  try {
    const res = await getAdminMessages()
    list.value = res.data
  } finally { loading.value = false }
}

const openReply = (row) => {
  currentId.value = row.message.id
  replyContent.value = ''
  replyVisible.value = true
}

const submitReply = async () => {
  if (!replyContent.value) { ElMessage.warning('请输入回复内容'); return }
  await replyMessage(currentId.value, { reply: replyContent.value })
  ElMessage.success('回复成功')
  replyVisible.value = false
  load()
}

const remove = async (id) => {
  await ElMessageBox.confirm('确定删除该留言？', '提示', { type: 'warning' })
  await deleteMessage(id)
  ElMessage.success('已删除')
  load()
}

onMounted(load)
</script>
