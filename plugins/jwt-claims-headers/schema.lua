return {
  name = "jwt-claims-headers",
  fields = {
    { config = {
        type = "record",
        fields = {
          { secret_key = { type = "string", required = true } },
          { algorithm  = { type = "string", default = "HS256" } },
        }
    }}
  }
}