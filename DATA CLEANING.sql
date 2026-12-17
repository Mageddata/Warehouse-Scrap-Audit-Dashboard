
/*** CLEAN SKUS TABLE ***/

/** UPDATE THE TABLE WITH THE VALUES THAT WE GOT **/

UPDATE skus
SET unit_weight_kg =10.65
WHERE sku_id = 'SKU-0552' AND unit_weight_kg IS NULL


UPDATE skus
SET unit_weight_kg =10.65
WHERE sku_id = 'SKU-0442' AND unit_weight_kg IS NULL

UPDATE skus
SET unit_weight_kg =10.92
WHERE sku_id = 'SKU-0561' AND unit_weight_kg IS NULL

/* check all is done*/
SELECT *
FROM skus

WHERE unit_weight_kg IS NULL;


/*** CLEAN stock_movements TABLE ***/


/**FILL movement_value_usd BY MULTIPLE 'quantity' * 'unit_cost_usd'**/ 

UPDATE stock_movements
SET movement_value_usd = quantity * unit_cost_usd 
WHERE movement_value_usd IS NULL AND unit_cost_usd IS NOT NULL

/* FIX THE NULL movement_value_usd IN stock_movements USING skus */

SELECT s.sku_id, s.unit_cost_usd
FROM stock_movements sm JOIN skus s
ON sm.sku_id = s.sku_id
WHERE movement_value_usd IS NULL AND s.unit_cost_usd IS NOT NULL


UPDATE sm 
SET sm.unit_cost_usd  = s.unit_cost_usd
FROM stock_movements sm JOIN skus s
ON sm.sku_id = s.sku_id
WHERE sm.unit_cost_usd  IS NULL AND s.unit_cost_usd IS NOT NULL;

/** THEN */

UPDATE stock_movements
SET movement_value_usd = quantity * unit_cost_usd 
WHERE movement_value_usd IS NULL AND unit_cost_usd IS NOT NULL

/* CHECK THE RESULTS */

SELECT *
FROM stock_movements
WHERE movement_value_usd IS NULL


