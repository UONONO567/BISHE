const DEMO = import.meta.env.VITE_DEMO === '1'
const BASE = import.meta.env.BASE_URL

const SOURCES = ['home', 'products', 'categories', 'announcements', 'brands']
const STORE_KEY = 'jingjie-demo-state-v2'

let cache = null
let state = null

const asset = (v) => (typeof v === 'string' && v.startsWith('/uploads/') ? BASE + v.slice(1) : v)

function walk(value) {
  if (Array.isArray(value)) return value.map(walk)
  if (value && typeof value === 'object') {
    const out = {}
    for (const k of Object.keys(value)) out[k] = walk(value[k])
    return out
  }
  return asset(value)
}

async function load() {
  if (cache) return cache
  const entries = await Promise.all(SOURCES.map(async (name) => {
    const res = await fetch(`${BASE}demo-data/${name}.json`)
    return [name, await res.json()]
  }))
  cache = Object.fromEntries(entries)
  return cache
}

const pad = (n) => String(n).padStart(2, '0')
const now = () => {
  const d = new Date()
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`
}
const day = (offset) => {
  const d = new Date(Date.now() - offset * 86400000)
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(10 + (offset % 6))}:${pad((offset * 7) % 60)}:00`
}

const buyers = [
  { id: 2, username: 'buyer', password: '123456', nickname: '刘成濠', phone: '138****6621', email: 'buyer@jingjie.demo', avatar: '', role: 0, status: 1, createTime: day(120) },
  { id: 3, username: 'linxiao', password: '123456', nickname: '林晓', phone: '139****8842', email: 'lin@jingjie.demo', avatar: '', role: 0, status: 1, createTime: day(96) },
  { id: 4, username: 'zhaoyun', password: '123456', nickname: '赵允', phone: '137****3390', email: 'zhao@jingjie.demo', avatar: '', role: 0, status: 1, createTime: day(71) },
  { id: 5, username: 'chenmo', password: '123456', nickname: '陈默', phone: '136****1177', email: 'chen@jingjie.demo', avatar: '', role: 0, status: 0, createTime: day(40) },
  { id: 11, username: 'merchant', password: '123456', nickname: '王掌柜', phone: '135****2201', email: 'shop@jingjie.demo', avatar: '', role: 1, status: 1, createTime: day(150) },
  { id: 12, username: 'shop2', password: '123456', nickname: '李经理', phone: '133****7788', email: 'shop2@jingjie.demo', avatar: '', role: 1, status: 1, createTime: day(88) },
  { id: 31, username: 'admin', password: '123456', nickname: '平台管理员', phone: '130****0001', email: 'admin@jingjie.demo', avatar: '', role: 2, status: 1, createTime: day(180) }
]

const shops = [
  { id: 1, userId: 11, shopName: '镜界摄影器材旗舰店', shopDesc: '相机、镜头、闪光灯一站式采购，正品行货，全国联保', auditStatus: 1, createTime: day(150) },
  { id: 2, userId: 12, shopName: '光影无人机专营店', shopDesc: '航拍无人机与手持云台，官方授权服务商', auditStatus: 1, createTime: day(88) },
  { id: 3, userId: 5, shopName: '青柠影像工作室', shopDesc: '主营二手镜头与影棚灯具，支持验货', auditStatus: 0, createTime: day(12) }
]

function seedProducts(raw) {
  return raw.map((p, i) => ({
    ...p,
    merchantId: i < 60 ? 1 : i < 100 ? 2 : 11,
    merchantName: i < 60 ? shops[0].shopName : i < 100 ? shops[1].shopName : '镜界摄影器材旗舰店',
    status: 1
  }))
}

