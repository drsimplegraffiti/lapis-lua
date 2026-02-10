
local HealthController = {}

function HealthController.index()
  return { json = { status = "ok", service = "lapis" } }
end



return HealthController
