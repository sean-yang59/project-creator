import { describe, it, expect } from 'vitest'
import { buildApp } from './app'

describe('GET /hello', () => {
  it('返回默认问候', async () => {
    const app = buildApp()
    const res = await app.inject({ method: 'GET', url: '/hello' })
    expect(res.statusCode).toBe(200)
    expect(res.json()).toEqual({ message: 'hello, world' })
  })
})
