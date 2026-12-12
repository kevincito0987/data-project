# 📊 Primeor Solutions — E-Commerce Data Analytics Internship

Repositorio del proyecto práctico de **Data Analysis** desarrollado en el marco del programa de pasantía remota de **Primeor Solutions**, cubriendo limpieza y análisis inicial, modelado y consultas **SQL**, y visualización ejecutiva en **Power BI** sobre un dataset raw de e-commerce. 🚀

## 🛠️ Stack Tecnológico

* 🐳 **Entorno & Control de Versiones:** Docker, DevContainers, MySQL 8.0, Git / GitHub
* 🐍 **Procesamiento y Limpieza:** Python (`pandas`, `numpy`, `openpyxl`, `SQLAlchemy`) y Excel
* 🗄️ **Base de Datos y Consultas:** SQL (MySQL)
* 📈 **Visualización y BI:** Power BI (`.pbix`) y Reporte Ejecutivo en PDF

## 🎯 Alcance del Proyecto (Según Guía de la Pasantía)

* 🧹 **Nivel 1 — Data Understanding & Cleaning (Excel / Python):**
  * ✨ Eliminación de duplicados, tratamiento de nulos/faltantes, estandarización de texto, corrección de fechas y valores numéricos inválidos, y limpieza de espacios/formato
  * 📐 Métricas y análisis inicial: Total Sales, Total Profit, Average Discount, Top 5 productos por ventas, Top 5 productos con mayores pérdidas y ventas por región
  * 📉 Tablas dinámicas y gráficos: ventas por región, beneficio por categoría, análisis por segmento y tendencia mensual de ventas

* 🔍 **Nivel 2 — Data Analysis (SQL):**
  * 📥 Importación del dataset limpio a SQL
  * 💡 Consultas clave: Top 10 productos más rentables, Top 10 clientes por ventas, ventas totales por región, beneficio promedio por categoría, categoría con mayor descuento, órdenes con beneficio negativo, tendencia mensual de ventas, ingresos por mercado, subcategorías destacadas y uso de *Ship Mode*
  * 🧠 Síntesis de *insights* de negocio (mercado con mayores ingresos, categorías menos rentables, método de envío más usado, etc.)

* 📊 **Nivel 3 — Power BI Dashboard:**
  * 📌 **Página 1 — Executive Overview:** Total Sales, Total Profit, Total Orders y Average Discount
  * 🌍 **Página 2 — Sales Analysis:** Sales by Region, Sales by Market, Monthly Sales Trend y Category Performance
  * 👥 **Página 3 — Product & Customer Insights:** Top Products, Top Customers, Profit by Sub-Category y Segment Analysis
  * 🎨 Incluye *slicers*/filtros, visuales interactivos, tarjetas KPI, buen formato y paleta consistente

## 📁 Estructura Sugerida del Repositorio

```text
.
├── 🐳 .devcontainer/
│   ├── Dockerfile
│   └── devcontainer.json
├── 📂 data/
│   ├── raw/
│   └── processed/
├── 📗 excel/
├── 🗄️ sql/
├── 📊 powerbi/
├── 📄 reports/
├── 🐍 src/
├── ⚙️ docker-compose.yml
└── 📘 README.md
```

---

> ✨ *"Los datos crudos cuentan historias, pero la ingeniería disciplinada, el criterio analítico y el código limpio son los que convierten información en decisiones que lideran equipos."* 🚀