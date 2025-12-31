local commands = {
    browse_file = function(line1, line2)
        require("gitportal").open_file_in_browser({ line1 = line1, line2 = line2 })
    end,
    open_link = function()
        require("gitportal").open_file_in_neovim()
    end,
    copy_link_to_clipboard = function(line1, line2)
        require("gitportal").copy_link_to_clipboard({ line1 = line1, line2 = line2 })
    end,
}

vim.api.nvim_create_user_command("GitPortal", function(ev)
    local cmd = commands[ev.fargs[1] or "browse_file"]
    if cmd then
        if ev.range == 2 and cmd ~= commands.open_link then
            cmd(ev.line1, ev.line2)
        else
            cmd()
        end
        return
    end

    require("gitportal.cli").log_error("unknown command")
end, {
    nargs = "?",
    complete = function()
        return vim.tbl_keys(commands)
    end,
    range = true,
})
