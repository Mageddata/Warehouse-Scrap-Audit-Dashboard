# Warehouse-Scrap-Audit-Dashboard
Warehouse Scrap Audit Dashboard (SQL Server &amp; Power BI)
# Warehouse Scrap Audit Dashboard (SQL Server & Power BI)

## 📌 Project Overview
An end-to-end supply chain analytics project designed to audit inventory write-offs (scrap) across warehouses, storage types, operating models, and individual SKUs. By combining modular **SQL Server views** with an interactive **Power BI dashboard**, this project identifies root causes of scrap and isolates outlier facilities performing significantly above the network baseline.

---

## 🎯 Business Objectives
- Quantify total financial and unit losses from inventory scrap across the warehouse network.
- Break down scrap costs by root cause: **Expired**, **Damaged in Handling**, and **Quality Reject**.
- Establish an unbiased network baseline (`SCRAP_TO_ISSUE_PCT`) by excluding extreme outlier warehouses.
- Identify which warehouse types (`Cold Storage`, `Regional Hub`, `Distribution Center`, `Bonded Warehouse`), operating models (`Owned` vs. `3PL`), and SKUs drive the majority of write-offs.

---

## 🛠️ Tech Stack & Tools
- **SQL Server:** Data modeling, aggregation, modular views, and KPI calculations.
- **Power BI Desktop:** Interactive reporting, DAX measures, and visual storytelling.
- **GitHub:** Version control and project documentation.

---

## 🗄️ Data Architecture (SQL Views)
The analysis relies on two integrated SQL Server views:

1. **`warehouses_performance`**
   - Aggregates warehouse-level performance metrics including total scrap cost/units, root-cause breakdowns (`Expired`, `Damaged in Handling`, `Quality Reject`), operating model, warehouse type, and `SCRAP_TO_ISSUE_PCT`.
2. **`warehouse_scrap_by_sku`**
   - Provides granular SKU-level scrap attribution inside each warehouse, enabling drill-down analysis into the top offending items driving facility losses.

---

## 📊 Dashboard Preview
*(Replace the path below with your actual screenshot filename after uploading it to the repository)*

![Warehouse Scrap Audit Dashboard](assets/dashboard_preview.png)

---

## 🔍 Key Findings
- **Total Scrap Exposure:** **$66.59K** across **531 units**.
- **Breakdown by Root Cause:**
  - **Expired Cost:** $26.15K
  - **Damaged in Handling Cost:** $21.27K
  - **Quality Reject Cost:** $19.17K
- **Outlier Warehouses vs. Network Baseline:**
  - The network baseline `SCRAP_TO_ISSUE_PCT` (excluding outliers) is **`0.10875` (~0.11)**.
  - **`WH-03` (`1.41`)** and **`WH-09` (`1.26`)** significantly exceed the baseline (~13x and ~11.5x respectively), accounting for the majority of the network's scrap problem.
- **Storage Type Impact:** **Cold Storage** facilities represent the largest share of scrap cost (**$49.93K / 74.98%** of total scrap).

---

## 📂 Repository Structure
```text
├── sql/
│   └── warehouse_scrap_views.sql        # SQL Server scripts for views & baseline logic
├── powerbi/
│   └── Warehouse_Scrap_Audit_Dashboard.pbix
├── assets/
│   └── dashboard_preview.png            # Dashboard screenshot
└── README.md
