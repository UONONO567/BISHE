<template>
  <div class="home">
    <!-- B&H风格轮播图 -->
    <div class="hero-section">
      <el-carousel height="460px" class="bh-carousel" arrow="hover" :interval="5000" indicator-position="outside">
        <el-carousel-item v-for="(item, idx) in carousels" :key="item.id">
          <div class="bh-slide" :style="{ backgroundImage: `url(${item.imageUrl})` }" @click="goLink(item.linkUrl)">
            <div class="bh-slide-overlay"></div>
            <div class="bh-slide-content">
              <div class="bh-slide-text">
                <span class="bh-badge">{{ carouselData[idx]?.badge || '新品上市' }}</span>
                <h1 class="bh-title">{{ item.title }}</h1>
                <p class="bh-subtitle">{{ carouselData[idx]?.subtitle || '专业摄影器材，正品保障，全国联保' }}</p>
                <p class="bh-price" v-if="carouselData[idx]?.price">
                  到手价 <span class="bh-price-num">¥{{ carouselData[idx]?.price }}</span>
                </p>
                <button class="bh-cta">
                  立即选购
                  <el-icon><ArrowRight /></el-icon>
                </button>
              </div>
            </div>
          </div>
        </el-carousel-item>
      </el-carousel>
    </div>

    <!-- 公告 -->
    <div class="notice-bar" v-if="announcements.length">
      <div class="notice-lead">
        <span class="notice-lead-icon"><el-icon :size="15"><Bell /></el-icon></span>
        <span class="notice-lead-text">公告</span>
      </div>
      <div class="notice-list">
        <span v-for="a in announcements" :key="a.id" class="notice-item">
          <span class="notice-dot" :class="{ hot: a.isTop }"></span>
          <span v-if="a.isTop" class="notice-top">置顶</span>
          <span class="notice-title">{{ a.title }}</span>
        </span>
      </div>
      <span class="notice-more" @click="scrollToMsg">查看全部
        <el-icon :size="12"><ArrowRight /></el-icon>
      </span>
    </div>

    <!-- B&H风格分类图标行 -->
    <div class="category-strip">
      <div v-for="cat in categories" :key="cat.id" class="cat-item" @click="goCategory(cat.id)">
        <div class="cat-img-wrap">
          <img :src="getCatImage(cat.id)" :alt="cat.name" class="cat-img" />
        </div>
        <span class="cat-name">{{ cat.name }}</span>
      </div>
    </div>

    <!-- 双栏促销横幅 -->
    <div class="promo-banners">
      <div class="promo-banner promo-left" :style="promoLeft" @click="goCategory(2)">
        <div class="promo-text">
          <span class="promo-tag">热门推荐</span>
          <h3>微单相机专区</h3>
          <p>全画幅/APS-C 多款可选</p>
          <span class="promo-link">查看全部 <el-icon><ArrowRight /></el-icon></span>
        </div>
      </div>
      <div class="promo-banner promo-right" :style="promoRight" @click="goCategory(3)">
        <div class="promo-text">
          <span class="promo-tag">品质之选</span>
          <h3>专业镜头</h3>
          <p>大三元/定焦/微距 应有尽有</p>
          <span class="promo-link">查看全部 <el-icon><ArrowRight /></el-icon></span>
        </div>
      </div>
    </div>

    <!-- 推荐商品 -->
    <div class="section">
      <h2 class="section-title">推荐相机</h2>
      <div class="product-grid">
        <div v-for="p in recommendProducts" :key="p.id" class="product-card" @click="goProduct(p.id)">
          <div class="product-img">
            <img :src="p.mainImage" :alt="p.name" />
          </div>
          <div class="product-info">
            <h3 class="product-name">{{ p.name }}</h3>
            <p class="product-brand">{{ p.brand }} | {{ p.model }}</p>
            <div class="product-bottom">
              <span class="price">¥{{ p.price }}</span>
              <span class="sales">已售{{ p.sales }}</span>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 热销排行 -->
    <div class="section">
      <h2 class="section-title">热销排行</h2>
      <div class="hot-list">
        <div v-for="(p, i) in hotProducts" :key="p.id" class="hot-item" @click="goProduct(p.id)">
          <span class="rank" :class="{ top: i < 3 }">{{ i + 1 }}</span>
          <img :src="p.mainImage" class="hot-img" />
          <div class="hot-info">
            <h4>{{ p.name }}</h4>
            <p>¥{{ p.price }} | 已售{{ p.sales }}</p>
          </div>
        </div>
      </div>
    </div>
    <section class="dalian-scene" aria-label="夏日大连城市插画">
      <img :src="base + 'images/dalian-summer.webp'" alt="夏日大连，一方城堡与星海湾跨海大桥" class="dalian-scene-img" />
      <div class="scene-cloud cloud-one"></div>
      <div class="scene-cloud cloud-two"></div>
      <span class="flying-gull gull-one">
        <svg viewBox="0 0 40 20" fill="none"><path d="M2 15Q10 4 20 14Q30 4 38 15" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"/></svg>
      </span>
      <span class="flying-gull gull-two">
        <svg viewBox="0 0 40 20" fill="none"><path d="M2 15Q10 4 20 14Q30 4 38 15" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"/></svg>
      </span>
      <div class="store-sign">镜界</div>
    </section>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { getHome } from '../../api'