function buildOrders(products) {
  const statuses = [3, 3, 2, 2, 1, 1, 0, 5]
  const receivers = ['刘成濠', '林晓', '赵允']
  const phones = ['138****6621', '139****8842', '137****3390']
  const regions = [
    '辽宁省 大连市 甘井子区 大连科技学院 3 号公寓',
    '浙江省 杭州市 西湖区 文三路 90 号 5 幢 302',
    '广东省 深圳市 南山区 科技园南路 18 号 A 座 1201'
  ]
  const orders = []
  const items = []
  let itemId = 1000
  statuses.forEach((status, idx) => {
    const p1 = products[idx * 3 % products.length]
    const p2 = products[(idx * 5 + 7) % products.length]
    const buyerIdx = idx % 3
    const oid = 9001 + idx
    const lines = idx % 2 === 0 ? [p1] : [p1, p2]
    let total = 0
    lines.forEach((p, li) => {
      const quantity = li === 0 ? 1 : 2
      total += Number(p.price) * quantity
      items.push({
        id: itemId++,
        orderId: oid,
        productId: p.id,
        productName: p.name,
        productImage: p.mainImage,
        price: p.price,
        quantity,
        reviewed: status === 3 && idx === 0
      })
    })
    orders.push({
      id: oid,
      orderNo: 'JJ2026' + (1120 + idx) + String(1000 + idx),
      userId: 2 + buyerIdx,
      buyerName: receivers[buyerIdx],
      totalAmount: Number(total.toFixed(2)),
      status,
      receiver: receivers[buyerIdx],
      phone: phones[buyerIdx],
      addressDetail: regions[buyerIdx],
      remark: idx === 4 ? '希望顺丰发货，包装多加点气泡膜' : '',
      createTime: day(30 - idx * 3),
      payTime: status >= 1 ? day(30 - idx * 3) : null,
      shipTime: status >= 2 ? day(28 - idx * 3) : null,
      receiveTime: status === 3 ? day(20 - idx * 3) : null
    })
  })
  return { orders, items }
}

function buildReviews(products) {
  const texts = [
    '机身做工很扎实，快门手感清脆，暗光对焦比预想中稳，配 24-70 一整天扫街毫无压力。',
    '包装很严实，三层气泡膜，镜头无划痕无灰，试拍了几张锐度确实到位，值得入手。',
    '客服响应很快，问清楚卡口和版本才下单，收到是国行带票，售后有保障。',
    '续航比上一代强不少，外出拍婚礼一整天两块电池够用，就是对焦声音略明显。',
    '画质满意，重量比想象中轻，挂机扫街一天不累，唯一缺点是遮光罩偏紧。',
    '发货速度快，第二天就到了，附件齐全，膜是自己贴的，整体体验不错。'
  ]
  const reviews = []
  let rid = 500
  products.slice(0, 24).forEach((p, i) => {
    const count = i % 3 === 0 ? 2 : 1
    for (let k = 0; k < count; k++) {
      reviews.push({
        id: rid++,
        productId: p.id,
        userId: 2 + ((i + k) % 3),
        userName: ['刘成濠', '林晓', '赵允'][(i + k) % 3],
        rating: 5 - ((i + k) % 2),
        content: texts[(i + k) % texts.length],
        reply: k === 0 && i % 4 === 0 ? '感谢支持，使用中有任何问题随时联系在线客服～' : '',
        createTime: day(18 - (i % 12)),
        merchantId: p.merchantId
      })
    }
  })
  return reviews
}

