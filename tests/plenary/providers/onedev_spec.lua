local git_providers = require("gitportal.git_providers")

describe("Onedev configuration tests", function()
    local complete_url =
        "http://localhost:6610/advanced-app/~files/3130016177a84bf5e0f36c7c70ad434dca121d4b/components/main.jsx"
    local remote_url = "http://localhost:6610/advanced-app"
    local branch_or_commit = { name = "3130016177a84bf5e0f36c7c70ad434dca121d4b", type = "commit" }
    local git_path = "components/main.jsx"
    local provider = git_providers.onedev

    it("Assembles permalinks", function()
        local permalink = provider.assemble_permalink(remote_url, branch_or_commit, git_path)

        assert.equals(complete_url, permalink)
    end)

    it("Generates URL params", function()
        local single_line_param = provider.generate_url_params(5, 5)

        assert.equals("?position=source-5.1-6.1", single_line_param)

        local line_range_param = provider.generate_url_params(5, 15)

        assert.equals("?position=source-5.1-16.1", line_range_param)
    end)

    it("Has correct attributes", function()
        assert.equals("onedev", provider.name)
        assert.equals(nil, provider.ssh_str)
        assert.equals(nil, provider.url)
        assert.falsy(provider.always_use_commit_hash_in_url)
    end)

    it("Parses single line URL params", function()
        local start_line, end_line = provider.parse_line_range("www.example.com?position=source-5.1-5.14-1")

        assert.equals(5, start_line)
        assert.equals(5, end_line)
    end)

    it("Parses multi-line URL params", function()
        local start_line, end_line = provider.parse_line_range("www.example.com?position=source-5.1-15.14-1")

        assert.equals(5, start_line)
        assert.equals(15, end_line)
    end)

    it("Parses URLs with regex", function()
        local url = complete_url
        local repo, remainder = url:match(provider.regex)

        assert.equals("advanced-app", repo)
        assert.equals("3130016177a84bf5e0f36c7c70ad434dca121d4b/components/main.jsx", remainder)
    end)
end)
