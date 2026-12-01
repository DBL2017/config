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
            "MD024",
            "--stdin",
        }

        lint.linters.shellcheck.args = {
            "--format",
            "json1",
            "--shell",
            "bash",
            "-e",
            "SC3043",
            "-",
        }
        -- 具体配置见
        -- https://yamllint.readthedocs.io/en/stable/quickstart.html
        lint.linters.yamllint.args = {
            "--format",
            "parsable",
            "-d",
            "{extends: relaxed, rules: {line-length: {max: 120}}}",
            "-",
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