function seed(core) {
  const products = seedProducts(core.products)
  const categories = core.categories
  const { orders, items } = buildOrders(products)
  const reviews = buildReviews(products)
  const payload = {
    products,
    categories,
    carousels: core.home.carousels,
    announcements: core.announcements,
    brands: core.brands,
    home: core.home,
    users: buyers.map((u) => ({ ...u })),
    shops: shops.map((s) => ({ ...s })),
    orders,
    orderItems: items,
    reviews,
    addresses: [
      { id: 1, userId: 2, receiver: '刘成濠', phone: '138****6621', province: '辽宁省', city: '大连市', district: '甘井子区', detail: '大连科技学院 3 号公寓 512', isDefault: 1 },
      { id: 2, userId: 2, receiver: '刘成濠', phone: '138****6621', province: '浙江省', city: '杭州市', district: '西湖区', detail: '文三路 90 号 5 幢 302', isDefault: 0 }
    ],
    cart: [
      { id: 1, userId: 2, productId: products[3].id, quantity: 1 },
      { id: 2, userId: 2, productId: products[8].id, quantity: 2 }
    ],
    messages: [
      { id: 1, userId: 2, content: '想问下 Sony A9 III 近期还有没有活动价？', reply: '您好，本周下单赠送 128G 高速卡一张，详情可咨询客服。', replyTime: day(6), createTime: day(8) },
      { id: 2, userId: 2, content: '发票可以开公司抬头吗？', reply: '', replyTime: '', createTime: day(3) },
      { id: 3, userId: 3, content: '镜头支持以旧换新吗？', reply: '', replyTime: '', createTime: day(2) }
    ],
    returns: [
      { id: 1, orderId: 9007, userId: 2, reason: '收到货后发现遮光罩有轻微磕碰，申请退货', status: 0, remark: '', createTime: day(1) }
    ]
  }
  return payload
}

function restore(payload) {
  try {
    const raw = localStorage.getItem(STORE_KEY)
    if (!raw) return payload
    const saved = JSON.parse(raw)
    return {
      ...payload,
      cart: saved.cart || payload.cart,
      orders: saved.orders || payload.orders,
      orderItems: saved.orderItems || payload.orderItems,
      addresses: saved.addresses || payload.addresses,
      messages: saved.messages || payload.messages,
      reviews: saved.reviews || payload.reviews,
      returns: saved.returns || payload.returns,
      products: saved.products || payload.products,
      carousels: saved.carousels || payload.carousels,
      announcements: saved.announcements || payload.announcements,
      categories: saved.categories || payload.categories,
      users: saved.users || payload.users,
      shops: saved.shops || payload.shops
    }
  } catch (e) {
    return payload
  }
}

function persist() {
  try {
    localStorage.setItem(STORE_KEY, JSON.stringify({
      cart: state.cart,
      orders: state.orders,
      orderItems: state.orderItems,
      addresses: state.addresses,
      messages: state.messages,
      reviews: state.reviews,
      returns: state.returns,
      products: state.products,
      carousels: state.carousels,
      announcements: state.announcements,
      categories: state.categories,
      users: state.users,
      shops: state.shops
    }))
  } catch (e) { }
}

async function ensure() {
  if (state) return state
  const core = await load()
  state = restore(walk(seed(core)))
  return state
}

const ok = (data = null, message = '操作成功') => ({ code: 200, message, data })
const fail = (message) => ({ code: 500, message, data: null })

function currentUser() {
  try {
    const raw = localStorage.getItem('user')
    if (!raw) return null
    return JSON.parse(raw)
  } catch (e) {
    return null
  }
}

function userOf(id) {
  return state.users.find((u) => u.id === id) || state.users[0]
}

function productOf(id) {
  return state.products.find((p) => String(p.id) === String(id))
}

function withProduct(line) {
  return { cart: { id: line.id, quantity: line.quantity }, product: productOf(line.productId) }
}

function orderBundle(order) {
  return {
    order,
    buyerName: order.buyerName,
    items: state.orderItems.filter((i) => i.orderId === order.id)
  }
}

function filterOrders(list, status) {
  if (status === undefined || status === null || status === '') return list
  return list.filter((o) => String(o.status) === String(status))
}

function createOrder(userId, receiver, phone, addressDetail, remark, lines) {
  const id = 9000 + state.orders.length + 100
  let total = 0
  lines.forEach((l) => {
    const p = productOf(l.productId)
    const quantity = l.quantity || 1
    total += Number(p.price) * quantity
    state.orderItems.push({
      id: 5000 + state.orderItems.length,
      orderId: id,
      productId: p.id,
      productName: p.name,
      productImage: p.mainImage,
      price: p.price,
      quantity,
      reviewed: false
    })
    p.sales = (p.sales || 0) + quantity
    p.stock = Math.max(0, (p.stock || 0) - quantity)
  })
  const order = {
    id,
    orderNo: 'JJ' + new Date().getFullYear() + String(id),
    userId,
    buyerName: receiver,
    totalAmount: Number(total.toFixed(2)),
    status: 0,
    receiver,
    phone,
    addressDetail,
    remark: remark || '',
    createTime: now(),
    payTime: null,
    shipTime: null,
    receiveTime: null
  }
  state.orders.unshift(order)
  return order
}

