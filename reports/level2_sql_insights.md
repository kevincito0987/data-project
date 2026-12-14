# Reporte de Insights — Level 2: Análisis SQL (`primeor_ecommerce_dw`)

Este documento resume los hallazgos obtenidos al ejecutar las 10 consultas analíticas estructuradas con CTEs en `sql/02_analytical_queries.sql` sobre la base `primeor_ecommerce_dw` (51,271 registros cargados en el modelo normalizado).

---

## 1. Resumen ejecutivo

* **Mercado líder en ingresos:** al ejecutar la consulta de ingresos por mercado (*Market-wise revenue analysis*), se observa que **APAC** lidera los ingresos totales con **3,468,475.00** (**28.90%** del total de ventas de **12,001,820.00**), seguida de **EU** con **2,838,652.00** (**23.65%**). En conjunto, APAC y EU concentran el **52.55%** de los ingresos.
* **Desbalance entre ingresos y ganancia por mercado:** al contrastar ingresos y ganancia en el análisis por mercado, **US** ocupa el cuarto lugar en ingresos (**1,968,522.00**, **16.40%**) pero registra la mayor ganancia acumulada mostrada en la tabla (**4,616,661.96**), superando a **APAC** (**678,822.49**) y **EU** (**415,080.12**).
* **Rentabilidad y descuentos por categoría:** en las consultas de ganancia promedio y descuentos por categoría, **Technology** destaca con **467.42** de ganancia promedio por ítem (**4,738,209.44** de ganancia total), mientras que **Furniture** presenta la menor ganancia promedio por ítem (**62.79** y **619,501.60** de ganancia total) y el mayor porcentaje promedio de descuento (**16.80%**, con picos de hasta **85.00%**).
* **Subcategorías críticas:** al ejecutar el análisis de subcategorías, **Copiers** sobresale por rentabilidad con **3,490,378.18** de ganancia total y **263.85%** de margen sobre ventas (**1,322,880.00**), mientras que **Tables** (en *Furniture*) aparece con ganancia acumulada negativa de **-345,513.91** (**-47.45%** de margen sobre **728,194.00** en ventas).
* **Predominio operativo de *Standard Class*:** según el análisis de modos de envío, **Standard Class** es el método más utilizado con **15,410** órdenes (**59.85%** de participación) y **30,764** líneas de detalle, con un promedio de **5.0** días de envío y **790,212.23** en costo total de envío.

---

## 2. Hallazgos detallados por consulta SQL

### Top 10 productos más rentables (*Top 10 profitable products*)
* Al ejecutar esta consulta, se observa que los 10 productos con mayor ganancia acumulada pertenecen a la categoría **Technology** y a la subcategoría **Copiers**, encabezados por **Canon imageCLASS 2200 Advanced Copier** (**176,399.51** de ganancia total), **Hewlett Wireless Fax, Digital** (**170,150.35**) y **Brother Fax Machine, High-Speed** (**145,625.16**).
* **Lectura de negocio:** el segmento de equipos de copiado y fax en *Technology* es un motor clave de margen dentro del catálogo.

### Top 10 clientes por ventas (*Top 10 customers by sales*)
* Al ejecutar esta consulta, se identifica que **Sean Miller** (*Home Office*, **35,131.00** en ventas, **27** órdenes) y **Greg Tran** (*Consumer*, **34,310.00** en ventas, **34** órdenes) encabezan el ranking de facturación entre los 10 clientes principales.
* **Lectura de negocio:** un alto volumen de compras no garantiza automáticamente ganancia positiva en todos los casos; al revisar la columna de ganancia de esos mismos 10 clientes en los resultados de la consulta, se evidencian casos con ganancia negativa (como **Brosina Hoffman** con **-20,400.27** o **Sean Miller** con **-4,478.40**) frente a clientes con ganancia alta como **Susan Pistek** (**79,637.91**).

### Ventas totales por región (*Region-wise total sales*)
* Al ejecutar esta consulta sobre las 13 regiones, **Central** encabeza las ventas con **2,672,709.00** (**22.27%** de participación y **5,640** órdenes), seguida de **South** (**1,518,772.00**, **12.65%**, **3,334** órdenes) y **North** (**1,217,332.00**, **10.14%**, **2,435** órdenes).
* **Lectura de negocio:** las tres regiones principales superan cada una el millón en ventas y concentran en conjunto el **45.06%** de la participación mostrada en los primeros puestos.

