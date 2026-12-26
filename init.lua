local require = require

require("core.option")
require("core.environment")
require("core.autocmd")
require("core.keymap").setup()
require("core.bootstrap").boot()