function dashboard(merchantId) {
  const mine = new Set(state.products.filter((p) => p.merchantId === merchantId).map((p) => p.id))
  const orderIds = new Set(state.orderItems.filter((i) => mine.has(i.productId)).map((i) => i.orderId))
  const orders = state.orders.filter((o) => orderIds.has(o.id))
  const paid = orders.filter((o) => o.status >= 1 && o.status !== 4)
  const top = state.products
    .filter((p) => p.merchantId === merchantId)
    .sort((a, b) => (b.sales || 0) - (a.sales || 0))
    .slice(0, 8)
    .map((p) => ({ name: p.name, price: p.price, stock: p.stock, sales: p.sales }))
  return {
    totalSales: Number(paid.reduce((s, o) => s + Number(o.totalAmount), 0).toFixed(2)),
    orderCount: orders.length,
    pendingShip: orders.filter((o) => o.status === 1).length,
    productCount: mine.size,
    topProducts: top
  }
}

function sortProducts(list, sort) {
  const arr = [...list]
  if (sort === 'price_asc') arr.sort((a, b) => a.price - b.price)
  else if (sort === 'price_desc') arr.sort((a, b) => b.price - a.price)
  else if (sort === 'newest') arr.sort((a, b) => (a.id > b.id ? -1 : 1))
  else arr.sort((a, b) => (b.sales || 0) - (a.sales || 0))
  return arr
}

