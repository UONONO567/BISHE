<template>
  <div>
    <h2>评价管理</h2>
    <el-table :data="list" style="width:100%" v-loading="loading">
      <el-table-column label="商品" width="200">
        <template #default="{ row }">
          <div style="display:flex;gap:8px;align-items:center">
            <img :src="row.product.mainImage" style="width:40px;height:40px;object-fit:cover;border-radius:4px" />
            <span>{{ row.product.name }}</span>
          </div>
        </template>
      </el-table-column>
      <el-table-column label="用户" prop="userName" width="100" />
      <el-table-column label="评分" width="140">
        <template #default="{ row }">
          <el-rate v-model="row.review.rating" disabled size="small" />
        </template>
      </el-table-column>
      <el-table-column label="评价内容" prop="review.content" min-width="200" />
      <el-table-column label="回复" min-width="200">
        <template #default="{ row }">
          <span v-if="row.review.reply">{{ row.review.reply }}</span>
          <el-button v-else type="primary" link @click="openReply(row)">回复</el-button>
        </template>
      </el-table-column>
      <el-table-column label="时间" width="170">
        <template #default="{ row }">{{ row.review.createTime }}</template>
      </el-table-column>
    </el-table>

    <el-dialog v-model="replyVisible" title="回复评价" width="500px">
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
import { getMerchantReviews, replyReview } from '../../api'
import { ElMessage } from 'element-plus'

const list = ref([])
const loading = ref(false)
const replyVisible = ref(false)
const replyContent = ref('')
const currentId = ref(null)

const load = async () => {
  loading.value = true
  try {
    const res = await getMerchantReviews()
    list.value = res.data
  } finally { loading.value = false }
}

const openReply = (row) => {
  currentId.value = row.review.id
  replyContent.value = ''
  replyVisible.value = true
}

const submitReply = async () => {
  if (!replyContent.value) { ElMessage.warning('请输入回复内容'); return }
  await replyReview(currentId.value, { reply: replyContent.value })
  ElMessage.success('回复成功')
  replyVisible.value = false
  load()
}

onMounted(load)
</script>
