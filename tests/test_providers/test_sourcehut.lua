local git_providers = require("gitportal.git_providers")
local git_utils = require("gitportal.git")
local lu = require("luaunit")

local complete_url = "https://git.sr.ht/~jmk/neovim/tree/master/item/src/nvim/main.c"
local remote_url = "https://git.sr.ht/~jmk/neovim"
local branch_or_commit = { name = "master", type = "branch" }
local git_path = "src/nvim/main.c"
local provider = git_providers.sourcehut

TestSourceHut = {}

function TestSourceHut:test_github_permalink_assembly()
    local permalink = provider.assemble_permalink(remote_url, branch_or_commit, git_path)
    lu.assertEquals(complete_url, permalink)
end

function TestSourceHut:test_url_params()
    local single_line_param = provider.generate_url_params(5, 5)
    lu.assertEquals("#L5", single_line_param)

    local line_range_param = provider.generate_url_params(5, 15)
    -- sourcehut doesn't support line ranges
    lu.assertEquals("#L5", line_range_param)
end

function TestSourceHut:test_attributes()
    lu.assertEquals(provider.name, "sr.ht")
    lu.assertEquals(provider.ssh_str, "git@git.sr.ht")
    lu.assertEquals(provider.url, "https://git.sr.ht/")
    lu.assertEquals(provider.always_use_commit_hash_in_url, false)
end

function TestSourceHut:test_remote_url_parsing()
    lu.assertEquals(git_utils.parse_remote_url(provider.ssh_str), "https://git.sr.ht")
end

function TestSourceHut:test_single_line_parsing()
    local start_line, end_line = provider.parse_line_range("www.example.com#L5")
    lu.assertEquals(start_line, 5)
    lu.assertEquals(end_line, 5)
end

function TestSourceHut:test_regex()
    local url = complete_url
    local repo, remainder = url:match(provider.regex)
    lu.assertEquals(repo, "neovim")
    lu.assertEquals(remainder, "master/item/src/nvim/main.c")
end