function route(config) {
  const method = (config.method || 'get').toUpperCase()
  const url = (config.url || '').split('?')[0].replace(/\/$/, '')
  const params = config.params || {}
  const body = typeof config.data === 'string' ? JSON.parse(config.data || '{}') : (config.data || {})
  const user = currentUser()
  const buyerId = user && user.role === 0 ? Number(user.userId) : 2
  const myShop = user && user.role === 1 ? (state.shops.find((s) => s.userId === Number(user.userId)) || state.shops[0]) : state.shops[0]

  if (url === '/api/auth/login' && method === 'POST') {
    const found = state.users.find((u) => u.username === body.username && u.password === (body.password || '123456'))
    if (!found) return fail('用户名或密码错误')
    if (found.status === 0) return fail('该账号已被封禁')
    if (found.role === 1) {
      const shop = state.shops.find((s) => s.userId === found.id)
      if (shop && shop.auditStatus === 0) return fail('店铺正在审核中，请耐心等待')
    }
    return ok({
      token: 'demo-token-' + found.id,
      userId: found.id,
      username: found.username,
      nickname: found.nickname,
      avatar: found.avatar,
      role: found.role
    })
  }

  if ((url === '/api/auth/register' || url === '/api/auth/merchant/register') && method === 'POST') {
    const id = 100 + state.users.length
    state.users.push({
      id,
      username: body.username || 'user' + id,
      password: body.password || '123456',
      nickname: body.nickname || body.username || '新用户',
      phone: body.phone || '',
      email: body.email || '',
      avatar: '',
      role: url.includes('merchant') ? 1 : 0,
      status: 1,
      createTime: now()
    })
    if (url.includes('merchant')) {
      state.shops.push({
        id: state.shops.length + 1,
        userId: id,
        shopName: body.shopName || '新店铺',
        shopDesc: body.shopDesc || '',
        auditStatus: 0,
        createTime: now()
      })
    }
    persist()
    return ok(null, '注册成功，请登录')
  }

  if (url === '/api/public/home') {
    const home = state.home
    return ok({
      ...home,
      carousels: state.carousels,
      categories: state.categories,
      announcements: state.announcements,
      recommendProducts: home.recommendProducts.map((p) => ({ ...p, ...(productOf(p.id) || {}) })),
      hotProducts: home.hotProducts.map((p) => ({ ...p, ...(productOf(p.id) || {}) }))
    })
  }

  if (url === '/api/public/categories') return ok(state.categories)
  if (url === '/api/public/brands') return ok(state.brands)
  if (url === '/api/public/announcements') return ok(state.announcements)

  if (url === '/api/public/products') {
    const page = Number(params.page || 1)
    const size = Number(params.size || 12)
    let list = state.products.filter((p) => p.status === 1)
    if (params.categoryId) list = list.filter((p) => String(p.categoryId) === String(params.categoryId))
    if (params.keyword) {
      const kw = String(params.keyword).trim().toLowerCase()
      list = list.filter((p) => [p.name, p.brand, p.model, p.description].join(' ').toLowerCase().includes(kw))
    }
    if (params.brand) list = list.filter((p) => p.brand === params.brand)
    const sorted = sortProducts(list, params.sort)
    return ok({
      total: sorted.length,
      size,
      page,
      list: sorted.slice((page - 1) * size, page * size)
    })
  }

  const detail = url.match(/^\/api\/public\/product\/(\d+)$/)
  if (detail) {
    const p = productOf(detail[1])
    if (!p) return fail('商品不存在')
    return ok({
      product: p,
      reviews: state.reviews.filter((r) => String(r.productId) === String(p.id))
    })
  }

  if (url === '/api/buyer/profile') {
    if (method === 'PUT') {
      const u = state.users.find((x) => x.id === buyerId)
      if (u) Object.assign(u, body)
      persist()
      return ok(null, '保存成功')
    }
    const u = state.users.find((x) => x.id === buyerId) || state.users[0]
    return ok({ ...u })
  }

  if (url === '/api/buyer/password' || url === '/api/merchant/password') return ok(null, '密码修改成功')

  if (url === '/api/buyer/addresses') return ok(state.addresses.filter((a) => a.userId === buyerId))
  if (url === '/api/buyer/address' && method === 'POST') {
    const item = { ...body, id: Date.now() % 100000, userId: buyerId }
    state.addresses.push(item)
    persist()
    return ok(item, '新增成功')
  }
  const addr = url.match(/^\/api\/buyer\/address\/(\d+)$/)
  if (addr) {
    const id = Number(addr[1])
    if (method === 'PUT') {
      const item = state.addresses.find((a) => a.id === id)
      if (item) Object.assign(item, body)
      persist()
      return ok(item, '保存成功')
    }
    state.addresses = state.addresses.filter((a) => a.id !== id)
    persist()
    return ok(null, '删除成功')
  }

  if (url === '/api/buyer/cart') {
    if (method === 'POST') {
      const exist = state.cart.find((c) => c.userId === buyerId && String(c.productId) === String(body.productId))
      if (exist) exist.quantity += body.quantity || 1
      else state.cart.push({ id: Date.now() % 100000, userId: buyerId, productId: body.productId, quantity: body.quantity || 1 })
      persist()
      return ok(null, '已加入购物车')
    }
    return ok(state.cart.filter((c) => c.userId === buyerId).map(withProduct))
  }
  const cartItem = url.match(/^\/api\/buyer\/cart\/(\d+)$/)
  if (cartItem) {
    const id = Number(cartItem[1])
    if (method === 'PUT') {
      const item = state.cart.find((c) => c.id === id)
      if (item) item.quantity = body.quantity
      persist()
      return ok(null, '已更新')
    }
    state.cart = state.cart.filter((c) => c.id !== id)
    persist()
    return ok(null, '已删除')
  }

  if (url === '/api/buyer/order/checkout' && method === 'POST') {
    const ids = body.cartIds || []
    const lines = state.cart.filter((c) => ids.includes(c.id))
    if (!lines.length) return fail('请选择商品')
    const addr0 = state.addresses.find((a) => a.id === body.addressId) || state.addresses[0]
    const order = createOrder(buyerId, addr0.receiver, addr0.phone, `${addr0.province}${addr0.city}${addr0.district}${addr0.detail}`, body.remark, lines)
    state.cart = state.cart.filter((c) => !ids.includes(c.id))
    persist()
    return ok(order, '下单成功')
  }

  if (url === '/api/buyer/order/buy-now' && method === 'POST') {
    const addr0 = state.addresses.find((a) => a.id === body.addressId) || state.addresses[0]
    const order = createOrder(buyerId, addr0.receiver, addr0.phone, `${addr0.province}${addr0.city}${addr0.district}${addr0.detail}`, body.remark, [{ productId: body.productId, quantity: body.quantity || 1 }])
    persist()
    return ok(order, '下单成功')
  }

  if (url === '/api/buyer/orders') {
    const mine = state.orders.filter((o) => o.userId === buyerId)
    return ok(filterOrders(mine, params.status).map(orderBundle))
  }

  const buyerOrder = url.match(/^\/api\/buyer\/order\/(\d+)(\/[a-z-]+)?$/)
  if (buyerOrder) {
    const id = Number(buyerOrder[1])
    const action = buyerOrder[2] || ''
    const order = state.orders.find((o) => o.id === id)
    if (!order) return fail('订单不存在')
    if (action === '' ) return ok(orderBundle(order))
    if (action === '/pay') {
      order.status = 1
      order.payTime = now()
    } else if (action === '/cancel') {
      order.status = 4
    } else if (action === '/confirm') {
      order.status = 3
      order.receiveTime = now()
    } else if (action === '/review') {
      const line = state.orderItems.find((i) => i.orderId === id)
      state.reviews.unshift({
        id: Date.now() % 100000,
        productId: line ? line.productId : state.products[0].id,
        userId: buyerId,
        userName: (user && user.nickname) || '匿名用户',
        rating: body.rating || 5,
        content: body.content || '',
        reply: '',
        createTime: now(),
        merchantId: 1
      })
      if (line) line.reviewed = true
    } else if (action === '/return') {
      state.returns.unshift({
        id: state.returns.length + 1,
        orderId: id,
        userId: buyerId,
        reason: body.reason || '',
        status: 0,
        remark: '',
        createTime: now()
      })
      order.status = 5
    }
    persist()
    return ok(null, '操作成功')
  }

  if (url === '/api/buyer/messages') return ok(state.messages.filter((m) => m.userId === buyerId))
  if (url === '/api/buyer/message' && method === 'POST') {
    state.messages.unshift({
      id: Date.now() % 100000,
      userId: buyerId,
      content: body.content,
      reply: '',
      replyTime: '',
      createTime: now()
    })
    persist()
    return ok(null, '留言已提交')
  }

  if (url === '/api/merchant/dashboard') return ok(dashboard(myShop.id))
  if (url === '/api/merchant/info') {
    if (method === 'PUT') {
      const shop = state.shops.find((s) => s.id === myShop.id)
      if (shop) {
        shop.shopName = body.shopName || shop.shopName
        shop.shopDesc = body.shopDesc || shop.shopDesc
      }
      const u = state.users.find((x) => x.id === shop.userId)
      if (u) {
        u.nickname = body.nickname || u.nickname
        u.phone = body.phone || u.phone
      }
      persist()
      return ok(null, '保存成功')
    }
    const u = state.users.find((x) => x.id === myShop.userId) || state.users[0]
    return ok({ user: { ...u }, merchant: { ...myShop } })
  }

  if (url === '/api/merchant/products') return ok(state.products.filter((p) => p.merchantId === myShop.id))
  if (url === '/api/merchant/product' && method === 'POST') {
    const item = {
      ...body,
      id: 9000 + state.products.length,
      merchantId: myShop.id,
      sales: 0,
      status: body.status === 0 ? 0 : 1,
      createTime: now()
    }
    state.products.unshift(item)
    persist()
    return ok(item, '新增成功')
  }
  const mProduct = url.match(/^\/api\/merchant\/product\/(\d+)$/)
  if (mProduct) {
    const id = Number(mProduct[1])
    if (method === 'PUT') {
      const item = productOf(id)
      if (item) Object.assign(item, body)
      persist()
      return ok(null, '保存成功')
    }
    state.products = state.products.filter((p) => p.id !== id)
    persist()
    return ok(null, '删除成功')
  }

  if (url === '/api/merchant/orders') {
    const mine = new Set(state.products.filter((p) => p.merchantId === myShop.id).map((p) => p.id))
    const ids = new Set(state.orderItems.filter((i) => mine.has(i.productId)).map((i) => i.orderId))
    const list = state.orders.filter((o) => ids.has(o.id))
    return ok(filterOrders(list, params.status).map(orderBundle))
  }

  const mOrder = url.match(/^\/api\/merchant\/order\/(\d+)(\/ship)?$/)
  if (mOrder) {
    const order = state.orders.find((o) => o.id === Number(mOrder[1]))
    if (!order) return fail('订单不存在')
    if (mOrder[2]) {
      order.status = 2
      order.shipTime = now()
      persist()
      return ok(null, '发货成功')
    }
    return ok(orderBundle(order))
  }

  if (url === '/api/merchant/returns') {
    return ok(state.returns.map((r) => ({ returnRequest: r, order: state.orders.find((o) => o.id === r.orderId) || {} })))
  }
  const mReturn = url.match(/^\/api\/merchant\/return\/(\d+)$/)
  if (mReturn) {
    const r = state.returns.find((x) => x.id === Number(mReturn[1]))
    if (r) {
      r.status = body.action === 1 ? 1 : 2
      r.remark = body.remark || ''
      if (body.action === 1) {
        const order = state.orders.find((o) => o.id === r.orderId)
        if (order) order.status = 6
      }
      persist()
    }
    return ok(null, '处理成功')
  }

  if (url === '/api/merchant/reviews') {
    return ok(state.reviews.map((r) => ({
      review: r,
      product: productOf(r.productId) || state.products[0],
      userName: r.userName
    })))
  }
  const mReview = url.match(/^\/api\/merchant\/review\/(\d+)\/reply$/)
  if (mReview) {
    const r = state.reviews.find((x) => x.id === Number(mReview[1]))
    if (r) r.reply = body.reply
    persist()
    return ok(null, '回复成功')
  }

  if (url === '/api/admin/users') {
    let list = state.users.filter((u) => u.role === 0)
    if (params.keyword) {
      const kw = String(params.keyword).toLowerCase()
      list = list.filter((u) => [u.username, u.nickname, u.phone, u.email].join(' ').toLowerCase().includes(kw))
    }
    return ok(list)
  }
  const aUser = url.match(/^\/api\/admin\/user\/(\d+)\/(reset-password|status)$/)
  if (aUser) {
    const u = state.users.find((x) => x.id === Number(aUser[1]))
    if (u && aUser[2] === 'status') u.status = body.status
    persist()
    return ok(null, '操作成功')
  }

  if (url === '/api/admin/merchants') {
    let list = state.shops.map((s) => ({ merchant: s, user: userOf(s.userId) }))
    if (params.auditStatus !== undefined && params.auditStatus !== null && params.auditStatus !== '') {
      list = list.filter((x) => String(x.merchant.auditStatus) === String(params.auditStatus))
    }
    return ok(list)
  }
  const aMerchant = url.match(/^\/api\/admin\/merchant\/(\d+)(\/[a-z]+)?$/)
  if (aMerchant) {
    const id = Number(aMerchant[1])
    const shop = state.shops.find((s) => s.id === id)
    const action = aMerchant[2] || ''
    if (action === '/audit' && shop) shop.auditStatus = body.status
    if (action === '/status' && shop) {
      const u = state.users.find((x) => x.id === shop.userId)
      if (u) u.status = body.status
    }
    if (method === 'DELETE') state.shops = state.shops.filter((s) => s.id !== id)
    persist()
    return ok(null, '操作成功')
  }

  if (url === '/api/admin/categories') return ok(state.categories)
  if (url === '/api/admin/category' && method === 'POST') {
    const item = { ...body, id: Math.max(...state.categories.map((c) => c.id)) + 1 }
    state.categories.push(item)
    persist()
    return ok(item, '新增成功')
  }
  const aCategory = url.match(/^\/api\/admin\/category\/(\d+)$/)
  if (aCategory) {
    const id = Number(aCategory[1])
    if (method === 'PUT') {
      const item = state.categories.find((c) => c.id === id)
      if (item) Object.assign(item, body)
      persist()
      return ok(null, '保存成功')
    }
    state.categories = state.categories.filter((c) => c.id !== id)
    persist()
    return ok(null, '删除成功')
  }

  if (url === '/api/admin/messages') {
    return ok(state.messages.map((m) => ({ message: m, userName: userOf(m.userId).nickname })))
  }
  const aMessage = url.match(/^\/api\/admin\/message\/(\d+)(\/reply)?$/)
  if (aMessage) {
    const id = Number(aMessage[1])
    if (aMessage[2]) {
      const m = state.messages.find((x) => x.id === id)
      if (m) {
        m.reply = body.reply
        m.replyTime = now()
      }
    } else {
      state.messages = state.messages.filter((m) => m.id !== id)
    }
    persist()
    return ok(null, '操作成功')
  }

  if (url === '/api/admin/carousels') return ok(state.carousels)
  if (url === '/api/admin/carousel' && method === 'POST') {
    const item = { ...body, id: Math.max(...state.carousels.map((c) => c.id)) + 1 }
    state.carousels.push(item)
    persist()
    return ok(item, '新增成功')
  }
  const aCarousel = url.match(/^\/api\/admin\/carousel\/(\d+)$/)
  if (aCarousel) {
    const id = Number(aCarousel[1])
    if (method === 'PUT') {
      const item = state.carousels.find((c) => c.id === id)
      if (item) Object.assign(item, body)
      persist()
      return ok(null, '保存成功')
    }
    state.carousels = state.carousels.filter((c) => c.id !== id)
    persist()
    return ok(null, '删除成功')
  }

  if (url === '/api/admin/announcements') return ok(state.announcements)
  if (url === '/api/admin/announcement' && method === 'POST') {
    const item = { ...body, id: Math.max(...state.announcements.map((a) => a.id)) + 1, createTime: now() }
    state.announcements.unshift(item)
    persist()
    return ok(item, '新增成功')
  }
  const aAnnouncement = url.match(/^\/api\/admin\/announcement\/(\d+)$/)
  if (aAnnouncement) {
    const id = Number(aAnnouncement[1])
    if (method === 'PUT') {
      const item = state.announcements.find((a) => a.id === id)
      if (item) Object.assign(item, body)
      persist()
      return ok(null, '保存成功')
    }
    state.announcements = state.announcements.filter((a) => a.id !== id)
    persist()
    return ok(null, '删除成功')
  }

  if (url === '/api/admin/products') return ok(state.products)

  if (url === '/api/buyer/order/checkout' && method === 'GET') return ok(null)

  return ok(Array.isArray(body) ? [] : null)
}

export function installDemo(request) {
  request.defaults.adapter = async (config) => {
    await ensure()
    await new Promise((r) => setTimeout(r, 120))
    let payload
    try {
      payload = route(config)
    } catch (e) {
      payload = fail(e.message || '演示环境请求失败')
    }
    return {
      data: payload,
      status: 200,
      statusText: 'OK',
      headers: {},
      config,
      request: {}
    }
  }

  window.addEventListener('error', (e) => {
    const el = e.target
    if (el && el.tagName === 'IMG' && !el.dataset.fallback) {
      el.dataset.fallback = '1'
      el.src = BASE + 'uploads/products/1.jpg'
    }
  }, true)
}

export { DEMO }