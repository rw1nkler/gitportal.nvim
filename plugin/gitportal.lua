local commands = {
    browse_file = "browse_file",
    copy_link_to_clipboard = "copy_link_to_clipboard",
    open_link = "open_link",
}

vim.api.nvim_create_user_command("GitPortal", function(opts)
    local gitportal = require("gitportal")
    local cmd = opts.fargs[1] or commands.browse_file
    if cmd == commands.browse_file then
        gitportal.open_file_in_browser({ line1 = opts.line1, line2 = opts.line2 })
    elseif cmd == commands.copy_link_to_clipboard then
        gitportal.copy_link_to_clipboard({ line1 = opts.line1, line2 = opts.line2 })
    elseif cmd == commands.open_link then
        gitportal.open_file_in_neovim({ url = opts.fargs[2] })
    end
end, {
    desc = "GitPortal command interface",
    nargs = "*",
    range = true,
    complete = function(arglead, cmdline, curcol)
        if cmdline:match("GitPortal%s+%S*$") and (curcol >= #cmdline) then
            local cmds = vim.tbl_values(commands)
            if vim.list_contains(vim.opt.wildoptions:get(), "fuzzy") then
                return #arglead == 0 and cmds or vim.fn.matchfuzzy(cmds, arglead)
            else
                return vim.iter(cmds)
                    :filter(function(cmd)
                        return cmd:match("^" .. arglead)
                    end)
                    :totable()
            end
        end
    end,
})
