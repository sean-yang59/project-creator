import { Command } from 'commander'

export function buildProgram() {
  const program = new Command()
  program.name('__SLUG__').description('__PROJECT_NAME__').version('0.1.0')
  program.command('hello').description('打印问候').action(() => console.log('hello from __PROJECT_NAME__'))
  return program
}

if (process.argv[1]?.endsWith('index.ts') || process.argv[1]?.endsWith('index.js')) {
  buildProgram().parse()
}
