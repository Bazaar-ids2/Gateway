local http = require "resty.http"
local cjson = require "cjson"
local jwt_decoder = require "kong.plugins.jwt.jwt_parser"

local CancelOrderOrchestrator = {
  PRIORITY = 800,
  VERSION  = "1.0.0",
}

local function get_user_id_from_token(conf)
  local auth_header = kong.request.get_header("Authorization")
  if not auth_header then
    return nil, "Missing Authorization header"
  end

  local token = auth_header:match("^Bearer%s+(.+)$")
  if not token then
    return nil, "Invalid Authorization format"
  end

  local jwt_obj, err = jwt_decoder:new(token)
  if err then
    return nil, "Invalid token: " .. tostring(err)
  end

  local verified = jwt_obj:verify_signature(conf.secret_key)
  if not verified then
    return nil, "Invalid token signature"
  end

  local claims = jwt_obj.claims
  if claims.exp and claims.exp < os.time() then
    return nil, "Token expired"
  end

  return claims.sub, nil
end

function CancelOrderOrchestrator:access(conf)
  local body = kong.request.get_raw_body()
  if not body then
    return kong.response.exit(400, { message = "Request body required" })
  end

  local ok, parsed = pcall(cjson.decode, body)
  if not ok or not parsed.status or parsed.status ~= "CANCELLED" then
    return -- no es cancelacion, dejar pasar al flujo normal
  end

  -- Es una cancelacion, orquestamos
  local user_id, err = get_user_id_from_token(conf)
  if err then
    return kong.response.exit(401, { message = err })
  end

  -- 1. Cancelar la orden en Orders
  local order_path = kong.request.get_path():gsub("/api/orders", "")
  local orders_url = conf.orders_url .. "/orders" .. order_path

  local httpc = http.new()
  local res, req_err = httpc:request_uri(orders_url, {
    method = "PATCH",
    body = body,
    headers = {
      ["Content-Type"] = "application/json",
      ["X-Internal-Token"] = conf.internal_token,
      ["X-User-Id"] = user_id,
    },
    ssl_verify = false,
  })

  if not res then
    return kong.response.exit(502, { message = "Error conectando con Orders: " .. tostring(req_err) })
  end

  if res.status ~= 200 then
    return kong.response.exit(res.status, res.body, {
      ["Content-Type"] = "application/json"
    })
  end

  -- 2. Parsear los items de la orden cancelada
  local order_ok, order_data = pcall(cjson.decode, res.body)
  if not order_ok then
    return kong.response.exit(500, { message = "Error parseando respuesta de Orders" })
  end

  local items = order_data.items
  if items and #items > 0 then
    local restock_body = {}
    for _, item in ipairs(items) do
      restock_body[tostring(item.productId)] = item.quantity
    end

    -- 3. Restaurar stock en Products
    local restock_res, restock_err = httpc:request_uri(conf.products_restock_url, {
      method = "POST",
      body = cjson.encode(restock_body),
      headers = {
        ["Content-Type"] = "application/json",
        ["X-Internal-Token"] = conf.internal_token,
      },
      ssl_verify = false,
    })

    if not restock_res or restock_res.status ~= 200 then
      kong.log.err("Error restaurando stock: ", restock_err or restock_res.body)
      -- No fallamos la cancelacion, ya se hizo. Logueamos el error.
    end
  end

  -- Devolver la respuesta de Orders al front
  return kong.response.exit(200, order_data, {
    ["Content-Type"] = "application/json"
  })
end

return CancelOrderOrchestrator
