local cli = require("gitportal.cli")
local config = require("gitportal.config")
local git_utils = require("gitportal.git")
local url_utils = require("gitportal.url_utils")

local M = {}

function M.setup(opts)
    config.setup(opts)
end

local function get_git_url(opts)
    opts = opts or {}
    local remote = opts.remote or config.options.default_remote
    local url = git_utils.get_git_url_for_current_file(remote, opts.line1, opts.line2)

    if url and url:match("^http") then
        return url
    else
        cli.log_error("Failed to get URL!")
    end
end

function M.open_file_in_browser(opts)
    local url = get_git_url(opts)
    if url then
        local cmd = config.options.browser_command
        cmd = type(cmd) == "string" and { cmd } or cmd

        local obj, err = pcall(vim.ui.open, url, { cmd = cmd })
        if not obj then
            cli.log_error("Error attempting to open link: " .. err)
        end
    end
end

function M.copy_link_to_clipboard(opts)
    local url = get_git_url(opts)
    if url then
        vim.fn.setreg("+", url)
        cli.log_info("Copied link to system clipboard!")
    end
end

function M.open_file_in_neovim(opts)
    opts = opts or {}
    local remote = opts.remote or config.options.default_remote
    local clipboard = vim.fn.getreg("+")
    local url = opts.url or (#clipboard > 0 and clipboard) or vim.fn.input("Git host link > ")
    if url then
        local parsed_url = url_utils.parse_githost_url(url, remote)
        if parsed_url then
            git_utils.open_file_from_git_url(parsed_url)
        end
    end
end

return M
