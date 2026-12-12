import { describe, it, expect } from 'vitest'
import { buildProgram } from './index'

describe('CLI', () => {
  it('占位测试：程序可构造', () => {
    expect(buildProgram().name()).toBe('__SLUG__')
  })
})