const router = useRouter()
const carousels = ref([])
const announcements = ref([])
const categories = ref([])
const recommendProducts = ref([])
const hotProducts = ref([])

// 轮播图附加文案
const carouselData = {
  0: { badge: '旗舰新品', subtitle: '全球首款全画幅全局快门微单，120fps无黑屏连拍', price: '42,999' },
  1: { badge: '专业之选', subtitle: '4500万像素全画幅，8K RAW视频，五轴防抖', price: '24,999' },
  2: { badge: '航拍旗舰', subtitle: '三摄哈苏影像，43分钟续航，全向避障', price: '10,999' },
  3: { badge: '德系精工', subtitle: '6000万像素全画幅，28mm F1.7 Summilux', price: '42,999' },
  4: { badge: '镜头精选', subtitle: 'G大师二代远摄变焦，轻量化专业画质', price: '18,999' }
}

// 分类代表图片（使用本地商品图）
const categoryImages = {
  1: '/uploads/products/1.jpg',
  2: '/uploads/products/2.jpg',
  3: '/uploads/products/5.jpg',
  4: '/uploads/products/7.jpg',
  5: '/uploads/products/8.jpg',
  6: '/uploads/products/9.jpg',
  7: '/uploads/products/36.jpg',
  8: '/uploads/products/37.jpg',
  9: '/uploads/products/35.jpg',
  10: '/uploads/products/31.jpg',
  11: '/uploads/products/34.jpg',
  12: '/uploads/products/33.jpg',
  13: '/uploads/products/96.jpg',
  14: '/uploads/products/125.jpg',
  15: '/uploads/products/91.jpg',
  16: '/uploads/products/133.jpg',
  17: '/uploads/products/135.jpg',
  18: '/uploads/products/132.jpg',
  19: '/uploads/products/136.jpg'
}

const base = import.meta.env.BASE_URL

const getCatImage = (id) => (categoryImages[id] ? base + categoryImages[id].slice(1) : '')

const promoLayer = 'linear-gradient(95deg, rgba(8,12,22,0.97) 0%, rgba(8,12,22,0.88) 45%, rgba(8,12,22,0.62) 76%, rgba(8,12,22,0.34) 100%)'
const promoLayer2 = 'linear-gradient(95deg, rgba(4,20,38,0.97) 0%, rgba(6,32,58,0.88) 45%, rgba(6,34,62,0.62) 76%, rgba(6,34,62,0.34) 100%)'
const promoLeft = { backgroundImage: `${promoLayer}, url('${base}uploads/banner/promo-camera.jpg')` }
const promoRight = { backgroundImage: `${promoLayer2}, url('${base}uploads/banner/promo-lens.jpg')` }

const loadHome = async () => {
  try {
    const res = await getHome()
    carousels.value = res.data.carousels
    announcements.value = res.data.announcements
    categories.value = res.data.categories
    recommendProducts.value = res.data.recommendProducts
    hotProducts.value = res.data.hotProducts
  } catch (e) {}
}

const goProduct = (id) => router.push('/product/' + id)
const goCategory = (id) => router.push({ path: '/products', query: { categoryId: id } })
const goLink = (url) => { if (url) router.push(url) }
const scrollToMsg = () => router.push('/messages')

