return {
    "mfussenegger/nvim-lint",
    ft = {
        "markdown",
        "sh",
        "make",
        "json",
        "cmake",
        "yaml",
    },
    config = function()
        local lint = require("lint")

        lint.linters.markdownlint.args = {
            "--disable",
            "MD013",
            "MD060",
            "--stdin",
        }

        lint.linters.shellcheck.args = {
            "--shell",
            "bash",
            "-e",
            "SC3043",
            "--stdin",
        }

        lint.linters_by_ft = {
            markdown = { "markdownlint" },
            sh = { "shellcheck" },
            make = { "checkmake" },
            json = { "jsonlint" },
            cmake = { "cmakelint" },
            yaml = { "yamllint" },
        }
    end,
}
