-- These are utils that do vim things like find what lines are highlighted in visual mode
local M = {}

function M.is_valid_buffer_type()
    -- In the context of gitportal, a valid buffer type is one that we can open in github!
    local buftype = vim.api.nvim_get_option_value("buftype", {
        buf = vim.api.nvim_get_current_buf(),
    })
    return buftype ~= "nofile"
end

function M.open_file(file_name)
    vim.cmd("edit " .. file_name)
end

function M.select_line_range(start_line, end_line)
    vim.api.nvim_win_set_cursor(0, { end_line, 0 })
    vim.cmd("normal! V")
    vim.api.nvim_win_set_cursor(0, { start_line, 0 })
end

function M.select_line_range_for_new_buffer(start_line, end_line)
    -- Sets up an autocommand with delay that waits for a new buffer to be entered
    -- before triggering. Used for entering and highlighting a file from a nofile like buffer
    vim.api.nvim_create_autocmd("BufWinEnter", {
        callback = function()
            vim.defer_fn(function()
                -- Once the buffer is loaded, call the highlight function
                M.select_line_range(start_line, end_line)
            end, 100) -- 100ms delay to give the file time to load
        end,
        once = true,
    })
end

return M
