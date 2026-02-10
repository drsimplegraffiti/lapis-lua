
local FileService = require("services.file_service")
local Response = require("utils.response")
local upload = require("resty.upload") -- for multipart/form-data

local FileController = {}

function FileController.upload(self)
    local user_id = tonumber(self.params.user_id)
    if not user_id then
        return Response.json(400, { error = "Invalid user_id" })
    end

    print("===================================>>>>>")

    local chunk_size = 4096
    local form, err = upload:new(chunk_size)
    if not form then
        return Response.json(500, { error = "Failed to init upload: " .. tostring(err) })
    end

    local filename, filedata = nil, ""
    form:set_timeout(10000) -- 10 sec

    while true do
        local typ, res, err = form:read()
        if not typ then
            return Response.json(500, { error = "Upload error: " .. tostring(err) })
        end

        if typ == "header" then
            local key = res[1]:lower()
            if key == "content-disposition" then
                local m = res[2]:match('filename="(.+)"')
                if m then
                    filename = m
                end
            end
        elseif typ == "body" then
            filedata = filedata .. res
        elseif typ == "part_end" then
            break
        elseif typ == "eof" then
            break
        end
    end

    if not filename then
        return Response.json(400, { error = "No file uploaded" })
    end

    local ok, file = pcall(FileService.save_file, user_id, filename, filedata)
    if not ok then
        return Response.json(500, { error = tostring(file) })
    end

    return Response.json(201, file)
end

function FileController.list(self)
    local user_id = tonumber(self.params.user_id)
    if not user_id then
        return Response.json(400, { error = "Invalid user_id" })
    end

    local ok, files = pcall(FileService.get_files, user_id)
    if not ok then
        return Response.json(500, { error = tostring(files) })
    end

    return Response.json(200, files)
end

return FileController
