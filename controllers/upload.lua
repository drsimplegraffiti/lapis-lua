local magick = require("magick")
local Response = require("utils.response")

local UploadController = {}

function UploadController.upload_avatar(self)
    -- 1. Check if file exists in multipart params
    local file = self.params.avatar

    if not file then
        return Response.json(400, { error = "No file uploaded" })
    end

    -- 2. Define paths
    -- Use self.user.sub (assuming it's from a JWT or session)
    local extension = file.filename:match("^.+(%..+)$") or ".jpg"
    local filename = "user_" .. self.user.sub .. "_thumb" .. extension
    local save_path = "static/uploads/" .. filename

    -- 3. Process with Magick (LuaJIT FFI)
    local success, err = pcall(function()
        -- Load from binary string (blob)
        local img = magick.load_image_from_blob(file.content)
        
        if not img then
            error("Could not decode image data")
        end

        -- Resize and crop to 200x200 square
        -- The '#' suffix handles the center cropping automatically
        img:thumb("200x200#")
        
        -- Save the processed file to disk
        img:write(save_path)
        
        -- Clean up C memory
        img:destroy()
    end)

    -- 4. Error Handling
    if not success then
        ngx.log(ngx.ERR, "Magick Processing Error: ", err)
        return Response.json(500, { 
            error = "Failed to process image",
            details = err 
        })
    end

    -- 5. Return Success
    return Response.json(200, {
        message = "Upload successful",
        url = "/static/uploads/" .. filename,
        filename = filename
    })
end

return UploadController
