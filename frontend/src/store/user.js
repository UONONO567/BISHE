import { defineStore } from 'pinia'

export const useUserStore = defineStore('user', {
  state: () => ({
    token: localStorage.getItem('token') || '',
    userId: localStorage.getItem('userId') || null,
    username: localStorage.getItem('username') || '',
    nickname: localStorage.getItem('nickname') || '',
    avatar: localStorage.getItem('avatar') || '',
    role: parseInt(localStorage.getItem('role') ?? '-1')
  }),
  actions: {
    setUserInfo(data) {
      this.token = data.token
      this.userId = data.userId
      this.username = data.username
      this.nickname = data.nickname
      this.avatar = data.avatar
      this.role = data.role
      localStorage.setItem('token', data.token)
      localStorage.setItem('userId', data.userId)
      localStorage.setItem('username', data.username)
      localStorage.setItem('nickname', data.nickname)
      localStorage.setItem('avatar', data.avatar || '')
      localStorage.setItem('role', data.role)
    },
    logout() {
      this.token = ''
      this.userId = null
      this.username = ''
      this.nickname = ''
      this.avatar = ''
      this.role = -1
      ;['token', 'userId', 'username', 'nickname', 'avatar', 'role'].forEach(k => localStorage.removeItem(k))
    }
  }
})
