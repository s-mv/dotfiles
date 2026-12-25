require("jdtls").start_or_attach({
	cmd = { "jdtls" },
	root_dir = vim.fs.root(0, { "gradlew", "mvnw", ".git" }) or vim.fn.getcwd(),
})