### Ganancia promedio por categoría (*Category-wise average profit*)
* Al ejecutar esta consulta, los resultados muestran:
  * **Technology:** **467.42** de ganancia promedio por ítem (**10,137** líneas, **4,738,209.44** de ganancia total).
  * **Office Supplies:** **114.50** de ganancia promedio por ítem (**31,267** líneas, **3,580,117.08** de ganancia total).
  * **Furniture:** **62.79** de ganancia promedio por ítem (**9,867** líneas, **619,501.60** de ganancia total).
* **Lectura de negocio:** *Office Supplies* aporta el mayor volumen de líneas (**31,267**), pero *Technology* genera más de cuatro veces la ganancia promedio por línea frente a *Furniture*.

### Categoría con mayor descuento (*Highest discount category*)
* Al ejecutar esta consulta, **Furniture** registra el mayor descuento promedio (**16.80%** y máximo de **85.00%**), seguida de **Office Supplies** (**13.74%** promedio, máximo **80.00%**) y **Technology** (**13.54%** promedio, máximo **70.00%**).
* **Lectura de negocio:** la combinación de descuentos elevados y menor ganancia promedio en *Furniture* sugiere revisar topes o reglas de descuento en esta categoría.

### Órdenes con ganancia negativa (*Orders with negative profit*)
* Al ejecutar esta consulta (filtrando órdenes con ganancia agregada negativa), se identifican **6,296** registros/órdenes con pérdida neta en el total reportado por la consulta, encabezadas por casos con pérdidas pronunciadas como la orden **US-2013-127586** (**-92,048.10** de ganancia sobre **935.00** de ventas en la región *South*).
* **Lectura de negocio:** conviene auditar las órdenes con pérdidas severas para detectar si responden a descuentos agresivos, devoluciones/ajustes o costos logísticos desproporcionados frente al monto de venta.

### Tendencia mensual de ventas (*Monthly sales trend*)
* Al ejecutar esta consulta sobre los **48** meses analizados, se observan fluctuaciones mes a mes desde el inicio de la serie (por ejemplo, **2011-01** con **97,714.00** en ventas y **216** órdenes, y **2011-02** con **91,152.00** y **183** órdenes, con una variación mensual de **-6,562.00**).
* **Lectura de negocio:** el seguimiento mensual con variación respecto al mes anterior (`mom_sales_diff`) permite detectar aceleraciones y caídas estacionales a lo largo de los 48 períodos.

### Análisis de ingresos por mercado (*Market-wise revenue analysis*)
* Al ejecutar esta consulta sobre los **7** mercados, se observa que **APAC** (**3,468,475.00**, **28.90%**), **EU** (**2,838,652.00**, **23.65%**), **LATAM** (**2,127,586.00**, **17.73%**) y **US** (**1,968,522.00**, **16.40%**) concentran la mayor parte de los ingresos y unidades despachadas.
* **Lectura de negocio:** **APAC** lidera en volumen de unidades (**41,193**) e ingresos, mientras que **US** sobresale en ganancia acumulada (**4,616,661.96**) en la vista ejecutada.

### Subcategorías de mayor desempeño (*Top-performing sub-categories*)
* Al ejecutar esta consulta (17 filas totales), **Phones** lidera en ventas (**1,614,212.00**, **696,787.75** de ganancia), seguida de **Chairs** (**1,456,362.00**, **297,979.00** de ganancia) y **Bookcases** (**1,421,135.00**, **162,938.13** de ganancia), mientras **Copiers** alcanza **1,322,880.00** en ventas con **3,490,378.18** de ganancia.
* **Lectura de negocio:** dentro de *Furniture*, **Chairs** y **Bookcases** aportan ventas y ganancias positivas, a diferencia de **Tables**, que reporta pérdida neta (**-345,513.91**).

### Análisis de uso de modos de envío (*Ship mode usage analysis*)
* Al ejecutar esta consulta sobre los **4** modos de envío, se observa:
  * **Standard Class:** **15,410** órdenes (**59.85%**), **30,764** líneas, **5.0** días promedio de envío, **790,212.23** en costo de envío y **7,188,520.00** en ventas.
  * **Second Class:** **5,142** órdenes (**19.97%**), **10,304** líneas, **3.2** días promedio de envío, **370,710.42** en costo de envío y **2,445,502.00** en ventas.
  * **First Class:** **3,847** órdenes (**14.94%**), **7,504** líneas, **2.2** días promedio de envío, **342,909.06** en costo de envío y **1,739,509.00** en ventas.
  * **Same Day:** **1,349** órdenes (**5.24%**), **2,699** líneas, **0.0** días promedio de envío, **128,217.67** en costo de envío y **628,289.00** en ventas.
* **Lectura de negocio:** la operación se apoya mayoritariamente en **Standard Class** por costo y escala, reservando *First Class* y *Same Day* para entregas más rápidas a menor volumen.