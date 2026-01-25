local M = {}

-- TODO: Is this robust enough?
local function parse_line_range(url)
    local start_line = url:match("#L(%d+)")
    if start_line then
        local end_line = url:match("#L%d+%-L?(%d+)$")
        return tonumber(start_line), tonumber(end_line or start_line)
    end
end

M.bitbucket = {
    name = "bitbucket",
    url = "https://bitbucket.org/",
    ssh_str = "git@bitbucket.org",
    regex = "/.+/[^/]+/([^/]+)/src/(.+)",
    always_use_commit_hash_in_url = true,

    assemble_permalink = function(host_url, branch_or_commit, git_path)
        host_url = host_url:gsub("https://.-bitbucket%.org", "https://bitbucket.org", 1)
        return table.concat({ host_url, "/src/", branch_or_commit.name, "/", git_path })
    end,

    generate_url_params = function(start_line, end_line)
        if start_line == end_line then
            return "#lines-" .. start_line
        else
            return "#lines-" .. start_line .. ":" .. end_line
        end
    end,

    parse_line_range = function(url)
        local start_line = url:match("#lines%-(%d+)")
        if start_line then
            local end_line = url:match("#lines%-%d+:(%d+)$")
            return tonumber(start_line), tonumber(end_line or start_line)
        end
    end,
}

M.forgejo = {
    name = "forgejo", -- completely self hosted
    regex = "/.+/([^/]+)/src/%a+/(.+)",

    assemble_permalink = function(host_url, branch_or_commit, git_path)
        return table.concat({
            host_url,
            "/src/",
            branch_or_commit.type,
            "/",
            branch_or_commit.name,
            "/",
            git_path,
        })
    end,

    generate_url_params = function(start_line, end_line)
        if start_line == end_line then
            return "#L" .. start_line
        else
            return "#L" .. start_line .. "-L" .. end_line
        end
    end,

    parse_line_range = parse_line_range,
}

M.codeberg = {
    name = "codeberg", -- codeberg is hosting a forgejo instance
    url = "https://codeberg.org/",
    ssh_str = "git@codeberg.org",
    regex = M.forgejo.regex,
    assemble_permalink = M.forgejo.assemble_permalink,
    generate_url_params = M.forgejo.generate_url_params,
    parse_line_range = M.forgejo.parse_line_range,
}

M.github = {
    name = "github",
    url = "https://github.com/",
    ssh_str = "git@github.com",
    regex = "/.+/[^/]+/([^/]+)/blob/(.+)",

    assemble_permalink = function(host_url, branch_or_commit, git_path)
        return table.concat({ host_url, "/blob/", branch_or_commit.name, "/", git_path })
    end,

    generate_url_params = function(start_line, end_line)
        if start_line == end_line then
            return "#L" .. start_line
        else
            return "#L" .. start_line .. "-L" .. end_line
        end
    end,

    parse_line_range = parse_line_range,
}

M.gitlab = {
    name = "gitlab",
    url = "https://gitlab.com/",
    ssh_str = "git@gitlab.com",
    regex = "/.+/([^/]+)/%-/blob/(.+)",

    assemble_permalink = function(host_url, branch_or_commit, git_path)
        return table.concat({ host_url, "/-/blob/", branch_or_commit.name, "/", git_path })
    end,

    generate_url_params = function(start_line, end_line)
        if start_line == end_line then
            return "#L" .. start_line
        else
            return "#L" .. start_line .. "-" .. end_line
        end
    end,

    parse_line_range = parse_line_range,
}

M.onedev = {
    name = "onedev", -- completely self hosted
    regex = "/.+/([^/]+)/~files/(.+)",

    assemble_permalink = function(host_url, branch_or_commit, git_path)
        return table.concat({ host_url, "/~files/", branch_or_commit.name, "/", git_path })
    end,

    generate_url_params = function(start_line, end_line)
        return "?position=source-" .. start_line .. ".1-" .. end_line + 1 .. ".1"
    end,

    parse_line_range = function(url)
        local first_line, second_line = url:match("position=source%-(%d+)%.%d+%-(%d+)%.")
        if first_line and second_line then
            return tonumber(first_line), tonumber(second_line)
        end
    end,
}

M.sourcehut = {
    name = "sr.ht",
    url = "https://git.sr.ht/",
    ssh_str = "git@git.sr.ht",
    regex = "/.+/([^/]+)/tree/(.+)",

    assemble_permalink = function(host_url, branch_or_commit, git_path)
        return table.concat({ host_url, "/tree/", branch_or_commit.name, "/item/", git_path })
    end,

    generate_url_params = function(start_line, _end_line)
        return "#L" .. start_line
    end,

    parse_line_range = parse_line_range,
}

return M
