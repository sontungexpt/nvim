local require = require

require("core.environment")
require("core.option")
require("core.autocmd")
require("core.keymap").setup()
require("core.bootstrap").boot()
