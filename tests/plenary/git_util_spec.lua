local mock = require("luassert.mock")

local cli_helper = require("gitportal.cli")
local config = require("gitportal.config")
local git_helper = require("gitportal.git")
local git_providers = require("gitportal.git_providers")

describe("Git util tests", function()
    local mock_git_helper = mock(git_helper)
    local mock_cli_helper = mock(cli_helper)
    local mock_vim = mock(vim)

    local mock_git_root_dir = "/Users/trevorhauter/Code/gitportal.nvim"
    local branch = "main"
    local commit = "64ad8be39a26d41c81a30513dc2b7f9816f7f7ae"
    local active_branch_or_commit = nil
    local current_git_host = nil

    mock_vim.api.nvim_buf_get_name = function(_)
        return mock_git_root_dir .. "/lua/gitportal/cli.lua"
    end

    mock_git_helper.get_git_root_dir = function()
        return mock_git_root_dir
    end

    mock_cli_helper.run_command = function(param)
        if param == "git rev-parse --abbrev-ref HEAD" and active_branch_or_commit == commit then
            return "HEAD\n"
        end

        if
            param == "git rev-parse --abbrev-ref HEAD"
            and active_branch_or_commit == branch
            and config.options.always_use_commit_hash_in_url == false
        then
            return branch
        end

        if
            param == "git rev-parse HEAD" and active_branch_or_commit == commit
            or config.options.always_use_commit_hash_in_url == true
        then
            return commit
        end
    end

    mock_git_helper.get_remote_url = function()
        if current_git_host == git_providers.github.name then
            return git_providers.github.url
        elseif current_git_host == git_providers.gitlab.name then
            return git_providers.gitlab.url
        else
            return current_git_host
        end
    end

    it("Retrieves git base directory", function()
        assert.equals("gitportal.nvim", git_helper.get_git_base_directory())
    end)

    it("Retrieves git file path", function()
        assert.equals("lua/gitportal/cli.lua", mock_git_helper.get_git_file_path())
    end)

    it("Retrieves branch or commit", function()
        current_git_host = git_providers.github.name
        active_branch_or_commit = branch

        local result = git_helper.get_branch_or_commit(current_git_host)

        assert.equals(branch, result.name)
        assert.equals("branch", result.type)

        config.options.always_use_commit_hash_in_url = true

        result = git_helper.get_branch_or_commit(current_git_host)

        assert.equals(commit, result.name)
        assert.equals("commit", result.type)

        active_branch_or_commit = commit
        config.options.always_use_commit_hash_in_url = false

        result = git_helper.get_branch_or_commit(current_git_host)

        assert.equals(commit, result.name)
        assert.equals("commit", result.type)
    end)

    it("Determines git host", function()
        current_git_host = git_providers.github.name
        local git_host = git_helper.determine_git_host()

        assert.equals(current_git_host, git_host)

        current_git_host = git_providers.gitlab.name
        git_host = git_helper.determine_git_host()

        assert.equals(current_git_host, git_host)
    end)

    it("Determines git host with old provider map", function()
        config.options.git_provider_map = {
            ["https://www.coolcompany.com"] = "github",
            ["https://merp.com/gitportal/gitlab-test.git"] = "gitlab",
            ["git@dev.COMPANY_NAME.com:random_word/random_word_2/REPO.git"] = "random",
        }
        current_git_host = "https://www.coolcompany.com/gitportal/test.git"
        local git_host = git_helper.determine_git_host()

        assert.equals("github", git_host)

        current_git_host = "https://merp.com/gitportal/gitlab-test.git"
        git_host = git_helper.determine_git_host()

        assert.equals("gitlab", git_host)

        current_git_host = "git@dev.COMPANY_NAME.com:random_word/random_word_2/REPO.git"
        git_host = git_helper.determine_git_host()

        assert.equals("random", git_host)
    end)

    it("Determins git host with provider map", function()
        config.options.git_provider_map = {
            ["https://www.coolcompany.com"] = { provider = "github" },
            ["https://merp.com/gitportal/gitlab-test.git"] = { provider = "gitlab" },
            ["git@dev.COMPANY_NAME.com:random_word/random_word_2/REPO.git"] = { provider = "random" },
        }
        current_git_host = "https://www.coolcompany.com/gitportal/test.git"
        local git_host = git_helper.determine_git_host()

        assert.equals("github", git_host)

        current_git_host = "https://merp.com/gitportal/gitlab-test.git"
        git_host = git_helper.determine_git_host()

        assert.equals("gitlab", git_host)

        current_git_host = "git@dev.COMPANY_NAME.com:random_word/random_word_2/REPO.git"
        git_host = git_helper.determine_git_host()

        assert.equals("random", git_host)
    end)

    it("Gets provider info from map", function()
        config.options.git_provider_map = {
            ["https://www.coolcompany.com"] = {
                provider = "github",
                base_url = nil,
            },
            ["https://merp.com/gitportal/gitlab-test.git"] = {
                provider = "merp",
                base_url = "https://merp.com",
            },
            ["subdomain.domain.com:00000"] = {
                provider = "gitlab",
                base_url = "https:/subdomain.domain.com",
            },
        }

        -- remote url does not match any items in the map
        local remote_url = "www.random.net"
        local matching_url, provider_info = git_helper.get_provider_info_from_map(remote_url)

        assert.equals(nil, matching_url)
        assert.equals(nil, provider_info)

        remote_url = "https://www.coolcompany.com/gitportal/test.git"
        matching_url, provider_info = git_helper.get_provider_info_from_map(remote_url)

        assert.equals("https://www.coolcompany.com", matching_url)
        assert.equals("github", provider_info.provider)
        assert.equals(nil, provider_info.base_url)

        remote_url = "https://merp.com/gitportal/gitlab-test.git"
        matching_url, provider_info = git_helper.get_provider_info_from_map(remote_url)

        assert.equals("https://merp.com/gitportal/gitlab-test.git", matching_url)
        assert.equals("merp", provider_info.provider)
        assert.equals("https://merp.com", provider_info.base_url)

        remote_url = "ssh://git@subdomain.domain.com:00000/GROUP/PROJECT.git"
        matching_url, provider_info = git_helper.get_provider_info_from_map(remote_url)

        assert.equals("subdomain.domain.com:00000", matching_url)
        assert.equals("gitlab", provider_info.provider)
        assert.equals("https:/subdomain.domain.com", provider_info.base_url)
    end)

    it("Parses remote URL", function()
        local scenario_map = {
            {
                remote_url = "https://www.github.com.git  ",
                result = "https://www.github.com",
            },
            {
                remote_url = "git@gitlab.com:gitportal/gitlab-test.git",
                result = "https://gitlab.com/gitportal/gitlab-test",
            },
            {
                remote_url = "git@ssh.merp.com.git ",
                result = "https://merp.com",
            },
            {
                remote_url = "ssh://localhost:6611/advanced-app",
                result = "https://localhost:6611/advanced-app",
            },
            {
                remote_url = "git@selfhost.com:advanced-app",
                result = "https://selfhost.com/advanced-app",
            },
            {
                remote_url = "ssh://git@subdomain.domain.com",
                result = "https://subdomain.domain.com",
            },
        }

        for _, scenario in ipairs(scenario_map) do
            assert.equals(scenario.result, git_helper.clean_remote_url(scenario.remote_url))

            current_git_host = scenario.remote_url
            -- test the base git host url here too!
            assert.equals(scenario.result, git_helper.get_base_git_host_url())
        end
    end)

    it("Gets base git host url from provider map", function()
        config.options.git_provider_map = {
            ["https://www.coolcompany.com"] = { provider = "github", base_url = "https://random.org" },
            ["subdomain.domain.com:00000"] = {
                provider = "gitlab",
                base_url = "https://subdomain.domain.com",
            },
        }

        current_git_host = "https://www.coolcompany.com/repo"
        assert.equals("https://random.org/repo", git_helper.get_base_git_host_url())

        current_git_host = "git@gitlab.com:gitportal/gitlab-test.git"
        assert.equals("https://gitlab.com/gitportal/gitlab-test", git_helper.get_base_git_host_url())

        current_git_host = "ssh://git@subdomain.domain.com:00000/GROUP/PROJECT.git"
        assert.equals("https://subdomain.domain.com/GROUP/PROJECT", git_helper.get_base_git_host_url())

        current_git_host = "ssh://git@subdomain.domain.com:00000/different-project.git"
        assert.equals("https://subdomain.domain.com/different-project", git_helper.get_base_git_host_url())
    end)

    mock.revert(mock_git_helper)
    mock.revert(mock_cli_helper)
    mock.revert(mock_vim)
end)
