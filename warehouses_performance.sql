USE globalwarehouse;
SELECT *
FROM suppliers



/* =====================================================================
   EXPIRED TRACK (COMMENTED FOR FUTURE SEPARATE PROJECT)
   ===================================================================== */


-- 1. Check Scrap vs Issue across warehouses to identify high-scrap warehouses (WH-03 & WH-09)--
SELECT warehouse_id,
           ROUND(SUM(CASE 
                         WHEN movement_type = 'Receipt' THEN movement_value_usd
                         ELSE 0
                     END),2) AS Receipt,
           ROUND(SUM(CASE 
                         WHEN movement_type = 'Adjustment' THEN movement_value_usd
                         ELSE 0
                     END),2) AS Adjustment,
           ROUND(SUM(CASE
                         WHEN movement_type = 'Issue' THEN movement_value_usd
                         ELSE 0
                    END),2) AS Issue,
           ROUND(SUM(CASE
                         WHEN movement_type = 'Scrap' THEN movement_value_usd
                         ELSE 0
                     END),2) AS Scrap,
         ROUND(ABS(SUM(CASE  
                      WHEN movement_type = 'Scrap' THEN movement_value_usd
                      ELSE 0
                 END)),2) /
         ROUND(ABS(SUM(CASE  
                      WHEN movement_type = 'Issue' THEN movement_value_usd
                      ELSE 0
                 END)),2) * 100 AS Scrap_TO_ISSUE_PCT,
                 ROUND(SUM(CASE 
                         WHEN movement_type = 'Receipt' THEN movement_value_usd
                         ELSE 0
                     END) +
                  SUM(CASE 
                         WHEN movement_type = 'Adjustment' THEN movement_value_usd
                         ELSE 0
                     END) +
                  SUM(CASE
                         WHEN movement_type = 'Issue' THEN movement_value_usd
                         ELSE 0
                    END) +
                  SUM(CASE
                         WHEN movement_type = 'Scrap' THEN movement_value_usd
                         ELSE 0
                     END),2) AS NET_MOVEMENT
FROM stock_movements
GROUP BY warehouse_id
ORDER BY Scrap_TO_ISSUE_PCT DESC;


/*
-- 2. Check shelf_life_days and abc_class for scrapped items in WH-03 and WH-09 */
-- FINDING: Most scrapped items have long shelf lives (99-218 days) and belong to Class C & B,
-- pointing to overstocking of slow-moving items rather than short shelf life alone.--
SELECT sm.warehouse_id, s.shelf_life_days, s.sku_id, s.abc_class
FROM skus s
JOIN stock_movements sm
    ON s.sku_id = sm.sku_id
WHERE sm.warehouse_id IN ('WH-03', 'WH-09')
  AND sm.movement_type = 'Scrap';



-- 3. Pivot scrap value (USD) by ABC class and SKU for WH-03 & WH-09 with shelf_life_days reference--
SELECT sm.warehouse_id, s.shelf_life_days, s.sku_id,
    ROUND(SUM(CASE WHEN s.abc_class = 'A' THEN ABS(sm.movement_value_usd)
                   ELSE 0
              END), 2) AS A,
    ROUND(SUM(CASE WHEN s.abc_class = 'B' THEN ABS(sm.movement_value_usd)
                   ELSE 0
              END), 2) AS B,
    ROUND(SUM(CASE WHEN s.abc_class = 'C' THEN ABS(sm.movement_value_usd)
                   ELSE 0
              END), 2) AS C
FROM skus s
JOIN stock_movements sm
    ON s.sku_id = sm.sku_id
WHERE sm.warehouse_id IN ('WH-03', 'WH-09')
  AND sm.movement_type = 'Scrap'
GROUP BY sm.warehouse_id, s.shelf_life_days, s.sku_id;



-- 4. Executive summary of EXPIRED scrap in WH-03 and WH-09 (units and USD loss)--
SELECT warehouse_id,
       sku_id,
       ABS(SUM(quantity)) AS TOTAL_EXPIRED,
       ROUND(ABS(SUM(movement_value_usd)), 2) AS TOTAL_LOSS_IN_USD
FROM stock_movements
WHERE warehouse_id IN ('WH-03', 'WH-09')
  AND movement_type = 'Scrap'
  AND reason_code = 'Expired'
GROUP BY warehouse_id, sku_id
ORDER BY TOTAL_LOSS_IN_USD DESC;

--5 Pivot scrap value (USD) and (quantity)  by 'Scrap' TYPE   for WH-03 & WH-09 --

