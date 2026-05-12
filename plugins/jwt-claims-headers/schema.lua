return {
  name = "jwt-claims-headers",
  fields = {
    { config = {
        type = "record",
        fields = {
          { secret_key = { type = "string", required = true } },
          { algorithm  = { type = "string", default = "HS256" } },
          { users_url = { type = "string", default = "${USERS_URL}" } },
          { internal_token = { type = "string", default = "${INTERNAL_SECRET_TOKEN}" } }
        }
    }}
  }
}