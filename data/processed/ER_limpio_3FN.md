# 🗄️ Modelo Entidad-Relación (3FN — Post-Cleanup) — Primeor E-Commerce

Documentación técnica del modelo de datos relacional normalizado en **Tercera Forma Normal (3FN)** para el proyecto **Primeor Solutions — E-Commerce Data Analytics**, una vez ejecutada la limpieza de datos (eliminación de duplicados exactos, tratamiento de nulos, estandarización de texto y recortes de espacios, normalización de fechas y conversión numérica de `sales`).

## 🧠 Explicación Concreta y Detallada del Modelo ER (3FN)

Para cumplir con **3FN** y asegurar integridad referencial y rendimiento óptimo en **MySQL 8.0**, cada tabla representa una única entidad o relación bien definida y cada atributo no clave depende exclusivamente de la clave primaria (`id`):

1. **Claves primarias surrogadas con `AUTO_INCREMENT` (`id`):** Cada entidad (`customers`, `locations`, `products`, `orders`, `order_items`) emplea un identificador entero autoincremental (`INT AUTO_INCREMENT PRIMARY KEY`) generado automáticamente por el motor SQL al poblar desde el dataset limpio. En `orders`, `id` es el identificador único interno del pedido al que apunta `order_items.order_id` (`FK`), mientras que `order_code` se mantiene como código de negocio indexado sin restricción `UNIQUE` individual para permitir pedidos distintos que reutilizan el mismo código en el origen.

2. **Restricciones `UNIQUE` en llaves naturales:** Se definen índices únicos compuestos o simples sobre las combinaciones de negocio (`(customer_name, segment)`, `(market, region, country, state)`, `(product_sku, product_name)`) para garantizar idempotencia en el ETL y evitar duplicación de registros maestros.

3. **Índices explícitos en claves foráneas (`FK`) y códigos:** Todas las columnas referenciales (`orders.customer_id`, `orders.location_id`, `order_items.order_id`, `order_items.product_id`) cuentan con restricciones `FOREIGN KEY` e índices dedicados (`INDEX`), además de `INDEX idx_orders_code (order_code)` para búsquedas rápidas por código de pedido.

4. **Separación de clientes, ubicaciones y catálogo (`customers`, `locations`, `products`):** Los datos descriptivos de cliente, geografía y producto se aíslan en tablas maestras independientes, eliminando dependencias transitivas y repetición de cadenas en cada línea de pedido.

5. **Cabecera de pedido y detalle de ítems (`orders` y `order_items`):** `orders` agrupa los atributos propios de la orden (`order_code`, `order_date`, `ship_date`, `ship_mode`, `order_priority`, `order_year`) vinculando al cliente y a la ubicación, mientras `order_items` almacena cada línea transaccional (`sales` como `DECIMAL(12,2)`, `quantity`, `discount`, `profit`, `shipping_cost`) referenciando a `orders.id` y `products.id`.

## 📊 Documentación Completa de Tablas, Campos y Relaciones

### 1. Tabla `customers`

- **Nombre:** `customers`
- **Descripción:** Almacena el catálogo depurado de clientes del e-commerce y su segmento comercial.
- **Uso en el sistema:** Permite analizar compras, recurrencia y comportamiento por cliente y por segmento (`segment`), sirviendo de base para consultas SQL y dashboards (Top Customers, Segment Analysis).
- **Restricciones e Índices:** `PRIMARY KEY (id)`, `UNIQUE KEY uq_customer_segment (customer_name, segment)`.

#### Campos de `customers`

| Campo | Tipo de dato | Descripción |
| ----- | ----- | ----- |
| `id` | `INT AUTO_INCREMENT` (PK) | Identificador único autoincremental del cliente en MySQL. |
| `customer_name` | `VARCHAR(150)` (NOT NULL) | Nombre del cliente limpio (o valor estándar asignado si faltaba en el origen). |
| `segment` | `VARCHAR(64)` (NOT NULL) | Segmento comercial del cliente (`Consumer`, `Corporate`, `Home Office`, etc.). |

#### Relaciones de `customers`

- `Uno a Muchos (1:N): customers -- Realizan --> orders`
  - **Ejemplo:** El cliente `Toby Braunhardt` (`customers.id = 1`, `segment = 'Consumer'`) realiza el pedido `orders.id = 10` (`order_code = 'AG-2011-2040'`).
  - **Campos que conllevan la relación:** `customers.id` (PK) ──▶ `orders.customer_id` (FK).

