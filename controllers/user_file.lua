
local UserFileService = require("services.user_file_service")
local Response = require("utils.response")
local lfs = require("lfs")

local UserFileController = {}

function UserFileController.upload(self)
    ngx.req.read_body()
    local files = ngx.req.get_post_args() -- or use a multipart parser
    local user_id = tonumber(self.params.user_id)
    local file = files.file -- assuming key is "file"

    if not user_id or not file then
        return Response.json(400, { error = "user_id and file required" })
    end

    -- save file to disk (example: ./uploads/userid/)
    local upload_dir = "./uploads/" .. user_id
    lfs.mkdir(upload_dir) -- create folder if not exists

    local filepath = upload_dir .. "/" .. file.filename
    local f = io.open(filepath, "wb")
    f:write(file.content) -- file.content from multipart parser
    f:close()

    local file_record = UserFileService.create_file(user_id, file.filename, filepath)
    return Response.json(201, file_record)
end

return UserFileController
