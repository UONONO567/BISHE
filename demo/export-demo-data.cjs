const fs = require('fs')
const path = require('path')

const BASE = 'https://bishe-production.up.railway.app'
const outDir = process.argv[2]
const root = path.join(__dirname, '..')
const uploadsSrc = path.join(root, 'backend', 'uploads')
const uploadsOut = path.join(outDir, 'uploads')
const dataDir = path.join(outDir, 'demo-data')

function copyDir(src, dest) {
  fs.mkdirSync(dest, { recursive: true })
  for (const e of fs.readdirSync(src, { withFileTypes: true })) {
    const s = path.join(src, e.name)
    const d = path.join(dest, e.name)
    if (e.isDirectory()) copyDir(s, d)
    else fs.copyFileSync(s, d)
  }
}

async function getJson(url) {
  const res = await fetch(url)
  if (!res.ok) throw new Error(url + ' -> ' + res.status)
  return res.json()
}

function dedupe(list) {
  const map = new Map()
  for (const p of list) {
    const key = (p.name || '').trim() + '|' + (p.brand || '')
    const old = map.get(key)
    if (!old || (p.sales || 0) > (old.sales || 0)) map.set(key, p)
  }
  return [...map.values()].sort((a, b) => (b.sales || 0) - (a.sales || 0))
}

async function main() {
  if (fs.existsSync(uploadsOut)) fs.rmSync(uploadsOut, { recursive: true, force: true })
  copyDir(uploadsSrc, uploadsOut)
  fs.mkdirSync(dataDir, { recursive: true })

  const productFiles = new Set(fs.readdirSync(path.join(uploadsSrc, 'products')))
  const carouselFiles = fs.readdirSync(path.join(uploadsSrc, 'carousel'))
  const hasLocal = (p) => !!p && p.startsWith('/uploads/') && productFiles.has(p.split('/').pop())

  const home = (await getJson(BASE + '/api/public/home')).data
  const categories = (await getJson(BASE + '/api/public/categories')).data
  const announcements = (await getJson(BASE + '/api/public/announcements')).data
  let brands = []
  try { brands = (await getJson(BASE + '/api/public/brands')).data } catch (e) { brands = [] }

  let all = []
  for (let page = 1; page <= 6; page++) {
    const r = (await getJson(`${BASE}/api/public/products?page=${page}&size=100`)).data
    all = all.concat(r.list || [])
    if (!r.list || r.list.length < 100) break
  }
  const products = dedupe(all)

  for (const p of products) {
    let img = p.mainImage
    if (!hasLocal(img) && productFiles.has(p.id + '.jpg')) img = '/uploads/products/' + p.id + '.jpg'
    if (!hasLocal(img)) {
      const sameCat = products.find(x => x.categoryId === p.categoryId && hasLocal(x.mainImage))
      img = sameCat ? sameCat.mainImage : '/uploads/products/1.jpg'
    }
    p.mainImage = img
    p.images = JSON.stringify([img])
  }

  const carousels = (home.carousels || []).map((c, i) => ({
    ...c,
    imageUrl: '/uploads/carousel/' + carouselFiles[i % carouselFiles.length]
  }))

  const pickHome = (list) => (list || []).map(r => {
    const hit = products.find(x => x.id === r.id) || products.find(x => x.name === r.name)
    return { ...r, mainImage: hit ? hit.mainImage : products[0].mainImage }
  })

  const localHome = {
    ...home,
    carousels,
    recommendProducts: pickHome(home.recommendProducts),
    hotProducts: pickHome(home.hotProducts),
    categories
  }

  fs.writeFileSync(path.join(dataDir, 'home.json'), JSON.stringify(localHome))
  fs.writeFileSync(path.join(dataDir, 'products.json'), JSON.stringify(products))
  fs.writeFileSync(path.join(dataDir, 'categories.json'), JSON.stringify(categories))
  fs.writeFileSync(path.join(dataDir, 'announcements.json'), JSON.stringify(announcements))
  fs.writeFileSync(path.join(dataDir, 'brands.json'), JSON.stringify(brands))

  const keep = new Set()
  const addName = (p) => {
    if (typeof p === 'string' && p.startsWith('/uploads/products/')) keep.add(p.split('/').pop())
  }
  products.forEach((p) => addName(p.mainImage))
  localHome.recommendProducts.forEach((p) => addName(p.mainImage))
  localHome.hotProducts.forEach((p) => addName(p.mainImage))
  for (let i = 1; i <= 19; i++) keep.add(i + '.jpg')

  const productDir = path.join(uploadsOut, 'products')
  let removed = 0
  for (const f of fs.readdirSync(productDir)) {
    if (!keep.has(f)) {
      fs.unlinkSync(path.join(productDir, f))
      removed++
    }
  }

  const sum = (d) => fs.readdirSync(d, { withFileTypes: true }).reduce((s, e) => {
    const f = path.join(d, e.name)
    return s + (e.isDirectory() ? sum(f) : fs.statSync(f).size)
  }, 0)

  console.log(JSON.stringify({
    products: products.length,
    uploadsMB: +(sum(uploadsOut) / 1024 / 1024).toFixed(1),
    categories: categories.length,
    carousels: carousels.length,
    recommend: localHome.recommendProducts.length,
    hot: localHome.hotProducts.length
  }))
}

main().catch(e => { console.error(e.stack || e.message); process.exit(1) })