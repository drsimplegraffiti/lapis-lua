
local resty_sha256 = require "resty.sha256"
local str = require "resty.string"

local Hash = {}

function Hash.hash_password(password)
    local sha256 = resty_sha256:new()
    sha256:update(password)
    return str.to_hex(sha256:final())
end

function Hash.verify_password(plain, hashed)
    return Hash.hash_password(plain) == hashed
end

return Hash
