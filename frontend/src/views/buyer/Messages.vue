<template>
  <div class="messages-page">
    <h2>留言反馈</h2>
    <el-card>
      <el-input v-model="content" type="textarea" :rows="3" placeholder="请输入您的留言内容..." />
      <el-button type="primary" style="margin-top:12px" @click="submit">提交留言</el-button>
    </el-card>
    <div class="msg-list" style="margin-top:20px">
      <div v-for="m in list" :key="m.id" class="msg-item">
        <div class="msg-content">
          <p>{{ m.content }}</p>
          <span class="msg-time">{{ m.createTime }}</span>
        </div>
        <div v-if="m.reply" class="msg-reply">
          <span class="reply-label">管理员回复：</span>{{ m.reply }}
          <span class="reply-time">{{ m.replyTime }}</span>
        </div>
        <div v-else class="msg-pending">等待回复...</div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { postMessage, getMyMessages } from '../../api'
import { ElMessage } from 'element-plus'

const content = ref('')
const list = ref([])

const load = async () => {
  const res = await getMyMessages()
  list.value = res.data
}

const submit = async () => {
  if (!content.value.trim()) { ElMessage.warning('请输入留言内容'); return }
  await postMessage({ content: content.value })
  ElMessage.success('留言成功')
  content.value = ''
  load()
}

onMounted(load)
</script>

<style scoped>
.msg-item { background: #fff; border-radius: 8px; padding: 16px; margin-bottom: 12px; border: 1px solid #ebeef5; }
.msg-content p { margin-bottom: 8px; }
.msg-time { color: #909399; font-size: 13px; }
.msg-reply { margin-top: 12px; padding: 10px; background: #f0f9ff; border-radius: 4px; font-size: 14px; }
.reply-label { color: #409EFF; font-weight: bold; }
.reply-time { color: #909399; font-size: 12px; margin-left: 8px; }
.msg-pending { margin-top: 8px; color: #e6a23c; font-size: 13px; }
</style>
