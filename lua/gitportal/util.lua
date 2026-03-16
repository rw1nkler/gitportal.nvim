local api = vim.api

local M = {}

function M.log_info(msg)
    vim.notify(msg, vim.log.levels.INFO)
end

function M.log_warning(msg)
    vim.notify(msg, vim.log.levels.WARN)
end

function M.log_error(msg)
    vim.notify(msg, vim.log.levels.ERROR)
end

function M.sys_command(cmd)
    -- TODO: Update this func to accept multiple arguments and pass it to vim.fn.system
    -- so we won't get destroyed by unescaped characters.
    -- Get the git remotes which we can use for the base github url (and maybe other hosts...?)
    local output = vim.fn.system(cmd)
    return vim.v.shell_error == 0 and output
end

function M.is_nofile_buffer()
    -- In the context of gitportal, a valid buffer type is one that we can open in github!
    local buftype = api.nvim_get_option_value("buftype", { buf = api.nvim_get_current_buf() })
    return buftype == "nofile"
end

function M.select_line_range(start_line, end_line)
    api.nvim_win_set_cursor(0, { end_line, 0 })
    vim.cmd("normal! V")
    api.nvim_win_set_cursor(0, { start_line, 0 })
end

function M.select_line_range_for_new_buffer(start_line, end_line)
    -- Sets up an autocommand with delay that waits for a new buffer to be entered
    -- before triggering. Used for entering and highlighting a file from a nofile like buffer
    api.nvim_create_autocmd("BufWinEnter", {
        once = true,
        callback = function()
            vim.defer_fn(function()
                M.select_line_range(start_line, end_line)
            end, 100)
        end,
    })
end

return M
