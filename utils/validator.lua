local validate = require("lapis.validate")

local Validator = {}

function Validator.validate_request(input_table, rules)
    -- Lapis validate returns (true) OR (nil, error_msgs_table)
    local ok, errs = validate.validate(input_table, rules)
    if not ok then
        return false, errs
    end
    return true
end

return Validator
