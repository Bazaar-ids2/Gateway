# Gateway (Kong)

Este repositorio contiene la configuración del API Gateway del proyecto, construido utilizando Kong en modo declarativo (DB-less).

## Rutas (preliminares)

| Prefix de Ruta (Gateway) | Microservicio Destino     |
| :----------------------- | :------------------------ |
| `/api/auth`              | **Users Service**         |
| `/api/users`             | **Users Service**         |
| `/api/products`          | **Products Service**      |
| `/api/category`          | **Products Service**      |
| `/api/vouchers`          | **Products Service**      |
| `/api/orders`            | **Orders Service**        |
| `/api/carts`             | **Cart Service**          |
| `/api/notifications`     | **Notifications Service** |

## Plugins (preliminares)

Este Gateway aplica los siguientes controles globales o por ruta:

- **CORS:** Permitido desde cualquier origen (`*`) para los métodos `GET, POST, PUT, DELETE, OPTIONS, PATCH`.
- **Global Rate Limiting:** Limita el tráfico a 100 peticiones por minuto y 1000 por hora por cada dirección IP, protegiendo los servicios de ataques de denegación de servicio (DDoS).