### 2. Tabla `locations`

- **Nombre:** `locations`
- **Descripción:** Representa las ubicaciones geográficas de entrega/operación (`market`, `region`, `country`, `state`) sin duplicarlas en cada línea de venta.
- **Uso en el sistema:** Habilita análisis geográficos por mercado, región, país y estado en SQL y Power BI (Sales by Region, Sales by Market, Market-wise revenue).
- **Restricciones e Índices:** `PRIMARY KEY (id)`, `UNIQUE KEY uq_location_hierarchy (market, region, country, state)`.

#### Campos de `locations`

| Campo | Tipo de dato | Descripción |
| ----- | ----- | ----- |
| `id` | `INT AUTO_INCREMENT` (PK) | Identificador único autoincremental de la ubicación geográfica. |
| `market` | `VARCHAR(64)` (NOT NULL) | Mercado global de operación (p. ej. `Africa`, `APAC`, `EU`, etc.). |
| `region` | `VARCHAR(64)` (NOT NULL) | Región comercial dentro del mercado. |
| `country` | `VARCHAR(100)` (NOT NULL) | País de destino del pedido. |
| `state` | `VARCHAR(120)` (NOT NULL) | Estado, departamento o provincia del destino. |

#### Relaciones de `locations`

- `Uno a Muchos (1:N): locations -- Reciben --> orders`
  - **Ejemplo:** La ubicación `Constantine`, `Algeria` (`locations.id = 5`, `market = 'Africa'`, `region = 'Africa'`) recibe el pedido `orders.id = 10`.
  - **Campos que conllevan la relación:** `locations.id` (PK) ──▶ `orders.location_id` (FK).

### 3. Tabla `products`

- **Nombre:** `products`
- **Descripción:** Contiene el catálogo limpio de productos con su código SKU de referencia, nombre sin espacios sobrantes, categoría y subcategoría.
- **Uso en el sistema:** Centraliza la información de producto para calcular rentabilidad, ventas, descuentos y pérdidas por producto, subcategoría y categoría.
- **Restricciones e Índices:** `PRIMARY KEY (id)`, `UNIQUE KEY uq_product_sku_name (product_sku, product_name)`, `INDEX idx_products_category (category, sub_category)`.

#### Campos de `products`

| Campo | Tipo de dato | Descripción |
| ----- | ----- | ----- |
| `id` | `INT AUTO_INCREMENT` (PK) | Identificador único autoincremental del producto en el modelo. |
| `product_sku` | `VARCHAR(64)` (NOT NULL) | Código de producto proveniente de `product_id` en el dataset limpio. |
| `product_name` | `VARCHAR(255)` (NOT NULL) | Nombre del producto sin espacios iniciales o finales. |
| `category` | `VARCHAR(100)` (NOT NULL) | Categoría principal del producto. |
| `sub_category` | `VARCHAR(100)` (NOT NULL) | Subcategoría del producto. |

#### Relaciones de `products`

- `Uno a Muchos (1:N): products -- Aparecen En --> order_items`
  - **Ejemplo:** El producto `Tenex Lockers, Blue` (`products.id = 20`, `category = 'Office Supplies'`, `sub_category = 'Storage'`) aparece en la línea de pedido `order_items.id = 100`.
  - **Campos que conllevan la relación:** `products.id` (PK) ──▶ `order_items.product_id` (FK).

### 4. Tabla `orders`

- **Nombre:** `orders`
- **Descripción:** Almacena la cabecera de cada pedido (`order_code`, fechas normalizadas, modo de envío, prioridad y año), vinculada a un cliente y una ubicación.
- **Uso en el sistema:** Permite contabilizar órdenes (`Total Orders`), analizar tendencias temporales (`Monthly Sales Trend`) y evaluar el uso de modos de envío (`Ship Mode`) y prioridades.
- **Restricciones e Índices:** `PRIMARY KEY (id)`, `INDEX idx_orders_code (order_code)`, `INDEX idx_orders_customer_id (customer_id)`, `INDEX idx_orders_location_id (location_id)`, `INDEX idx_orders_date (order_date)`.

#### Campos de `orders`

