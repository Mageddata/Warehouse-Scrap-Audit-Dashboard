/*** EXPLORE stock_movements TABLE ***/


/** CHECK WHERE ARE NULL VALUES IN COLUMN 'movement_value_usd'**/

/*so as i found 1909 null values in stock_movements table, so i found out that 
1153 in 'movement_value_usd' Column  (1076 in ISSUE IN 'movement_type),  
and 756 in' unit_cost_usd'  (719 in ISSUE in movement_type)  */
SELECT *
FROM stock_movements;


SELECT movement_type, COUNT(*) AS TOTAL_NULLS
FROM stock_movements
WHERE movement_value_usd IS NULL
GROUP BY movement_type;

/* CHECK WHERE ARE NULL VALUES IN COLUMN 'unit cost usd'*/
SELECT movement_type, COUNT(*) AS TOTAL_NULLS
FROM stock_movements
WHERE unit_cost_usd  IS NULL
GROUP BY movement_type;

/* CHECK IF THERE IS RELATION BETWEEN NULLS IN 'movement_value_usd' AND 'unit_cost_usd'*/ 


SELECT COUNT(*) - COUNT(unit_cost_usd)
FROM stock_movements
WHERE movement_value_usd IS NULL;


/**  AS WE FOUND 756 NULL VALUES IN'unit_cost_usd' ARE COMMON WITH 'movement_value_usd' I CHECK WHERE ARE THE 397 OTHER ROWS  **/

SELECT *
FROM stock_movements
WHERE movement_value_usd IS NULL AND unit_cost_usd IS NOT NULL;


SELECT movement_type,MAX(quantity)AS MAX_QUAN, MIN(quantity)AS MIN_QUAN
FROM stock_movements
GROUP BY movement_type


/*** EXPLORE SKUS TABLE ***/
/** SO I FOUND THAT 3 ROWS ARE NULL IN 'unit_weight_kg' BUT 'unit_cost_usd' IS NOT NULL AND WE HAVE DATA TO FILL THESE 3 ROWS **/
SELECT *
FROM skus

WHERE unit_weight_kg IS NULL;
SELECT *
FROM stock_movements
WHERE sku_id = 'SKU-0442'OR sku_id = 'SKU-0552' OR sku_id = 'SKU-0561';

SELECT *
FROM suppliers
/** FILL 'unit_weight_kg' with products from AVG OF the same subcategory **/
SELECT ROUND(AVG(unit_weight_kg),2)
FROM skus
WHERE subcategory = 'Ambient'

/** FIRST GET THE AVG OF EVERY SUBCATEGORY **/

SELECT subcategory, ROUND(AVG(unit_weight_kg),2) AS AVG_WEIGHT 
FROM skus
WHERE subcategory IN('Ambient', 'Belts')
GROUP BY subcategory

/** UPDATE THE TABLE WITH THE VALUES THAT WE GOT **/


SELECT *
FROM skus

SELECT *
FROM skus
WHERE sku_id ='SKU-0147'

/** CHECK WHICH 'sku_id' has 'movement_value_id' null **/

SELECT  sku_id,movement_value_usd,COUNT(movement_id)
FROM stock_movements
WHERE movement_value_usd is null
GROUP BY sku_id,movement_value_usd


/** CHECK THE 'SKU_ID' IN skus table **/
SELECT sku_id, unit_cost_usd
FROM skus
WHERE sku_id IN ('SKU-0147' , 'SKU-0193', 'SKU-0220', 'SKU-0226', 'SKU-0328', 'SKU-0550')


/* CHECK Supplier_id */
SELECT warehouse_id,reason_code ,COUNT(*) AS null_supplier_rows
FROM stock_movements 
WHERE supplier_id IS NULL
GROUP BY warehouse_id,reason_code
ORDER BY null_supplier_rows DESC

SELECT movement_type, Count(*) 
FROM stock_movements
WHERE supplier_id IS NULL
GROUP BY movement_type
/* NO ISSUE */
SELECT movement_type,MIN(movement_value_usd)AS MIN_MOVEMENT,MAX(movement_value_usd)AS MAX_MOVEMENT
FROM stock_movements
GROUP BY movement_type


/*** EXPLORING INVENTORY SNAPSHOTS ***/


/* CHECK IF THERE IS NULL VALUE IN opening_quantity, OR closing_quantity, OR closing_value_usd */

SELECT * 
FROM inventory_snapshots
WHERE opening_quantity IS NULL OR closing_quantity IS NULL OR closing_value_usd IS NULL



/* CHECK  (opening_quantity)  (receipts_quantity)  (issues_quantity) (adjustments_quantity)  ARE CALCULATED CORRECTLY*/
SELECT * 
FROM inventory_snapshots
USE globalwarehouse;
SELECT snapshot_id, (opening_quantity) + (receipts_quantity) - (issues_quantity) + (adjustments_quantity) AS TOTAL 
FROM inventory_snapshots
WHERE (opening_quantity) + (receipts_quantity) - (issues_quantity) + (adjustments_quantity) <> closing_quantity


/* CHECK IF abc_class HAS NULL VALUE */
SELECT * 
FROM inventory_snapshots
WHERE abc_class IS NULL


/* FOUND ALL CLEAN */

/*** CHECK suppliers TABLE  ***/

SELECT *
FROM suppliers

SELECT *
FROM suppliers
WHERE lead_time_days IS NULL


/* FOUND ALL CLEAN  "lead_time_days", "supplier_name", "country" */



/*** CHECK warehouses TABLE  ***/

SELECT *
FROM warehouses

/*** FOUND ALL CLEAN  ***/





