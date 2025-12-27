local commands = {
    browse_file = function()
        require("gitportal").open_file_in_browser()
    end,
    open_link = function()
        require("gitportal").open_file_in_neovim()
    end,
    copy_link_to_clipboard = function()
        require("gitportal").copy_link_to_clipboard()
    end,
}

vim.api.nvim_create_user_command("GitPortal", function(ev)
    local cmd = commands[ev.fargs[1] or "browse_file"]
    if cmd then
        cmd()
        return
    end

    require("gitportal.cli").log_error("unknown command")
end, {
    nargs = "?",
    complete = function()
        return vim.tbl_keys(commands)
    end,
})
