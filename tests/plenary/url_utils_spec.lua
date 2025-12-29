local mock = require("luassert.mock")

-- local config = require("gitportal.config")
local git_helper = require("gitportal.git")
local url_utils = require("gitportal.url_utils")

-- Helper function to validate parsed URLs
local function assert_parsed_url(url, expected)
    local result = url_utils.parse_githost_url(url)

    assert.equals(result.repo, expected.repo)
    assert.equals(result.branch_or_commit, expected.branch_or_commit)
    assert.equals(result.file_path, expected.file_path)
    assert.equals(result.start_line, expected.start_line)
    assert.equals(result.end_line, expected.end_line)
end

describe("Git url parsing", function()
    local remote_url

    -- TODO: Is this mocked properly?
    -- TODO: Can we maybe mock this in chunks only where relevant?
    local branch_or_commit_exists = mock(git_helper.branch_or_commit_exists, true, function(param)
        -- Hard coded branch values
        if param == "main" or param == "master" or param == "githost/gitlab" or param == "feature/mfError" then
            return "asdfjkl;asdfjkl;" -- We just check if the return is truthy
        end

        -- Hard coded commit values
        if
            param == "376596caaa683e6f607c45d6fe1b6834070c517a"
            or param == "7e14d7545918b9167dd65bea8da454d2e389df5b"
            or param == "3130016177a84bf5e0f36c7c70ad434dca121d4b"
        then
            return "asdefjkl;asdfjkl;"
        end

        -- This is the "falsey" return value. Keep in mind lua does not technically interpret empty string
        -- as falsey
        return ""
    end)

    local mock_git_helper = mock(git_helper)

    mock_git_helper.get_remote_url = function()
        return remote_url
    end

    it("Parse github URL with branch", function()
        remote_url = "https://github.com/trevorhauter/gitportal.nvim.git"
        local url = "https://github.com/trevorhauter/gitportal.nvim/blob/main/lua/gitportal/cli.lua"
        local expected_result = {
            repo = "gitportal.nvim",
            branch_or_commit = "main",
            file_path = "lua/gitportal/cli.lua",
            start_line = nil,
            end_line = nil,
        }
        assert_parsed_url(url, expected_result)
    end)

    mock.revert(branch_or_commit_exists)
    mock.revert(mock_git_helper)
end)
