# Gateway (Kong)

Este repositorio contiene la configuración del API Gateway del proyecto, construido utilizando Kong en modo declarativo (DB-less).

## Rutas (preliminares)

| Prefix de Ruta (Gateway) | Microservicio Destino     |
| :----------------------- | :------------------------ |
| `/api/auth`              | **Users Service**         |
| `/api/users`             | **Users Service**         |
| `/api/admin/users`       | **Users Service**         |
| `/api/products`          | **Products Service**      |
| `/api/category`          | **Products Service**      |
| `/api/vouchers`          | **Products Service**      |
| `/api/wishlist`          | **Products Service**      |
| `/api/orders`            | **Orders Service**        |
| `/api/carts`             | **Cart Service**          |
| `/api/notifications`     | **Notifications Service** |

## Plugins (preliminares)

- **CORS:** Permitido desde cualquier origen (`*`) para los métodos `GET, POST, PUT, DELETE, OPTIONS, PATCH` con headers `Authorization, Content-Type, Accept`.
- **Rate Limiting global:** 100 peticiones por minuto y 1000 por hora por IP.
- **Rate Limiting en `/api/auth`:** 10 peticiones por minuto y 50 por hora por IP.
- **Request Transformer global:** Agrega el header `X-Internal-Token` a todos los requests para comunicación interna entre servicios.
- **jwt-claims-headers** (rutas con JWT): Valida el token Bearer, consulta el estado real del usuario en Users Service e inyecta los siguientes headers hacia los servicios:
  - `X-User-Id`: ID del usuario extraído del token.
  - `X-User-Email`: Email del usuario extraído del token.
  - `X-User-Admin`: `true` o `false` según el estado real en la base de datos.
  - Si el usuario está bloqueado, rechaza el request con `403`.
- **cancel-order-orchestrator** (ruta `/api/orders`): Intercepta requests `PATCH` con `status: CANCELLED`, orquesta la cancelación y luego restaura el stock.
- **request-transformer** (ruta `/api/orders/mercadoPago/payments`): Agrega `X-Internal-Token` y redirige el webhook de MercadoPago al endpoint correcto.
