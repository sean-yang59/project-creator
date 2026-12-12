import { buildApp } from './app'

const port = Number(process.env.PORT ?? 3000)
buildApp().listen({ port }, (err, address) => {
  if (err) {
    console.error(err)
    process.exit(1)
  }
  console.log(`__PROJECT_NAME__ listening on ${address}`)
})
