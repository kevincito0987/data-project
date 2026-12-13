# 🗄️ Modelo Entidad-Relación (Estado Actual / Raw) — Primeor E-Commerce

Documentación técnica del modelo de datos tal como se encuentra actualmente en `Dataset.csv` (51,325 registros y 21 columnas), antes de aplicar la limpieza y normalización en Tercera Forma Normal (3FN).

## 🧠 Explicación Concreta y Detallada del Estado Actual (Raw)

El archivo `Dataset.csv` está estructurado como una **tabla plana / desnormalizada** de líneas de pedido de e-commerce, donde en cada fila se mezclan datos de la orden, el cliente, la ubicación geográfica, el producto y las métricas financieras:

1. **Ausencia de clave primaria única explícita:** `order_id` aparece 25,029 veces distintas sobre 51,325 filas porque un mismo pedido puede contener múltiples productos/líneas, y además existen 54 filas duplicadas exactas.

2. **Inconsistencias de tipos, formato y nulos:**
   - `sales` viene como texto (`object`) con comas de miles en 2,632 valores (por ejemplo `'1,648'`), lo que impide sumarlo o promediarlo directamente sin conversión numérica previa.
   - `order_date` y `ship_date` mezclan formatos como `1/1/2011` y `13-01-2011`.
   - `customer_name` tiene 79 valores nulos y `profit` tiene 14 valores nulos.
   - `product_name` presenta espacios al inicio o al final en 16 registros.

3. **Dependencias y redundancia en tabla única:** Atributos de cliente (`customer_name`, `segment`), geografía (`country`, `state`, `market`, `region`) y producto (`product_id`, `product_name`, `category`, `sub_category`) se repiten a lo largo de múltiples órdenes/filas, y `year` coexiste con `order_date`.

## 📊 Documentación de la Entidad Actual, Campos y Relaciones Lógicas

### 1. Tabla / Vista Plana `raw_ecommerce_orders` (origen `Dataset.csv`)

- **Nombre:** `raw_ecommerce_orders`
- **Descripción:** Representación tabular cruda de cada línea de detalle de pedido exportada en `Dataset.csv`.
- **Uso en el sistema:** Sirve como punto de partida para la auditoría de calidad de datos, limpieza (Nivel 1) y posterior separación/normalización hacia el modelo en 3FN.

#### Campos de `raw_ecommerce_orders`

| Campo | Tipo de dato en `Dataset.csv` | Descripción |
| ----- | ----- | ----- |
| `order_id` | `TEXT / VARCHAR` (no único) | Identificador del pedido; se repite cuando hay varios productos por orden. |
| `order_date` | `TEXT / VARCHAR` | Fecha del pedido con formatos mixtos (`M/D/YYYY` o `DD-MM-YYYY`). |
| `ship_date` | `TEXT / VARCHAR` | Fecha de envío con formatos mixtos (`M/D/YYYY` o `DD-MM-YYYY`). |
| `ship_mode` | `TEXT / VARCHAR` | Modo de envío (4 valores distintos en el dataset crudo). |
| `customer_name` | `TEXT / VARCHAR` (79 nulos) | Nombre del cliente (795 valores únicos en el crudo). |
| `segment` | `TEXT / VARCHAR` | Segmento del cliente (3 valores: p. ej. `Consumer`, `Home Office`, etc.). |
| `state` | `TEXT / VARCHAR` | Estado, provincia o subdivisión geográfica (1,094 valores únicos). |
| `country` | `TEXT / VARCHAR` | País del envío/cliente (147 valores únicos). |
| `market` | `TEXT / VARCHAR` | Mercado macro de operación (7 valores únicos). |
| `region` | `TEXT / VARCHAR` | Región comercial (13 valores únicos). |
| `product_id` | `TEXT / VARCHAR` | Código de producto (10,290 valores únicos). |
| `category` | `TEXT / VARCHAR` | Categoría principal del producto (3 valores: p. ej. `Office Supplies`, `Furniture`, etc.). |
| `sub_category` | `TEXT / VARCHAR` | Subcategoría del producto (17 valores únicos). |
| `product_name` | `TEXT / VARCHAR` (16 con espacios) | Nombre descriptivo del producto (3,788 valores únicos). |
| `sales` | `TEXT / VARCHAR` (con comas en miles) | Monto de venta registrado como texto en el archivo crudo. |
| `quantity` | `INTEGER` | Cantidad de unidades en la línea del pedido. |
| `discount` | `FLOAT / DECIMAL` | Descuento aplicado en la línea. |
| `profit` | `FLOAT / DECIMAL` (14 nulos) | Ganancia o pérdida (`profit` negativo) de la línea. |
| `shipping_cost` | `FLOAT / DECIMAL` | Costo de envío asociado a la línea. |
| `order_priority` | `TEXT / VARCHAR` | Prioridad de la orden (4 valores distintos). |
| `year` | `INTEGER` | Año asociado al registro (`2011` a `2014`). |

#### Relaciones Implícitas en el Estado Actual (Sin Claves Foráneas)

- `Relación Implícita (1:N): order_id -- Agrupa Líneas De --> order_lines (misma tabla plana)`
  - **Ejemplo:** El pedido `IN-2011-47883` en la fecha `1/1/2011` aparece en múltiples filas (incluyendo `OFF-SU-10000618` y `FUR-FU-10003447`) para el cliente `Joseph Holt`.
  - **Campos que conllevan la relación:** `order_id` repetido dentro de la misma tabla plana sin tabla `orders` ni `order_items` separada.

- `Relación Implícita (1:N): customer_name -- Asocia Pedidos De --> orders / order_lines`
  - **Ejemplo:** El cliente `Toby Braunhardt` (`Consumer`) figura en el pedido `AG-2011-2040` en `Constantine`, `Algeria`.
  - **Campos que conllevan la relación:** `customer_name` y `segment` repetidos en cada fila en lugar de referenciar un `customer_id`.

- `Relación Implícita (1:N): product_id -- Describe Productos En --> order_lines`
  - **Ejemplo:** El código `OFF-TEN-10000025` corresponde a `Tenex Lockers, Blue` dentro de `Office Supplies` / `Storage`.
  - **Campos que conllevan la relación:** `product_id`, `product_name`, `category` y `sub_category` repetidos en cada fila sin tabla `products` separada.
