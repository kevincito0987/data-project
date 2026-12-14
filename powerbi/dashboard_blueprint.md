# Blueprint del Dashboard — Level 3 (Power BI)

## Página 1: Executive Overview
- **4 Tarjetas (Cards):** `Total Sales`, `Total Profit`, `Total Orders`, `Average Discount` (formato porcentaje).
- **Segmentadores (Slicers):** `year`, `market`, `category`.
- **Gráfico de apoyo:** Columnas agrupadas con `category` en el eje y `Total Sales` + `Total Profit` en valores.

## Página 2: Sales Analysis
- **Sales by Region:** Barras horizontales con `region` y `Total Sales` (orden descendente).
- **Sales by Market:** Barras horizontales o columnas con `market` y `Total Sales` (orden descendente).
- **Monthly Sales Trend:** Gráfico de líneas con `order_date` (jerarquía Año/Mes o `YYYY-MM` ordenado cronológicamente) y `Total Sales`.
- **Category Performance:** Columnas o gráfico combinado con `category` y `Total Sales` / `Profit Margin %`.

## Página 3: Product & Customer Insights
- **Top Products:** Barras horizontales con `product_name` y `Total Sales` (filtro Top N = 10 por `Total Sales`).
- **Top Customers:** Barras horizontales con `customer_name` y `Total Sales` (filtro Top N = 10 por `Total Sales`, agregando `Total Profit` en información sobre herramientas o columnas).
- **Profit by Sub-Category:** Barras horizontales con `sub_category` y `Total Profit` (ordenado de mayor a menor para destacar pérdidas como `Tables`).
- **Segment Analysis:** Gráfico de anillo (Donut) o barras con `segment` (`Consumer`, `Corporate`, `Home Office`) y `Total Sales`.