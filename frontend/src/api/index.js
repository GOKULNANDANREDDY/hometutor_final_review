import axios from 'axios'

// Use environment variable if available (set at build time for Vite)
// Fallback to relative path for production, or localhost for development
const getApiBase = () => {
  // For local development
  if (import.meta.env.DEV) {
    return 'http://localhost:1202'
  }
  // Production: use backend NodePort service directly
  return 'http://localhost:30120'
}

export const API_BASE = getApiBase()
export const api = axios.create({ baseURL: API_BASE })

api.interceptors.request.use(cfg => {
  try{
    const u = JSON.parse(localStorage.getItem('user'))
    if(u?.token){ cfg.headers = cfg.headers || {}; cfg.headers.Authorization = 'Bearer '+u.token }
  }catch(e){}
  return cfg
})

export default api