| Campo | Tipo de dato | Descripción |
| ----- | ----- | ----- |
| `id` | `INT AUTO_INCREMENT` (PK) | Identificador único autoincremental interno del pedido (referenciado por `order_items.order_id`). |
| `order_code` | `VARCHAR(64)` (NOT NULL) | Código de negocio del pedido proveniente de `order_id` en el dataset original (sin `UNIQUE` individual). |
| `customer_id` | `INT` (FK -> `customers.id`, NOT NULL) | Cliente asociado al pedido. |
| `location_id` | `INT` (FK -> `locations.id`, NOT NULL) | Ubicación geográfica asociada al pedido. |
| `order_date` | `DATE` (NOT NULL) | Fecha del pedido estandarizada a formato `DATE` (`YYYY-MM-DD`). |
| `ship_date` | `DATE` (NOT NULL) | Fecha de envío estandarizada a formato `DATE` (`YYYY-MM-DD`). |
| `ship_mode` | `VARCHAR(64)` (NOT NULL) | Modo de envío estandarizado (`Standard Class`, `Second Class`, etc.). |
| `order_priority` | `VARCHAR(32)` (NOT NULL) | Prioridad del pedido estandarizada (`Medium`, `High`, etc.). |
| `order_year` | `SMALLINT` (NOT NULL) | Año del pedido (`2011`–`2014`). |

#### Relaciones de `orders`

- `Muchos a Uno (N:1): orders -- Realizan --> customers`
  - **Ejemplo:** El pedido `orders.id = 10` (`order_code = 'AG-2011-2040'`) fue realizado por `Toby Braunhardt` (`customers.id = 1`).
  - **Campos que conllevan la relación:** `orders.customer_id` (FK) ──▶ `customers.id` (PK).

- `Muchos a Uno (N:1): orders -- Reciben --> locations`
  - **Ejemplo:** El pedido `orders.id = 10` está asociado a la ubicación `Constantine`, `Algeria` (`locations.id = 5`).
  - **Campos que conllevan la relación:** `orders.location_id` (FK) ──▶ `locations.id` (PK).

- `Uno a Muchos (1:N): orders -- Contienen --> order_items`
  - **Ejemplo:** El pedido `orders.id = 10` contiene el detalle de ítem `order_items.id = 100`.
  - **Campos que conllevan la relación:** `orders.id` (PK) ──▶ `order_items.order_id` (FK).

### 5. Tabla `order_items`

- **Nombre:** `order_items`
- **Descripción:** Representa cada línea de producto dentro de un pedido, con sus métricas financieras y de cantidad ya tipadas y limpias.
- **Uso en el sistema:** Es la tabla de hechos transaccional para calcular `Total Sales`, `Total Profit`, `Average Discount`, productos más rentables o con pérdidas, y órdenes con ganancia negativa.
- **Restricciones e Índices:** `PRIMARY KEY (id)`, `INDEX idx_order_items_order_id (order_id)`, `INDEX idx_order_items_product_id (product_id)`.

#### Campos de `order_items`

| Campo | Tipo de dato | Descripción |
| ----- | ----- | ----- |
| `id` | `INT AUTO_INCREMENT` (PK) | Identificador único autoincremental de la línea de pedido. |
| `order_id` | `INT` (FK -> `orders.id`, NOT NULL) | Identificador único interno del pedido (`orders.id`) al que pertenece esta línea. |
| `product_id` | `INT` (FK -> `products.id`, NOT NULL) | Producto incluido en esta línea. |
| `sales` | `DECIMAL(12,2)` (NOT NULL) | Monto de venta numérico limpio (sin comas de texto). |
| `quantity` | `INT` (NOT NULL) | Cantidad de unidades vendidas. |
| `discount` | `DECIMAL(5,4)` (NOT NULL) | Porcentaje/factor de descuento aplicado. |
| `profit` | `DECIMAL(12,2)` (NOT NULL) | Utilidad o pérdida neta de la línea tras limpieza de nulos. |
| `shipping_cost` | `DECIMAL(12,2)` (NOT NULL) | Costo de envío asociado a la línea. |

#### Relaciones de `order_items`

- `Muchos a Uno (N:1): order_items -- Contienen --> orders`
  - **Ejemplo:** La línea `order_items.id = 100` (`sales = 408.00`, `profit = 106.14`) pertenece al pedido `orders.id = 10`.
  - **Campos que conllevan la relación:** `order_items.order_id` (FK) ──▶ `orders.id` (PK).

- `Muchos a Uno (N:1): order_items -- Aparecen En --> products`
  - **Ejemplo:** La línea `order_items.id = 100` corresponde al producto `Tenex Lockers, Blue` (`products.id = 20`).
  - **Campos que conllevan la relación:** `order_items.product_id` (FK) ──▶ `products.id` (PK).
