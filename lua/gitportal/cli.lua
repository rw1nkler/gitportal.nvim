local M = {}

function M.log_info(message)
    vim.notify(message, vim.log.levels.INFO)
end

function M.log_warning(message)
    vim.notify(message, vim.log.levels.WARN)
end

function M.log_error(message)
    vim.notify(message, vim.log.levels.ERROR)
end

function M.run_command(command)
    -- TODO: Update this func to accept multiple arguments and pass it to vim.fn.system so we won't get destroyed by
    -- unescaped characters
    -- Get the git remotes which we can use for the base github url (and maybe other hosts...?)
    local output = vim.fn.system(command)
    if vim.v.shell_error ~= 0 then
        return nil
    end
    return output
end

function M.open_link_in_browser(link, browser_command)
    -- Check for the platform and open the link using the appropriate command
    if browser_command then
        local result = vim.system({ browser_command, link }):wait()

        if result.code ~= 0 then
            M.log_error("Error attempting to open link: " .. result.stderr)
        end
    else
        vim.ui.open(link)
    end
end

return M
