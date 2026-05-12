local http = require "resty.http"
local cjson = require "cjson"
local jwt_decoder = require "kong.plugins.jwt.jwt_parser"

local JwtClaimsHeadersHandler = {
  PRIORITY = 900,
  VERSION  = "1.0.0",
}

function JwtClaimsHeadersHandler:access(conf)
  local auth_header = kong.request.get_header("Authorization")
  if not auth_header then
    return kong.response.exit(401, { message = "Missing Authorization header" })
  end

  local token = auth_header:match("^Bearer%s+(.+)$")
  if not token then
    return kong.response.exit(401, { message = "Invalid Authorization format" })
  end

  local jwt_obj, err = jwt_decoder:new(token)
  if err then
    return kong.response.exit(401, { message = "Invalid token: " .. tostring(err) })
  end

  local verified = jwt_obj:verify_signature(conf.secret_key)
  if not verified then
    return kong.response.exit(401, { message = "Invalid token signature" })
  end

  local claims = jwt_obj.claims
  if claims.exp and claims.exp < os.time() then
    return kong.response.exit(401, { message = "Token expired" })
  end

  if claims.sub then
    kong.service.request.set_header("X-User-Id", claims.sub)
  end
  if claims.email then
    kong.service.request.set_header("X-User-Email", claims.email)
  end

  local httpc = http.new()
  local res, req_err = httpc:request_uri(conf.users_url .. "/" .. claims.sub, {
    method = "GET",
    headers = {
      ["Content-Type"] = "application/json",
      ["X-Internal-Token"] = conf.internal_token,
    },
    ssl_verify = false,
  })

  if not res or res.status ~= 200 then
    return kong.response.exit(502, { message = "Error fetching user data" })
  end

  local ok, user = pcall(cjson.decode, res.body)
  if not ok or not user then
    return kong.response.exit(502, { message = "Error parsing user data" })
  end

  if user.is_blocked then
    return kong.response.exit(403, { message = "Account blocked" })
  end

  kong.service.request.set_header("X-User-Admin", tostring(user.is_admin == true))


end

return JwtClaimsHeadersHandler