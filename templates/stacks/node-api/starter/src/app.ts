import Fastify from 'fastify'
import { z } from 'zod'

export function buildApp() {
  const app = Fastify()
  const HelloQuery = z.object({ name: z.string().default('world') })

  app.get('/hello', async (request) => {
    const { name } = HelloQuery.parse(request.query)
    return { message: `hello, ${name}` }
  })
  return app
}
