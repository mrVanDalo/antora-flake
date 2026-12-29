'use strict'

const fileSystem = require('node:fs')

const pagesDirectory = 'build/generated/modules/ROOT/pages'

fileSystem.mkdirSync(pagesDirectory, { recursive: true })
fileSystem.writeFileSync(`${pagesDirectory}/generated.adoc`, '= Generated Page\n\nCollected content.\n')
