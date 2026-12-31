local ok, jdtls = pcall(require, "jdtls")
if not ok then return end

local uv = vim.uv
local fs = vim.fs
local bufnr = vim.api.nvim_get_current_buf()
local bufname = vim.api.nvim_buf_get_name(bufnr)

-- Skip virtual/empty buffers early (jdt://, fugitive://, unnamed, ...)
if bufname == "" or bufname:match("^%a[%w+.-]*://") then return end

-- ============================================================
-- Root detection
-- Priority: wrapper/settings (multi-module root) > .git > single-module marker
-- ============================================================
local root_dir = fs.root(bufnr, { "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts" })
	or fs.root(bufnr, { ".git" })
	or fs.root(bufnr, { "pom.xml", "build.gradle", "build.gradle.kts" })
if not root_dir then return end

local function isdir(p)
	local s = uv.fs_stat(p)
	return s ~= nil and s.type == "directory"
end

-- ============================================================
-- Expensive environment discovery: run ONCE per Neovim session
-- ============================================================
local MIN_RUNNER = 25 -- JDK used to RUN jdtls (jdtls 1.63 requires 25+)
local MIN_RUNTIME = 8 -- JDKs offered to jdtls for compiling projects

local function build_env()
	local packages = vim.env.MASON .. "/packages"
	local jdtls_path = packages .. "/jdtls"

	if not isdir(jdtls_path .. "/plugins") then return nil, "jdtls not found — run :MasonInstall jdtls" end

	local jar
	for name, typ in fs.dir(jdtls_path .. "/plugins") do
		if typ == "file" and name:match("^org%.eclipse%.equinox%.launcher_.*%.jar$") then
			jar = jdtls_path .. "/plugins/" .. name
			break
		end
	end
	if not jar then return nil, "jdtls launcher jar not found — run :MasonInstall jdtls" end

	local uname = uv.os_uname()
	local os_name = (uname.sysname == "Linux" and "linux") or (uname.sysname == "Darwin" and "mac") or "win"
	local exe = os_name == "win" and ".exe" or ""
	local config_dir = "config_" .. os_name
	if (uname.machine == "aarch64" or uname.machine == "arm64") and isdir(jdtls_path .. "/" .. config_dir .. "_arm") then
		config_dir = config_dir .. "_arm"
	end

	-- ---------- JDK discovery ----------
	local home_dir = uv.os_homedir() or vim.env.HOME or ""

	local function env_or(name, fallback)
		local v = vim.env[name]
		return (v and v ~= "") and v or fallback
	end

	-- Version managers / IDE-managed (all OS)
	local manager_roots = {
		env_or("SDKMAN_DIR", home_dir .. "/.sdkman") .. "/candidates/java",
		env_or("ASDF_DATA_DIR", home_dir .. "/.asdf") .. "/installs/java",
		env_or("MISE_DATA_DIR", home_dir .. "/.local/share/mise") .. "/installs/java",
		home_dir .. "/.jenv/versions",
		home_dir .. "/.jdks", -- IntelliJ
		home_dir .. "/.gradle/jdks", -- Gradle toolchain auto-provisioning
	}

	-- System-wide locations, only for the current OS
	local roots_by_os = {
		linux = {
			"/usr/lib/jvm",
			"/opt/java",
			"/opt",
			"/home/linuxbrew/.linuxbrew/opt/openjdk/libexec",
		},
		mac = {
			"/Library/Java/JavaVirtualMachines",
			"/opt/homebrew/opt/openjdk/libexec", -- contains openjdk.jdk/Contents/Home
			"/usr/local/opt/openjdk/libexec",
		},
		win = {
			"C:/Program Files/Java",
			"C:/Program Files/Eclipse Adoptium",
			"C:/Program Files/Microsoft",
			env_or("LOCALAPPDATA", home_dir .. "/AppData/Local") .. "/mise/installs/java",
		},
	}

	local search_roots = vim.list_extend(manager_roots, roots_by_os[os_name] or {})

	local function is_valid_jdk(home)
		local java = uv.fs_stat(home .. "/bin/java" .. exe)
		local javac = uv.fs_stat(home .. "/bin/javac" .. exe)
		if not (java and javac and java.type == "file" and javac.type == "file") then return false end
		-- Unix: ensure the binary is actually executable
		if os_name ~= "win" then return uv.fs_access(home .. "/bin/java", "X") == true end
		return true
	end

	local function version_parts(v)
		local parts = {}
		for n in v:gmatch("%d+") do
			parts[#parts + 1] = tonumber(n)
		end
		return parts
	end

	local function major_of(parts)
		local first = parts and parts[1]
		if not first then return nil end
		return first == 1 and parts[2] or first
	end

	local function parts_from_release(home)
		local f = io.open(home .. "/release", "r")
		if not f then return nil end
		local content = f:read("*a")
		f:close()
		local v = content:match('JAVA_VERSION="([^"]+)"')
		return v and version_parts(v) or nil
	end

	local function major_from_name(name)
		local lower = name:lower()
		local m = lower:match("java%-(%d+)") or lower:match("jdk%-(%d+)") or lower:match("jdk(%d+)") or lower:match("jre%-(%d+)")
		if m then return tonumber(m) end
		local v = lower:match("(%d+%.%d+%.%d+)")
		return v and major_of(version_parts(v)) or nil
	end

	local jdks, seen = {}, {}

	local function add_jdk(path, from_env)
		local real = uv.fs_realpath(path)
		if not real then return end
		local home = uv.fs_stat(real .. "/Contents/Home/bin/java") and (real .. "/Contents/Home") or real
		if seen[home] or not is_valid_jdk(home) then return end

		local parts = parts_from_release(home)
		local major = major_of(parts) or major_from_name(fs.basename(real))
		if not major or major < MIN_RUNTIME then return end

		seen[home] = true
		jdks[#jdks + 1] = { path = home, major = major, parts = parts or { major }, from_env = from_env or false }
	end

	local function looks_like_jdk_name(name)
		local lower = name:lower()
		if lower:find("jdk") or lower:find("java") or lower:find("jre") or lower:find("temurin") or lower:find("corretto")
			or lower:find("zulu") or lower:find("graal") or lower:find("openjdk") or lower:find("liberica")
			or lower:find("semeru") or lower:find("sapmachine") or lower:find("dragonwell") or lower:find("microsoft")
		then
			return true
		end
		return lower:find("%d") ~= nil
	end

	if vim.env.JAVA_HOME and vim.env.JAVA_HOME ~= "" then add_jdk(vim.env.JAVA_HOME, true) end
	for _, root in ipairs(search_roots) do
		if isdir(root) then
			for name, typ in fs.dir(root) do
				if (typ == "directory" or typ == "link") and looks_like_jdk_name(name) then
					add_jdk(root .. "/" .. name)
				end
			end
		end
	end

	-- Order: higher major > JAVA_HOME > newer patch version > path
	table.sort(jdks, function(a, b)
		if a.major ~= b.major then return a.major > b.major end
		if a.from_env ~= b.from_env then return a.from_env end
		for i = 1, math.max(#a.parts, #b.parts) do
			local x, y = a.parts[i] or 0, b.parts[i] or 0
			if x ~= y then return x > y end
		end
		return a.path < b.path
	end)

	-- jdtls requires standard, unique names (JavaSE-1.8, JavaSE-17, JavaSE-25, ...):
	-- keep the preferred JDK of each major
	local function runtime_name(m) return m <= 8 and "JavaSE-1.8" or ("JavaSE-" .. m) end

	local runtimes, used = {}, {}
	for _, jdk in ipairs(jdks) do
		if not used[jdk.major] then
			used[jdk.major] = true
			runtimes[#runtimes + 1] = {
				name = runtime_name(jdk.major),
				path = jdk.path,
				default = (#runtimes == 0),
			}
		end
	end

	-- The JDK that runs jdtls itself must be new enough
	local runner
	for _, jdk in ipairs(jdks) do
		if jdk.major >= MIN_RUNNER then
			runner = jdk
			break
		end
	end
	if not runner then return nil, ("No JDK %d+ found to run jdtls (need bin/java + bin/javac)"):format(MIN_RUNNER) end

	-- ---------- debug/test bundles ----------
	local bundles = {}
	local function add_bundles(dir, pattern, exclude)
		if not isdir(dir) then return end
		for name, typ in fs.dir(dir) do
			if typ == "file" and name:match(pattern) and not (exclude and exclude[name]) then
				bundles[#bundles + 1] = dir .. "/" .. name
			end
		end
	end

	add_bundles(packages .. "/java-debug-adapter/extension/server", "^com%.microsoft%.java%.debug%.plugin%-.*%.jar$")
	-- These two jars must not be loaded as bundles
	add_bundles(packages .. "/java-test/extension/server", ".*%.jar$", {
		["com.microsoft.java.test.runner-jar-with-dependencies.jar"] = true,
		["jacocoagent.jar"] = true,
	})

	local lombok = jdtls_path .. "/lombok.jar"

	return {
		jar = jar,
		jdtls_path = jdtls_path,
		config_dir = config_dir,
		runtimes = runtimes,
		java_path = runner.path .. "/bin/java" .. exe,
		java_major = runner.major,
		bundles = bundles,
		lombok = uv.fs_stat(lombok) and lombok or nil,
	}
end

-- nil = not built yet, false = build failed (cached: don't rescan/re-notify per buffer)
if _G.__jdtls_env == nil then
	local built, err = build_env()
	_G.__jdtls_env = built or false
	if not built then require("utils.notify").error(err) end
end
if not _G.__jdtls_env then return end

--- @type table
local env = _G.__jdtls_env

-- Per-client DAP state, kept global so it survives this ftplugin re-running
-- for every new Java buffer (avoids injecting fields into vim.lsp.Client)
_G.__jdtls_dap_state = _G.__jdtls_dap_state or {}
---@type table<integer, { main_configured: boolean }>
local dap_state = _G.__jdtls_dap_state

-- ============================================================
-- Workspace: stable path derived from the real root_dir
-- (symlinked / differently-spelled paths map to the same workspace)
-- jdtls creates the -data directory itself.
-- ============================================================
local real_root = uv.fs_realpath(root_dir) or root_dir

local workspace_dir = ("%s/site/java/workspace-root/%s-%s"):format(
	vim.fn.stdpath("cache"),
	fs.basename(real_root),
	vim.fn.sha256(real_root):sub(1, 16) -- 16 hex chars (64 bit): collision-safe, short path
)

-- ============================================================
-- jdtls config
-- ============================================================
local extended_capabilities = jdtls.extendedClientCapabilities
extended_capabilities.resolveAdditionalTextEditsSupport = true

local cmd = {
	env.java_path,
	"-Declipse.application=org.eclipse.jdt.ls.core.id1",
	"-Dosgi.bundles.defaultStartLevel=4",
	"-Declipse.product=org.eclipse.jdt.ls.core.product",
	"-Dsun.zip.disableMemoryMapping=true",
	"-XX:+UseParallelGC",
	"-XX:GCTimeRatio=4",
	"-XX:AdaptiveSizePolicyWeight=90",
	"-Xms256m",
	"-Xmx2g",
	"--add-modules=ALL-SYSTEM",
	"--add-opens",
	"java.base/java.util=ALL-UNNAMED",
	"--add-opens",
	"java.base/java.lang=ALL-UNNAMED",
	"--add-opens",
	"java.base/java.lang.reflect=ALL-UNNAMED",
	"--add-opens",
	"java.base/java.text=ALL-UNNAMED",
	"--add-opens",
	"java.base/java.nio=ALL-UNNAMED",
	"-jar",
	env.jar,
	"-configuration",
	env.jdtls_path .. "/" .. env.config_dir,
	"-data",
	workspace_dir,
}
-- JVM options must stay right after the executable (runner is always JDK 25+)
if env.lombok then table.insert(cmd, 2, "-javaagent:" .. env.lombok) end
table.insert(cmd, 2, "--sun-misc-unsafe-memory-access=allow")

local config = {
	cmd = cmd,
	root_dir = root_dir,
	capabilities = require("core.lsp").make_default_capabilities(),
	init_options = {
		extendedClientCapabilities = extended_capabilities,
		bundles = env.bundles,
	},
	on_attach = function(client, _)
		client.commands["_java.reloadBundles.command"] = function() return {} end

		if #env.bundles > 0 and not dap_state[client.id] then
			dap_state[client.id] = { main_configured = false }

			local orig = client.handlers["language/status"] or vim.lsp.handlers["language/status"]
			client.handlers["language/status"] = function(err, result, ctx, cfg)
				if orig then orig(err, result, ctx, cfg) end
				if result and result.type == "ServiceReady" then
					local state = dap_state[ctx.client_id]
					if state and not state.main_configured then
						state.main_configured = true
						local ok2, e = pcall(function() require("jdtls.dap").setup_dap_main_class_configs() end)
						if not ok2 then
							require("utils.notify").warn("jdtls: setup_dap_main_class_configs failed: " .. tostring(e))
						end
					end
				end
			end

			jdtls.setup_dap { config_overrides = {}, hotcodereplace = "auto" }
		end
	end,
	on_exit = function(_, _, client_id) dap_state[client_id] = nil end,
	settings = {
		java = {
			eclipse = { downloadSources = true },
			maven = { downloadSources = true },
			configuration = {
				runtimes = env.runtimes,
				updateBuildConfiguration = "automatic",
			},
			import = {
				gradle = { enabled = true, wrapper = { enabled = true } },
				maven = { enabled = true },
				exclusions = {
					"**/node_modules/**",
					"**/.metadata/**",
					"**/archetype-resources/**",
					"**/META-INF/maven/**",
				},
			},
			jdt = { ls = { lombokSupport = { enabled = env.lombok ~= nil } } },
			-- Code lenses fire many requests; enable if you want them
			implementationsCodeLens = { enabled = false },
			referencesCodeLens = { enabled = false },
			references = { includeDecompiledSources = true },
			signatureHelp = { enabled = true, description = { enabled = true } },
			contentProvider = { preferred = "fernflower" },
			symbols = { includeSourceMethodDeclarations = true },
			format = { enabled = true, onType = { enabled = false } },
			saveActions = { organizeImports = false },
			errors = { incompleteClasspath = { severity = "warning" } },
			completion = {
				enabled = true,
				guessMethodArguments = true,
				favoriteStaticMembers = {
					"org.hamcrest.MatcherAssert.assertThat",
					"org.hamcrest.Matchers.*",
					"org.hamcrest.CoreMatchers.*",
					"org.junit.jupiter.api.Assertions.*",
					"java.util.Objects.requireNonNull",
					"java.util.Objects.requireNonNullElse",
					"org.mockito.Mockito.*",
					"org.mockito.ArgumentMatchers.*",
				},
				filteredTypes = {
					"com.sun.*",
					"io.micrometer.shaded.*",
					"java.awt.*",
					"jdk.*",
					"sun.*",
				},
				importOrder = { "java", "javax", "com", "org" },
			},
			sources = {
				organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 },
			},
			codeGeneration = {
				toString = {
					template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
				},
				hashCodeEquals = { useJava7Objects = true },
				useBlocks = true,
				generateComments = false,
			},
		},
	},
	flags = {
		debounce_text_changes = 150,
		allow_incremental_sync = true,
	},
}

jdtls.start_or_attach(config)
