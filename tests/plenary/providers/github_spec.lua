local git_providers = require("gitportal.git_providers")
local git_utils = require("gitportal.git")

describe("Github configuration test", function()
    local complete_url = "https://github.com/trevorhauter/gitportal.nvim/blob/main/lua/gitportal/cli.lua"
    local remote_url = "https://github.com/trevorhauter/gitportal.nvim"
    local branch_or_commit = { name = "main", type = "branch" }
    local git_path = "lua/gitportal/cli.lua"
    local provider = git_providers.github

    it("Assembles permalinks", function()
        local permalink = provider.assemble_permalink(remote_url, branch_or_commit, git_path)

        assert.equals(complete_url, permalink)
    end)

    it("Generates URL params", function()
        local single_line_param = provider.generate_url_params(5, 5)

        assert.equals("#L5", single_line_param)

        local line_range_param = provider.generate_url_params(5, 15)

        assert.equals("#L5-L15", line_range_param)
    end)

    it("Has correct attributes", function()
        assert.equals("github", provider.name)
        assert.equals("git@github.com", provider.ssh_str)
        assert.equals("https://github.com/", provider.url)
        assert.falsy(provider.always_use_commit_hash_in_url)
    end)

    it("Cleans remote URLs", function()
        assert.equals("https://github.com", git_utils.clean_remote_url(provider.ssh_str))
    end)

    it("Parses single line URL params", function()
        local start_line, end_line = provider.parse_line_range("www.example.com#L5")

        assert.equals(5, start_line)
        assert.equals(5, end_line)
    end)

    it("Parses multi-line URL params", function()
        local start_line, end_line = provider.parse_line_range("www.example.com#L5-L15")

        assert.equals(5, start_line)
        assert.equals(15, end_line)
    end)

    it("Parses URLs with regex", function()
        local url = complete_url
        local repo, remainder = url:match(provider.regex)

        assert.equals("gitportal.nvim", repo)
        assert.equals("main/lua/gitportal/cli.lua", remainder)
    end)
end)