ALTER VIEW warehouses_performance AS
SELECT w.warehouse_id,
       w.warehouse_name,
       w.city,
       w.warehouse_type,
       w.operating_model,
       w.storage_capacity_pallets,
       
       
            SUM(CASE WHEN reason_code = 'EXPIRED' THEN ABS(quantity) 
                     ELSE 0
               END )AS 'EXPIRED UNITS',

      ROUND(SUM(CASE WHEN reason_code = 'EXPIRED' THEN ABS(movement_value_usd) 
                    ELSE 0
               END),2 )AS 'EXPIRED COST $',




           SUM(CASE WHEN reason_code = 'Quality Reject' THEN ABS(quantity) 
                    ELSE 0
               END )AS 'Quality Reject UNITS',
      ROUND(SUM(CASE WHEN reason_code = 'Quality Reject' THEN ABS(movement_value_usd) 
                    ELSE 0
                END),2 ) AS 'Quality Reject Cost $',



           SUM(CASE WHEN reason_code = 'Damaged in Handling' THEN ABS(quantity) 
                    ELSE 0
               END ) AS 'Damaged in Handling UNITS',

     ROUND(SUM(CASE WHEN reason_code = 'Damaged in Handling' THEN ABS(movement_value_usd) 
                    ELSE 0
               END),2 ) AS 'Damaged in Handling Cost $',
          
-- Total Scrap & Total Issue
          SUM(CASE WHEN sm.movement_type = 'Scrap' THEN ABS(quantity)
                   ELSE 0
              END) AS 'TotalScrapUnits',
    ROUND(SUM(CASE WHEN sm.movement_type = 'Scrap' THEN ABS(movement_value_usd) 
                    ELSE 0
               END),2) AS 'TotalScrapCost$',
    ROUND(SUM(CASE WHEN sm.movement_type = 'Issue' THEN ABS(sm.movement_value_usd)
                  ELSE 0
              END),2)AS TOTAL_ISSUE_COST_USD,
--SCRAP TO ISSUE %
    ROUND(SUM(CASE WHEN sm.movement_type  ='Scrap' THEN ABS(sm.movement_value_usd)
                   ELSE 0
              END) *100.0 / 
     NULLIF(SUM(CASE WHEN sm.movement_type = 'Issue' THEN ABS(sm.movement_value_usd)
                     ELSE 0
                END),0), 2) AS SCRAP_TO_ISSUE_PCT
                         
  


FROM   stock_movements sm INNER JOIN warehouses w 
       ON sm.warehouse_id =w.warehouse_id

WHERE  movement_type IN( 'Scrap','Issue')
GROUP BY
       
       w.warehouse_id,
       w.warehouse_name,
       w.city,
       w.warehouse_type,
       w.operating_model,
       w.storage_capacity_pallets

GO
SELECT *
FROM warehouses_performance 
ORDER BY 'TotalScrapCost$' DESC
-- 


5 Pivot scrap value (USD) and (quantity)   Alongside with skus by 'Scrap' TYPE   for WH-03 & WH-09 --
ALTER VIEW warehouse_scrap_by_sku AS (
	SELECT sm.warehouse_id,
	       sm.sku_id,
	       
		   SUM(CASE WHEN sm.reason_code ='Expired' THEN ABS(sm.quantity) ELSE 0 END) AS EXPIRED_UNITS,
		   ROUND(SUM(CASE WHEN sm.reason_code ='Expired' THEN ABS(sm.movement_value_usd) ELSE 0 END),2) AS EXPIRED_COST_USD,
		   SUM(CASE WHEN sm.reason_code ='Quality Reject'  THEN ABS(sm.quantity) ELSE 0 END) AS Quality_Reject_UNITS,
		   ROUND(SUM(CASE WHEN sm.reason_code ='Quality Reject' THEN ABS(sm.movement_value_usd) ELSE 0 END),2) AS Quality_Reject_COST_USD,
		   SUM(CASE WHEN sm.reason_code ='Damaged in Handling'  THEN ABS(sm.quantity) ELSE 0 END) AS Damaged_in_Handling_UNITS,
		   ROUND(SUM(CASE WHEN sm.reason_code ='Damaged in Handling' THEN ABS(sm.movement_value_usd) ELSE 0 END),2) AS Damaged_in_Handling_COST_USD,
		   SUM(ABS(sm.quantity)) AS TOTAL_SCRAP_UNITS,
		   ROUND(SUM(ABS(sm.movement_value_usd)),2) AS TOTAL_SCRAP_COST_USD
	       
	FROM stock_movements sm
	WHERE sm.movement_type = 'Scrap'
	GROUP BY sku_id,
	         warehouse_id
)

SELECT w.warehouse_id,
	   w.warehouse_name,
	   w.warehouse_type,
	   w.operating_model,
       s.EXPIRED_UNITS,
       s.EXPIRED_COST_USD,
	   s.Quality_Reject_UNITS,
	   s.Quality_Reject_COST_USD,
	   s.Damaged_in_Handling_UNITS,
	   s.Damaged_in_Handling_COST_USD,
	   ROUND(s.TOTAL_SCRAP_COST_USD *100 / 
	   NULLIF(SUM(s.TOTAL_SCRAP_COST_USD) OVER(PARTITION BY s.warehouse_id),0),2) AS PCT_OF_WAREHOUSE_SCRAP,
	   DENSE_RANK() OVER(PARTITION BY s.warehouse_id ORDER BY s.TOTAL_SCRAP_COST_USD DESC) AS SCRAP_RANK_IN_WAREHOUSE
	   FROM warehouse_scrap_by_sku s
	   INNER JOIN warehouses w 
	   ON s.warehouse_id = w.warehouse_id;
	 