onMounted(loadHome)
</script>

<style scoped>
.home { max-width: 100%; margin: 0 auto; padding: 0; }

/* ===== B&H风格轮播图 ===== */
.hero-section {
  background: #fff;
  border-radius: 12px;
  overflow: hidden;
  margin-bottom: 20px;
  box-shadow: 0 2px 12px rgba(0,0,0,0.06);
}
.bh-carousel { border-radius: 12px; overflow: hidden; }
.bh-slide {
  width: 100%; height: 100%; cursor: pointer;
  background-size: cover; background-position: center;
  position: relative;
}
.bh-slide-overlay {
  position: absolute; inset: 0;
  background: linear-gradient(90deg, rgba(0,0,0,0.75) 0%, rgba(0,0,0,0.4) 50%, rgba(0,0,0,0.15) 100%);
}
.bh-slide-content {
  position: relative; z-index: 1;
  display: flex; align-items: center;
  height: 100%; padding: 0 96px; max-width: 1560px; margin: 0 auto;
}
.bh-slide-text { flex: 1; max-width: 560px; }
.bh-badge {
  display: inline-block; background: #0072ce; color: #fff;
  font-size: 13px; font-weight: 600; padding: 4px 14px;
  border-radius: 4px; margin-bottom: 16px; letter-spacing: 1px;
}
.bh-title {
  font-size: 38px; font-weight: 800; color: #fff;
  margin: 0 0 12px; line-height: 1.3;
}
.bh-subtitle {
  font-size: 16px; color: rgba(255,255,255,0.85); margin: 0 0 20px; line-height: 1.6;
}
.bh-price { font-size: 15px; color: rgba(255,255,255,0.7); margin: 0 0 40px; }
.bh-price-num { font-size: 32px; font-weight: 800; color: #fff; }
.bh-cta {
  display: inline-flex; align-items: center; gap: 6px;
  background: #0072ce; color: #fff; border: none;
  padding: 12px 32px; font-size: 16px; font-weight: 700;
  border-radius: 6px; cursor: pointer; transition: all 0.2s;
}
.bh-cta:hover { background: #005bb5; transform: translateY(-1px); box-shadow: 0 4px 12px rgba(0,114,206,0.3); }

/* 轮播图箭头样式 */
:deep(.el-carousel__arrow) {
  width: 48px; height: 48px; border-radius: 50%;
  background: rgba(255,255,255,0.15); border: 1px solid rgba(255,255,255,0.3);
  box-shadow: 0 2px 8px rgba(0,0,0,0.2);
  font-size: 18px; color: #fff;
}
:deep(.el-carousel__arrow:hover) {
  background: rgba(255,255,255,0.3); color: #fff; border-color: rgba(255,255,255,0.5);
}
:deep(.el-carousel__indicators--outside) { margin-top: 12px; }
:deep(.el-carousel__button) {
  width: 10px; height: 10px; border-radius: 50%;
  background: #c0c4cc; opacity: 1;
}
:deep(.el-carousel__indicator.is-active .el-carousel__button) {
  background: #0072ce; width: 28px; border-radius: 5px;
}

/* ===== 公告 ===== */
.notice-bar {
  display: flex; align-items: center; gap: 20px;
  background: #fff; border: 1px solid #ebeef5; border-radius: 10px;
  padding: 14px 20px; margin-bottom: 20px;
  box-shadow: 0 1px 4px rgba(15,23,42,0.04);
}
.notice-lead {
  display: inline-flex; align-items: center; gap: 7px;
  padding-right: 18px; border-right: 1px solid #e4e7ed; flex-shrink: 0;
}
.notice-lead-icon {
  width: 26px; height: 26px; border-radius: 7px;
  background: #ecf3ff; color: #0072ce;
  display: inline-flex; align-items: center; justify-content: center;
}
.notice-lead-text { font-size: 14px; font-weight: 700; color: #303133; letter-spacing: 2px; }
.notice-list {
  flex: 1; min-width: 0; display: flex; align-items: center;
  justify-content: flex-start; gap: 56px;
}
.notice-item {
  display: inline-flex; align-items: center; gap: 8px;
  font-size: 14px; color: #4b5563; white-space: nowrap;
}
.notice-item:hover .notice-title { color: #0072ce; }
.notice-dot { width: 5px; height: 5px; border-radius: 50%; background: #c0c4cc; flex-shrink: 0; }
.notice-dot.hot { background: #f56c6c; }
.notice-top {
  font-size: 11px; font-weight: 600; color: #f56c6c; line-height: 1;
  border: 1px solid #fbc4c4; background: #fef0f0;
  padding: 2px 6px; border-radius: 4px;
}
.notice-title { transition: color 0.2s; }
.notice-more {
  display: inline-flex; align-items: center; gap: 2px; flex-shrink: 0;
  font-size: 13px; color: #909399; cursor: pointer;
  padding-left: 18px; border-left: 1px solid #e4e7ed;
}
.notice-more:hover { color: #0072ce; }
.sep { color: #dcdfe6; margin: 0 10px; }

/* ===== B&H风格分类图标行 ===== */
.category-strip {
  display: flex; justify-content: space-between; gap: 8px;
  background: #fff; border-radius: 12px; padding: 24px 16px;
  margin-bottom: 20px; box-shadow: 0 2px 12px rgba(0,0,0,0.06);
  overflow-x: auto;
}
.cat-item {
  display: flex; flex-direction: column; align-items: center;
  cursor: pointer; min-width: 80px; transition: transform 0.2s;
}
.cat-item:hover { transform: translateY(-3px); }
.cat-img-wrap {
  width: 72px; height: 72px; border-radius: 50%;
  background: #f5f7fa; overflow: hidden;
  display: flex; align-items: center; justify-content: center;
  border: 2px solid transparent; transition: border-color 0.2s;
}
.cat-item:hover .cat-img-wrap { border-color: #0072ce; }
.cat-img { width: 85%; height: 85%; object-fit: contain; }
.cat-name {
  margin-top: 8px; font-size: 13px; color: #333;
  text-align: center; white-space: nowrap;
}

/* ===== 双栏促销横幅 ===== */
.promo-banners {
  display: grid; grid-template-columns: 1fr 1fr; gap: 16px;
  margin-bottom: 30px;
}
.promo-banner {
  display: flex; align-items: center; justify-content: flex-start;
  border-radius: 12px; padding: 32px 36px; cursor: pointer;
  transition: transform 0.2s, box-shadow 0.2s; overflow: hidden;
  min-height: 180px; text-align: left;
  background-repeat: no-repeat, no-repeat;
  background-size: cover, cover;
  background-position: center, center right;
}
.promo-banner:hover { transform: translateY(-2px); box-shadow: 0 6px 20px rgba(0,0,0,0.1); }
.promo-left {
  background-color: #0b1220;
  background-image: linear-gradient(95deg, rgba(8,12,22,0.97) 0%, rgba(8,12,22,0.88) 45%, rgba(8,12,22,0.62) 76%, rgba(8,12,22,0.34) 100%), url('/uploads/banner/promo-camera.jpg');
}
.promo-right {
  background-color: #07203a;
  background-image: linear-gradient(95deg, rgba(4,20,38,0.97) 0%, rgba(6,32,58,0.88) 45%, rgba(6,34,62,0.62) 76%, rgba(6,34,62,0.34) 100%), url('/uploads/banner/promo-lens.jpg');
}
.promo-text { color: #fff; }
.promo-tag {
  display: inline-block; background: rgba(255,255,255,0.2);
  font-size: 12px; padding: 3px 12px; border-radius: 4px;
  margin-bottom: 10px; letter-spacing: 1px;
}
.promo-text h3 { font-size: 24px; font-weight: 800; margin: 0 0 8px; }
.promo-text p { font-size: 14px; opacity: 0.85; margin: 0 0 14px; }
.promo-link {
  display: inline-flex; align-items: center; gap: 4px;
  font-size: 14px; font-weight: 600; color: #ffd700;
}

/* ===== 通用区块 ===== */
.section { margin-bottom: 30px; }
.section-title {
  font-size: 20px; font-weight: bold; color: #303133;
  border-left: 4px solid #0072ce; padding-left: 12px; margin-bottom: 16px;
}
.product-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; }
.product-card {
  background: #fff; border-radius: 8px; overflow: hidden; cursor: pointer;
  border: 1px solid #ebeef5; transition: all 0.3s;
}
.product-card:hover { box-shadow: 0 4px 16px rgba(0,0,0,0.12); transform: translateY(-2px); }
.product-img { width: 100%; height: 200px; overflow: hidden; background: #f5f7fa; }
.product-img img { width: 100%; height: 100%; object-fit: contain; padding: 10px; }
.product-info { padding: 12px; }
.product-name {
  font-size: 14px; color: #303133; margin-bottom: 6px;
  overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
}
.product-brand { font-size: 12px; color: #909399; margin-bottom: 8px; }
.product-bottom { display: flex; justify-content: space-between; align-items: center; }
.price { color: #f56c6c; font-size: 18px; font-weight: bold; }
.sales { font-size: 12px; color: #909399; }
.hot-list { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; }
.hot-item {
  display: flex; align-items: center; gap: 12px; background: #fff;
  padding: 12px; border-radius: 8px; border: 1px solid #ebeef5; cursor: pointer;
}
.hot-item:hover { box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
.rank {
  width: 28px; height: 28px; border-radius: 4px; background: #dcdfe6;
  color: #fff; text-align: center; line-height: 28px; font-weight: bold;
}
.rank.top { background: #f56c6c; }
.hot-img { width: 60px; height: 60px; object-fit: contain; border-radius: 4px; background: #f5f7fa; }
.hot-info h4 { font-size: 14px; margin-bottom: 4px; }
.hot-info p { font-size: 12px; color: #f56c6c; }

.dalian-scene {
  position: relative;
  width: 100%;
  aspect-ratio: 3046 / 774;
  margin-top: 36px;
  border-radius: 12px;
  overflow: hidden;
  background: #fff;
}
.dalian-scene-img {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center;
}
.store-sign {
  position: absolute;
  left: 49.245%;
  top: 74.225%;
  transform: translate(-50%, -50%);
  color: #fff;
  font-size: clamp(13px, 1.6vw, 24px);
  line-height: 1;
  font-weight: 800;
  letter-spacing: 0.18em;
  text-indent: 0.18em;
  text-shadow: 0 1px 4px rgba(0,0,0,0.25);
  pointer-events: none;
}
.scene-cloud {
  position: absolute;
  width: 112px;
  height: 24px;
  border-radius: 40px;
  background: rgba(255,255,255,0.34);
  filter: blur(2px);
  pointer-events: none;
}
.scene-cloud::before,
.scene-cloud::after {
  content: '';
  position: absolute;
  border-radius: 50%;
  background: inherit;
}
.scene-cloud::before { width: 46px; height: 46px; left: 20px; bottom: 0; }
.scene-cloud::after { width: 34px; height: 34px; right: 17px; bottom: 0; }
.cloud-one { top: 19%; left: 8%; animation: cloudDrift 14s ease-in-out infinite alternate; }
.cloud-two { top: 12%; right: 10%; transform: scale(0.72); animation: cloudDriftTwo 18s ease-in-out infinite alternate; }
.flying-gull {
  position: absolute;
  width: 30px;
  color: #c4cdd2;
  filter: drop-shadow(0 1px 1px rgba(31,101,130,0.25));
  pointer-events: none;
}
.flying-gull svg { display: block; width: 100%; }
.gull-one { top: 37%; left: -5%; animation: gullFly 24s linear infinite; }
.gull-two { top: 29%; left: -8%; width: 21px; animation: gullFly 31s linear 6s infinite; }
@keyframes cloudDrift {
  from { transform: translateX(-12px); }
  to { transform: translateX(38px); }
}
@keyframes cloudDriftTwo {
  from { transform: translateX(12px) scale(0.72); }
  to { transform: translateX(-36px) scale(0.72); }
}
@keyframes gullFly {
  0% { transform: translate(0, 8px) scale(0.85); opacity: 0; }
  8% { opacity: 0.9; }
  45% { transform: translate(48vw, -12px) scale(1); }
  90% { opacity: 0.85; }
  100% { transform: translate(105vw, 4px) scale(0.85); opacity: 0; }
}
@media (max-width: 900px) {
  .store-sign { font-size: 14px; }
}
@media (prefers-reduced-motion: reduce) {
  .scene-cloud, .flying-gull { animation: none; }
}
</style>
