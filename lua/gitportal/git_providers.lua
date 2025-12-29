-- CONFIGURATION FOR ALL SUPPORT GIT PROVIDERS

local function standard_line_range_parser(url)
    local start_line, end_line = nil, nil

    -- TODO: Is this robust enough?
    if string.find(url, "#L", 0, true) ~= nil then
        start_line = url:match("#L(%d+)")
        if string.find(url, "-", 0, true) ~= nil then
            end_line = url:match("#L%d+%-L?(%d+)$")
        end
    end

    if start_line ~= nil then
        if end_line == nil then
            end_line = start_line
        end
        start_line = tonumber(start_line)
        end_line = tonumber(end_line)
    end
    return start_line, end_line
end

-- ****
-- BITBUCKET
-- ****
local bitbucket = {
    assemble_permalink = function(remote_url, branch_or_commit, git_path)
        remote_url = remote_url:gsub("https://.-bitbucket%.org", "https://bitbucket.org", 1)
        return table.concat({ remote_url, "/src/", branch_or_commit.name, "/", git_path })
    end,
    generate_url_params = function(start_line, end_line)
        if start_line == end_line then
            return "#lines-" .. start_line
        else
            return "#lines-" .. start_line .. ":" .. end_line
        end
    end,
    name = "bitbucket",
    parse_line_range = function(url)
        local start_line, end_line = nil, nil
        if string.find(url, "#lines", 0, true) ~= nil then
            start_line = url:match("#lines%-(%d+)")
            if string.find(url, ":", 0, true) ~= nil then
                end_line = url:match("#lines%-%d+:(%d+)$")
            end
        end

        if start_line ~= nil then
            if end_line == nil then
                end_line = start_line
            end
            start_line = tonumber(start_line)
            end_line = tonumber(end_line)
        end
        return start_line, end_line
    end,
    -- bitbuck URLs ALWAYS use current commit hash
    always_use_commit_hash_in_url = true,
    regex = "/.+/[^/]+/([^/]+)/src/(.+)",
    ssh_str = "git@bitbucket.org",
    url = "https://bitbucket.org/",
}

-- ****
-- FORGEJO
-- ****
local forgejo = {
    assemble_permalink = function(remote_url, branch_or_commit, git_path)
        return table.concat({
            remote_url,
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
    always_use_commit_hash_in_url = false,
    name = "forgejo", -- completely self hosted
    parse_line_range = standard_line_range_parser,
    regex = "/.+/([^/]+)/src/%a+/(.+)",
    ssh_str = nil,
    url = nil,
}

local codeberg = {
    assemble_permalink = forgejo.assemble_permalink,
    generate_url_params = forgejo.generate_url_params,
    always_use_commit_hash_in_url = false,
    name = "codeberg", -- codeberg is hosting a forgejo instance
    parse_line_range = forgejo.parse_line_range,
    regex = forgejo.regex,
    ssh_str = "git@codeberg.org",
    url = "https://codeberg.org/",
}

-- ****
-- GITHUB
-- ****
local github = {
    assemble_permalink = function(remote_url, branch_or_commit, git_path)
        return table.concat({ remote_url, "/blob/", branch_or_commit.name, "/", git_path })
    end,
    generate_url_params = function(start_line, end_line)
        if start_line == end_line then
            return "#L" .. start_line
        else
            return "#L" .. start_line .. "-L" .. end_line
        end
    end,
    always_use_commit_hash_in_url = false,
    name = "github",
    parse_line_range = standard_line_range_parser,
    regex = "/.+/[^/]+/([^/]+)/blob/(.+)",
    ssh_str = "git@github.com",
    url = "https://github.com/",
}

-- ****
-- GITLAB
-- ****
local gitlab = {
    assemble_permalink = function(remote_url, branch_or_commit, git_path)
        return table.concat({ remote_url, "/-/blob/", branch_or_commit.name, "/", git_path })
    end,
    generate_url_params = function(start_line, end_line)
        if start_line == end_line then
            return "#L" .. start_line
        else
            return "#L" .. start_line .. "-" .. end_line
        end
    end,
    parse_line_range = standard_line_range_parser,
    always_use_commit_hash_in_url = false,
    name = "gitlab",
    regex = "/.+/([^/]+)/%-/blob/(.+)",
    ssh_str = "git@gitlab.com",
    url = "https://gitlab.com/",
}

-- ****
-- ONEDEV
-- ****
local onedev = {
    assemble_permalink = function(remote_url, branch_or_commit, git_path)
        return table.concat({
            remote_url,
            "/~files/",
            branch_or_commit.name,
            "/",
            git_path,
        })
    end,
    generate_url_params = function(start_line, end_line)
        return "?position=source-" .. start_line .. ".1-" .. end_line + 1 .. ".1"
    end,
    name = "onedev", -- completely self hosted
    parse_line_range = function(url)
        local first_line, second_line = nil, nil
        if string.find(url, "position=source", 0, true) ~= nil then
            first_line, second_line = url:match("position=source%-(%d+)%.%d+%-(%d+)%.")
        end
        if first_line ~= nil and second_line ~= nil then
            first_line = tonumber(first_line)
            second_line = tonumber(second_line)
        end
        return first_line, second_line
    end,
    always_use_commit_hash_in_url = false,
    regex = "/.+/([^/]+)/~files/(.+)",
    ssh_str = nil,
    url = nil,
}

-- ****
-- SOURCEHUT
-- ****
local sourcehut = {
    assemble_permalink = function(remote_url, branch_or_commit, git_path)
        return table.concat({ remote_url, "/tree/", branch_or_commit.name, "/item/", git_path })
    end,
    generate_url_params = function(start_line, _end_line)
        return "#L" .. start_line
    end,
    parse_line_range = standard_line_range_parser,
    always_use_commit_hash_in_url = false,
    name = "sr.ht",
    regex = "/.+/([^/]+)/tree/(.+)",
    ssh_str = "git@git.sr.ht",
    url = "https://git.sr.ht/",
}

local GIT_PROVIDERS = {
    bitbucket = bitbucket,
    codeberg = codeberg,
    forgejo = forgejo,
    github = github,
    gitlab = gitlab,
    onedev = onedev,
    sourcehut = sourcehut,
}

return GIT_PROVIDERS
