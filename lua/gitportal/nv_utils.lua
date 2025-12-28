-- These are utils that do vim things like find what lines are highlighted in visual mode
local M = {}

function M.is_valid_buffer_type()
    -- In the context of gitportal, a valid buffer type is one that we can open in github!
    local buftype = vim.api.nvim_get_option_value("buftype", {
      buf = vim.api.nvim_get_current_buf()
    })
    return buftype ~= "nofile"
end

function M.open_file(file_name)
    vim.cmd("edit " .. file_name)
end

function M.user_in_visual_mode()
    if vim.fn.mode() ~= "v" and vim.fn.mode() ~= "V" then
        return false
    else
        return true
    end
end

function M.enter_visual_mode()
    vim.api.nvim_feedkeys("v", "n", true)
end

function M.highlight_line_range(start_line, end_line)
    -- Given a visual line range, highlight the lines!
    local bufnr = vim.api.nvim_get_current_buf()
    local ns_id = vim.api.nvim_create_namespace("")
    -- The lines are 0 indexed.
    local start_line = math.max(0, start_line - 1)
    local end_col = (vim.api.nvim_buf_line_count(0) == end_line) and -1 or 0

    vim.highlight.range(bufnr, ns_id, "Visual", { start_line, 0 }, { end_line, end_col }, "v")

    -- Create an auto command that clears the highlight when leaving visual mode
    vim.api.nvim_create_autocmd("ModeChanged", {
        callback = function()
            if not M.user_in_visual_mode() then
                vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)
                return true  -- remove the autocommand
            end
        end,
    })

    -- set the users cursor pos. it's not 0 indexed.
    vim.api.nvim_win_set_cursor(0, { end_line, 0 })
end

function M.highlight_line_range_for_new_buffer(start_line, end_line)
    -- Sets up an autocommand with delay that waits for a new buffer to be entered
    -- before triggering. Used for entering and highlighting a file from a nofile like buffer
    vim.api.nvim_create_autocmd("BufWinEnter", {
        callback = function()
            vim.defer_fn(function()
                -- Once the buffer is loaded, call the highlight function
                M.highlight_line_range(start_line, end_line)
                M.enter_visual_mode()
            end, 100) -- 100ms delay to give the file time to load
        end,
        once = true,
    })
end

return M
