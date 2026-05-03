return {
  name = "cancel-order-orchestrator",
  fields = {
    { config = {
        type = "record",
        fields = {
          { orders_url = { type = "string", required = true } },
          { products_restock_url = { type = "string", required = true } },
          { internal_token = { type = "string", required = true } },
          { secret_key = { type = "string", required = true } },
          { algorithm = { type = "string", default = "HS256" } },
        }
    }}
  }
}
