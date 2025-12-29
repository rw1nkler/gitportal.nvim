local mock = require("luassert.mock")

local config = require("gitportal.config")
local git_helper = require("gitportal.git")
local url_utils = require("gitportal.url_utils")

-- Helper function to validate parsed URLs
local function assert_parsed_url(url, expected)
    local result = url_utils.parse_githost_url(url)

    assert.equals(result.repo, expected.repo)
    assert.equals(result.branch_or_commit, expected.branch_or_commit)
    assert.equals(result.file_path, expected.file_path)
end

describe("Git url parsing", function()
    local remote_url

    local mock_git_helper = mock(git_helper)

    -- TODO: Can we maybe mock this in chunks only where relevant?
    mock_git_helper.branch_or_commit_exists = function(param)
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
    end

    mock_git_helper.get_remote_url = function()
        return remote_url
    end

    -- ****
    -- BEGIN GITHUB TESTS
    -- ****

    it("Parse github URL with branch", function()
        remote_url = "https://github.com/trevorhauter/gitportal.nvim.git"
        local url = "https://github.com/trevorhauter/gitportal.nvim/blob/main/lua/gitportal/cli.lua"
        local expected_result = {
            repo = "gitportal.nvim",
            branch_or_commit = "main",
            file_path = "lua/gitportal/cli.lua",
        }
        assert_parsed_url(url, expected_result)
    end)

    it("Parse github URL with commit", function()
        remote_url = "https://github.com/trevorhauter/gitportal.nvim.git"
        local url =
            "https://github.com/trevorhauter/gitportal.nvim/blob/376596caaa683e6f607c45d6fe1b6834070c517a/lua/gitportal/cli.lua"
        local expected_result = {
            repo = "gitportal.nvim",
            branch_or_commit = "376596caaa683e6f607c45d6fe1b6834070c517a",
            file_path = "lua/gitportal/cli.lua",
        }
        assert_parsed_url(url, expected_result)
    end)

    it("Parse github URL with alternate branch name", function()
        remote_url = "https://github.com/trevorhauter/gitportal.nvim.git"
        -- In this case, the branch name is "githost/gitlab"
        local url = "https://github.com/trevorhauter/gitportal.nvim/blob/githost/gitlab/tests/run_tests.lua"
        local expected_result = {
            repo = "gitportal.nvim",
            branch_or_commit = "githost/gitlab",
            file_path = "tests/run_tests.lua",
        }
        assert_parsed_url(url, expected_result)
    end)

    -- ****
    -- BEGIN GITLAB TESTS
    -- ****

    it("Parse gitlab URL with branch", function()
        remote_url = "https://gitlab.com/gitportal/gitlab-test.git"
        local url = "https://gitlab.com/gitportal/gitlab-test/-/blob/master/public/index.html"
        local expected_result = {
            repo = "gitlab-test",
            branch_or_commit = "master",
            file_path = "public/index.html",
        }
        assert_parsed_url(url, expected_result)
    end)

    it("Parse gitlab URL with commit", function()
        remote_url = "https://gitlab.com/gitportal/gitlab-test.git"
        local url =
            "https://gitlab.com/gitportal/gitlab-test/-/blob/7e14d7545918b9167dd65bea8da454d2e389df5b/public/index.html"
        local expected_result = {
            repo = "gitlab-test",
            branch_or_commit = "7e14d7545918b9167dd65bea8da454d2e389df5b",
            file_path = "public/index.html",
        }
        assert_parsed_url(url, expected_result)
    end)

    it("Parse gitlab URL with query param", function()
        remote_url = "git@gitlab.com/gitportal/gitlab-test.git"
        local url = "https://gitlab.com/gitportal/gitlab-test/-/blob/master/public/index.html?ref_type=heads"
        local expected_result = {
            repo = "gitlab-test",
            branch_or_commit = "master",
            file_path = "public/index.html",
        }
        assert_parsed_url(url, expected_result)
    end)

    it("Parse self hosted gitlab URL", function()
        remote_url = "https://gitlab-ee.agil.company.com.ar/orgname/frontend/app-shell.git"
        local url =
            "https://gitlab-ee.agil.company.com.ar/orgname/frontend/app-shell/-/blob/feature/mfError/src/hooks/useSessionTimer.js?ref_type=heads"
        local expected_result = {
            repo = "app-shell",
            branch_or_commit = "feature/mfError",
            file_path = "src/hooks/useSessionTimer.js",
        }
        assert_parsed_url(url, expected_result)
    end)

    it("Parse self hosted gitlab URL with provider map", function()
        remote_url = "https://dev.company_name.com"
        config.options.git_provider_map = { ["https://dev.company_name.com"] = "gitlab" }
        local url = "https://dev.company_name.com/random_word/random_word_2/REPO/-/blob/master/public/index.html"
        local expected_result = {
            repo = "REPO",
            branch_or_commit = "master",
            file_path = "public/index.html",
        }
        assert_parsed_url(url, expected_result)
    end)

    it("Parse self hosted ssh gitlab URL with provider map", function()
        remote_url = "git@dev.COMPANY_NAME.com:random_word/random_word_2/REPO.git"
        config.options.git_provider_map = { ["git@dev.COMPANY_NAME.com:random_word/random_word_2/REPO.git"] = "gitlab" }
        local url = "https://dev.company_name.com/random_word/random_word_2/REPO/-/blob/master/public/index.html"
        local expected_result = {
            repo = "REPO",
            branch_or_commit = "master",
            file_path = "public/index.html",
        }
        assert_parsed_url(url, expected_result)
    end)

    -- ****
    -- START forgejo tests
    -- ****

    it("Parse self hosted forgejo URL", function()
        remote_url = "http://localhost:3000/trevorhauter/advanced-app.git"
        config.options.git_provider_map = { ["http://localhost:3000/trevorhauter/advanced-app.git"] = "forgejo" }
        local url = "http://localhost:3000/trevorhauter/advanced-app/src/branch/main/components/test.py"
        local expected_result = {
            repo = "advanced-app",
            branch_or_commit = "main",
            file_path = "components/test.py",
        }
        assert_parsed_url(url, expected_result)
    end)

    it("Parse self hosted forgejo ssh url", function()
        remote_url = "git@localhost:trevorhauter/advanced-app.git"
        config.options.git_provider_map = { ["git@localhost:trevorhauter/advanced-app.git"] = "forgejo" }
        local url = "http://localhost:3000/trevorhauter/advanced-app/src/branch/main/components/test.py"
        local expected_result = {
            repo = "advanced-app",
            branch_or_commit = "main",
            file_path = "components/test.py",
        }
        assert_parsed_url(url, expected_result)
    end)

    -- ****
    -- START onedev tests
    -- ****

    it("Parse self hosted onedev URL", function()
        remote_url = "http://localhost:6610/advanced-app"
        config.options.git_provider_map = { ["http://localhost:6610/advanced-app"] = "onedev" }
        local url =
            "http://localhost:6610/advanced-app/~files/3130016177a84bf5e0f36c7c70ad434dca121d4b/components/main.jsx"
        local expected_result = {
            repo = "advanced-app",
            branch_or_commit = "3130016177a84bf5e0f36c7c70ad434dca121d4b",
            file_path = "components/main.jsx",
        }
        assert_parsed_url(url, expected_result)
    end)

    it("Parse self hosted onedev URL random commit", function()
        remote_url = "http://localhost:6610/advanced-app"
        config.options.git_provider_map = { ["http://localhost:6610/advanced-app"] = "onedev" }
        local url =
            "http://localhost:6610/advanced-app/~files/3130016177a84bf5e0f36c7c70ad434dca129999/components/main.jsx"
        local expected_result = {
            repo = "advanced-app",
            branch_or_commit = "3130016177a84bf5e0f36c7c70ad434dca129999",
            file_path = "components/main.jsx",
        }
        assert_parsed_url(url, expected_result)
    end)

    it("Parse self host onedev ssh url", function()
        remote_url = "ssh://localhost:6610/advanced-app"
        config.options.git_provider_map = { ["ssh://localhost:6610/advanced-app"] = "onedev" }
        local url =
            "http://localhost:6610/advanced-app/~files/3130016177a84bf5e0f36c7c70ad434dca121d4b/components/main.jsx"
        local expected_result = {
            repo = "advanced-app",
            branch_or_commit = "3130016177a84bf5e0f36c7c70ad434dca121d4b",
            file_path = "components/main.jsx",
        }
        assert_parsed_url(url, expected_result)
    end)

    -- ****
    -- START bitbucket tests
    -- ****

    it("Parse self hosted bitbucket url", function()
        remote_url = "http://localhost:6610/advanced-app"
        config.options.git_provider_map = { ["http://localhost:6610/advanced-app"] = "bitbucket" }
        local url =
            "http://localhost:6610/company/advanced-app/src/3130016177a84bf5e0f36c7c70ad434dca121d4b/components/main.jsx"
        local expected_result = {
            repo = "advanced-app",
            branch_or_commit = "3130016177a84bf5e0f36c7c70ad434dca121d4b",
            file_path = "components/main.jsx",
        }
        assert_parsed_url(url, expected_result)
    end)

    it("Parse bitbucket url", function()
        remote_url = "https://trevor35@bitbucket.org/gitportal/gitportal.git"
        local url =
            "https://bitbucket.org/gitportal/gitportal/src/3aab4c7d747b58bcb14abd7b408a7b8636ebec83/components/test.jsx"
        local expected_result = {
            repo = "gitportal",
            branch_or_commit = "3aab4c7d747b58bcb14abd7b408a7b8636ebec83",
            file_path = "components/test.jsx",
        }
        assert_parsed_url(url, expected_result)
    end)

    it("Parse bitbucket ssh url", function()
        remote_url = "git@bitbucket.org:gitportal/gitportal.git"
        local url = "https://bitbucket.org/gitportal/gitportal/src/main/components/test.jsx"
        local expected_result = {
            repo = "gitportal",
            branch_or_commit = "main",
            file_path = "components/test.jsx",
        }
        assert_parsed_url(url, expected_result)
    end)

    -- ****
    -- END TESTS
    -- ****

    mock.revert(mock_git_helper)
end)
