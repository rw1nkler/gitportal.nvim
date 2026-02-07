local git_providers = require("gitportal.git_providers")
local git_utils = require("gitportal.git")

describe("Bitbucket configuration test", function()
    local complete_url = "https://bitbucket.org/gitportal/gitportal/src/main/components/test.jsx"
    local remote_url = "https://trevor35@bitbucket.org/gitportal/gitportal"
    local branch_or_commit = { name = "main", type = "branch" }
    local git_path = "components/test.jsx"
    local provider = git_providers.bitbucket

    it("Assembles permalinks", function()
        local permalink = provider.assemble_permalink(remote_url, branch_or_commit, git_path)

        assert.equals(complete_url, permalink)
    end)

    it("Generates URL params", function()
        local single_line_param = provider.generate_url_params(5, 5)

        assert.equals("#lines-5", single_line_param)

        local line_range_param = provider.generate_url_params(5, 15)

        assert.equals("#lines-5:15", line_range_param)
    end)

    it("Has correct attributes", function()
        -- TODO: Is this worth testing?
        assert.equals("bitbucket", provider.name)
        assert.equals("git@bitbucket.org", provider.ssh_str)
        assert.equals("https://bitbucket.org/", provider.url)
        assert.truthy(provider.always_use_commit_hash_in_url)
    end)

    it("Cleans remote URLs", function()
        assert.equals("https://bitbucket.org", git_utils.clean_remote_url(provider.ssh_str))
    end)

    it("Parses single line URL params", function()
        local start_line, end_line = provider.parse_line_range("www.example.com#lines-6")

        assert.equals(6, start_line)
        assert.equals(6, end_line)
    end)

    it("Parses multi-line URL params", function()
        local start_line, end_line = provider.parse_line_range("www.example.com#lines-6:8")

        assert.equals(6, start_line)
        assert.equals(8, end_line)
    end)

    it("Matches URL parts with regex", function()
        local url = complete_url
        local repo, remainder = url:match(provider.regex)

        assert.equals("gitportal", repo)
        assert.equals("main/components/test.jsx", remainder)
    end)
end)
