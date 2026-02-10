local Response = {}

function Response.json(status, data)
  return { status = status, json = data }
end

return Response
