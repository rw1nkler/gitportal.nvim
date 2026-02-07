local git_providers = require("gitportal.git_providers")

describe("Forgejo configuration test", function()
    local complete_url = "http://localhost:3000/trevorhauter/advanced-app/src/branch/main/components/test.py"
    local remote_url = "http://localhost:3000/trevorhauter/advanced-app"
    local branch_or_commit = { name = "main", type = "branch" }
    local git_path = "components/test.py"
    local provider = git_providers.forgejo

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
        assert.equals("forgejo", provider.name)
        assert.equals(nil, provider.ssh_str)
        assert.equals(nil, provider.url)
        assert.falsy(provider.always_use_commit_hash_in_url)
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

    it("Parses URLs correctly with regex", function()
        local url = complete_url
        local repo, remainder = url:match(provider.regex)

        assert.equals("advanced-app", repo)
        assert.equals("main/components/test.py", remainder)
    end)
end)
