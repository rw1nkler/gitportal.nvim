local git_providers = require("gitportal.git_providers")
local git_utils = require("gitportal.git")
local lu = require("luaunit")

local complete_url = "https://codeberg.org/trevorhauter/advanced-app/src/branch/main/components/test.py"
local remote_url = "https://codeberg.org/trevorhauter/advanced-app"

local branch_or_commit = { name = "main", type = "branch" }
local git_path = "components/test.py"
local provider = git_providers.codeberg

TestCodeberg = {}

function TestCodeberg:test_codeberg_permalink_assembly()
    local permalink = provider.assemble_permalink(remote_url, branch_or_commit, git_path)
    lu.assertEquals(complete_url, permalink)
end

function TestCodeberg:test_url_params()
    local single_line_param = provider.generate_url_params(5, 5)
    lu.assertEquals("#L5", single_line_param)

    local line_range_param = provider.generate_url_params(5, 15)
    lu.assertEquals("#L5-L15", line_range_param)
end

function TestCodeberg:test_attributes()
    lu.assertEquals(provider.name, "codeberg")
    lu.assertEquals(provider.ssh_str, "git@codeberg.org")
    lu.assertEquals(provider.url, "https://codeberg.org/")
    lu.assertEquals(provider.always_use_commit_hash_in_url, false)
end

function TestCodeberg:test_remote_url_parsing()
    lu.assertEquals(git_utils.parse_remote_url(provider.ssh_str), "https://codeberg.org")
end

function TestCodeberg:test_single_line_parsing()
    local start_line, end_line = provider.parse_line_range("www.example.org#L5")
    lu.assertEquals(start_line, 5)
    lu.assertEquals(end_line, 5)
end

function TestCodeberg:test_multi_line_parsing()
    local start_line, end_line = provider.parse_line_range("www.example.org#L5-L15")
    lu.assertEquals(start_line, 5)
    lu.assertEquals(end_line, 15)
end

function TestCodeberg:test_regex()
    local url = complete_url
    local repo, remainder = url:match(provider.regex)
    lu.assertEquals(repo, "advanced-app")
    lu.assertEquals(remainder, "main/components/test.py")
end
