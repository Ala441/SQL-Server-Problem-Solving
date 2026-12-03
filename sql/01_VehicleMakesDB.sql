-- VehicleMakesDB | SQL Server / T-SQL
-- Curated from course practice notes; prompts inferred from queries.
-- Revised queries and comments are AI-assisted editorial cleanup.
-- Alternatives illustrate different techniques; compare output semantics and plans.
USE [VehicleMakesDB];
GO

-- ============================================================
-- Problem 01: Create a view with vehicle details and descriptive lookup values.
-- Approach A: reference solution (curated).
CREATE OR ALTER VIEW dbo.PortfolioVehicleMasterDetails AS
SELECT v.ID, v.MakeID, m.Make AS MakeName, v.ModelID, mm.ModelName,
       v.SubModelID, sm.SubModelName, v.BodyID, b.BodyName,
       v.Vehicle_Display_Name, v.Year, v.DriveTypeID, d.DriveTypeName,
       v.Engine, v.Engine_CC, v.Engine_Cylinders, v.Engine_Liter_Display,
       v.FuelTypeID, f.FuelTypeName, v.NumDoors
FROM dbo.VehicleDetails AS v
LEFT JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
LEFT JOIN dbo.MakeModels AS mm ON mm.ModelID = v.ModelID
LEFT JOIN dbo.SubModels AS sm ON sm.SubModelID = v.SubModelID
LEFT JOIN dbo.Bodies AS b ON b.BodyID = v.BodyID
LEFT JOIN dbo.DriveTypes AS d ON d.DriveTypeID = v.DriveTypeID
LEFT JOIN dbo.FuelTypes AS f ON f.FuelTypeID = v.FuelTypeID;
GO
SELECT * FROM dbo.PortfolioVehicleMasterDetails;
GO
-- Review note: LEFT JOIN retains vehicles even if a lookup value is missing. The view is given a portfolio-specific name.

-- ============================================================
-- Problem 02: Count vehicle records by manufacturer.
-- Approach A: reference solution (curated).
SELECT MakeName, COUNT(*) AS VehicleCount
FROM dbo.PortfolioVehicleMasterDetails
GROUP BY MakeName
ORDER BY VehicleCount DESC;
GO

-- Approach B: Window function: preserves one row per vehicle instead of one per make.
SELECT ID, MakeName, COUNT(*) OVER (PARTITION BY MakeName) AS VehicleCount
FROM dbo.PortfolioVehicleMasterDetails;
GO

-- Approach C: Total vehicle rows (different output grain).
SELECT COUNT(*) AS TotalVehicles FROM dbo.VehicleDetails;
GO
-- Review note: Grouped results and window results have different row counts.

-- ============================================================
-- Problem 03: Count vehicle records from 1950 through 2000.
-- Approach A: reference solution (curated).
SELECT COUNT(*) AS VehicleCount FROM dbo.VehicleDetails
WHERE Year BETWEEN 1950 AND 2000;
GO

-- ============================================================
-- Problem 04: Count vehicles per make from 1950 through 2000.
-- Approach A: reference solution (curated).
SELECT m.Make, COUNT(*) AS VehicleCount
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
WHERE v.Year BETWEEN 1950 AND 2000
GROUP BY m.Make
ORDER BY VehicleCount DESC;
GO

-- Approach B: Window count: individual rows remain visible.
SELECT m.Make, v.ID, COUNT(*) OVER (PARTITION BY m.Make) AS VehicleCount
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
WHERE v.Year BETWEEN 1950 AND 2000
ORDER BY VehicleCount DESC;
GO

-- ============================================================
-- Problem 05: Find makes with more than 12,000 vehicle records in 1950–2000.
-- Approach A: reference solution (curated).
SELECT m.Make, COUNT(*) AS VehicleCount
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
WHERE v.Year BETWEEN 1950 AND 2000
GROUP BY m.Make
HAVING COUNT(*) > 12000
ORDER BY VehicleCount DESC;
GO

-- Approach B: Derived table: filter aggregated results in an outer query.
SELECT * FROM (
    SELECT m.Make, COUNT(*) AS VehicleCount
    FROM dbo.VehicleDetails AS v
    JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
    WHERE v.Year BETWEEN 1950 AND 2000
    GROUP BY m.Make
) AS counts
WHERE VehicleCount > 12000
ORDER BY VehicleCount DESC;
GO
-- Review note: HAVING expresses the group filter directly; execution plans determine actual performance.

-- ============================================================
-- Problem 06: Show period counts by make alongside the overall vehicle count.
-- Approach A: reference solution (curated).
SELECT m.Make, COUNT(*) AS VehicleCount,
       (SELECT COUNT(*) FROM dbo.VehicleDetails) AS TotalVehicles
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
WHERE v.Year BETWEEN 1950 AND 2000
GROUP BY m.Make
ORDER BY VehicleCount DESC;
GO

-- Approach B: CROSS JOIN with a single-row total.
SELECT m.Make, COUNT(*) AS VehicleCount, t.TotalVehicles
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
CROSS JOIN (SELECT COUNT(*) AS TotalVehicles FROM dbo.VehicleDetails) AS t
WHERE v.Year BETWEEN 1950 AND 2000
GROUP BY m.Make, t.TotalVehicles
ORDER BY VehicleCount DESC;
GO

-- Approach C: Window sum: counts only the selected period, not the entire database.
SELECT m.Make, COUNT(*) AS VehicleCount, SUM(COUNT(*)) OVER () AS PeriodTotal
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
WHERE v.Year BETWEEN 1950 AND 2000
GROUP BY m.Make;
GO
-- Review note: Keep the denominator scope explicit: all vehicles versus filtered years.

-- ============================================================
-- Problem 07: Calculate each make’s 1950–2000 count as a share of all vehicle records.
-- Approach A: reference solution (curated).
SELECT m.Make, COUNT(*) AS VehicleCount,
       CAST(COUNT(*) AS float) / NULLIF((SELECT COUNT(*) FROM dbo.VehicleDetails), 0) AS VehicleShare
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
WHERE v.Year BETWEEN 1950 AND 2000
GROUP BY m.Make
ORDER BY VehicleCount DESC;
GO

-- Approach B: CTE and CROSS JOIN: separate group counts from the denominator.
;WITH MakeCounts AS (
    SELECT m.Make, COUNT(*) AS VehicleCount
    FROM dbo.VehicleDetails AS v
    JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
    WHERE v.Year BETWEEN 1950 AND 2000
    GROUP BY m.Make
), Totals AS (SELECT COUNT(*) AS TotalVehicles FROM dbo.VehicleDetails)
SELECT c.Make, c.VehicleCount, t.TotalVehicles,
       CAST(c.VehicleCount AS float) / NULLIF(t.TotalVehicles, 0) AS VehicleShare
FROM MakeCounts AS c CROSS JOIN Totals AS t
ORDER BY c.VehicleCount DESC;
GO
-- Review note: The result is a fraction; multiply by 100 to display a percentage. NULLIF avoids division by zero.

-- ============================================================
-- Problem 08: Count gas-powered vehicle records per make during 1950–2000.
-- Approach A: reference solution (curated).
SELECT m.Make, f.FuelTypeName, COUNT(*) AS VehicleCount
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
JOIN dbo.FuelTypes AS f ON f.FuelTypeID = v.FuelTypeID
WHERE v.Year BETWEEN 1950 AND 2000 AND f.FuelTypeName = N'gas'
GROUP BY m.Make, f.FuelTypeName
ORDER BY VehicleCount DESC;
GO

-- ============================================================
-- Problem 09: List gas-powered vehicles.
-- Approach A: reference solution (curated).
SELECT v.*, f.FuelTypeName
FROM dbo.VehicleDetails AS v
JOIN dbo.FuelTypes AS f ON f.FuelTypeID = v.FuelTypeID
WHERE f.FuelTypeName = N'gas';
GO

-- ============================================================
-- Problem 10: List distinct makes associated with gas-powered vehicles.
-- Approach A: reference solution (curated).
SELECT DISTINCT m.Make, f.FuelTypeName
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
JOIN dbo.FuelTypes AS f ON f.FuelTypeID = v.FuelTypeID
WHERE f.FuelTypeName = N'gas';
GO

-- ============================================================
-- Problem 11: Count distinct makes with gas-powered vehicles.
-- Approach A: reference solution (curated).
SELECT COUNT(DISTINCT m.Make) AS MakeCount
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
JOIN dbo.FuelTypes AS f ON f.FuelTypeID = v.FuelTypeID
WHERE f.FuelTypeName = N'gas';
GO

-- Approach B: GROUP BY then count distinct groups.
SELECT COUNT(*) AS MakeCount FROM (
    SELECT m.Make
    FROM dbo.VehicleDetails AS v
    JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
    JOIN dbo.FuelTypes AS f ON f.FuelTypeID = v.FuelTypeID
    WHERE f.FuelTypeName = N'gas' AND m.Make IS NOT NULL
    GROUP BY m.Make
) AS groups;
GO
-- Review note: COUNT(DISTINCT) ignores NULL; the alternative explicitly excludes NULL.

-- ============================================================
-- Problem 12: Count all vehicle records per make.
-- Approach A: reference solution (curated).
SELECT m.Make, COUNT(*) AS VehicleCount
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
GROUP BY m.Make
ORDER BY VehicleCount DESC;
GO

-- ============================================================
-- Problem 13: Find makes with more than 20,000 vehicle records.
-- Approach A: reference solution (curated).
SELECT m.Make, COUNT(*) AS VehicleCount
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
GROUP BY m.Make
HAVING COUNT(*) > 20000
ORDER BY VehicleCount DESC;
GO

-- Approach B: CTE: useful if the aggregated result is needed again.
;WITH Counts AS (
    SELECT m.Make, COUNT(*) AS VehicleCount
    FROM dbo.VehicleDetails AS v
    JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
    GROUP BY m.Make
)
SELECT * FROM Counts WHERE VehicleCount > 20000
ORDER BY VehicleCount DESC;
GO

-- ============================================================
-- Problem 14: Find make names starting with B.
-- Approach A: reference solution (curated).
SELECT Make FROM dbo.Makes WHERE Make LIKE 'B%';
GO

-- ============================================================
-- Problem 15: Find make names ending with W.
-- Approach A: reference solution (curated).
SELECT Make FROM dbo.Makes WHERE Make LIKE '%W';
GO

-- ============================================================
-- Problem 16: List makes associated with front-wheel-drive vehicles.
-- Approach A: reference solution (curated).
SELECT DISTINCT m.Make, d.DriveTypeName
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
JOIN dbo.DriveTypes AS d ON d.DriveTypeID = v.DriveTypeID
WHERE d.DriveTypeName = N'FWD';
GO

-- ============================================================
-- Problem 17: Count distinct makes with front-wheel-drive vehicles.
-- Approach A: reference solution (curated).
SELECT COUNT(DISTINCT m.MakeID) AS MakeCount
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
JOIN dbo.DriveTypes AS d ON d.DriveTypeID = v.DriveTypeID
WHERE d.DriveTypeName = N'FWD';
GO

-- Approach B: EXISTS: count manufacturers for which at least one matching vehicle exists.
SELECT COUNT(*) AS MakeCount FROM dbo.Makes AS m
WHERE EXISTS (
    SELECT 1 FROM dbo.VehicleDetails AS v
    JOIN dbo.DriveTypes AS d ON d.DriveTypeID = v.DriveTypeID
    WHERE v.MakeID = m.MakeID AND d.DriveTypeName = N'FWD'
);
GO
-- Review note: EXISTS avoids counting repeated vehicle rows. Count by MakeID to avoid conflating duplicate names.

-- ============================================================
-- Problem 18: Count front-wheel-drive vehicles per make.
-- Approach A: reference solution (curated).
SELECT m.Make, d.DriveTypeName, COUNT(*) AS VehicleCount
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
JOIN dbo.DriveTypes AS d ON d.DriveTypeID = v.DriveTypeID
WHERE d.DriveTypeName = N'FWD'
GROUP BY m.Make, d.DriveTypeName
ORDER BY m.Make;
GO

-- ============================================================
-- Problem 19: Find make/drive-type groups with more than 10,000 vehicles.
-- Approach A: reference solution (curated).
SELECT m.Make, d.DriveTypeName, COUNT(*) AS VehicleCount
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
JOIN dbo.DriveTypes AS d ON d.DriveTypeID = v.DriveTypeID
GROUP BY m.Make, d.DriveTypeName
HAVING COUNT(*) > 10000;
GO

-- Approach B: Derived table and outer WHERE.
SELECT * FROM (
    SELECT m.Make, d.DriveTypeName, COUNT(*) AS VehicleCount
    FROM dbo.VehicleDetails AS v
    JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
    JOIN dbo.DriveTypes AS d ON d.DriveTypeID = v.DriveTypeID
    GROUP BY m.Make, d.DriveTypeName
) AS counts WHERE VehicleCount > 10000;
GO

-- ============================================================
-- Problem 20: List vehicles with missing door-count information.
-- Approach A: reference solution (curated).
SELECT * FROM dbo.VehicleDetails WHERE NumDoors IS NULL;
GO

-- ============================================================
-- Problem 21: Count vehicles with missing door-count information.
-- Approach A: reference solution (curated).
SELECT COUNT(*) AS MissingDoorCount FROM dbo.VehicleDetails WHERE NumDoors IS NULL;
GO

-- ============================================================
-- Problem 22: Calculate the share of vehicles with a missing door count.
-- Approach A: reference solution (curated).
SELECT CAST(COUNT(*) AS float) / NULLIF((SELECT COUNT(*) FROM dbo.VehicleDetails), 0) AS MissingShare
FROM dbo.VehicleDetails WHERE NumDoors IS NULL;
GO

-- Approach B: Conditional aggregation: both counts expressed over the same row set.
SELECT CAST(COUNT(CASE WHEN NumDoors IS NULL THEN 1 END) AS float)
       / NULLIF(COUNT(*), 0) AS MissingShare
FROM dbo.VehicleDetails;
GO

-- ============================================================
-- Problem 23: Find makes associated with the Elite submodel.
-- Approach A: reference solution (curated).
SELECT DISTINCT m.MakeID, m.Make, s.SubModelName
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
JOIN dbo.SubModels AS s ON s.SubModelID = v.SubModelID
WHERE s.SubModelName = N'elite'
ORDER BY m.MakeID;
GO

-- Approach B: GROUP BY: equivalent deduplication for these selected columns.
SELECT m.MakeID, m.Make, s.SubModelName
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
JOIN dbo.SubModels AS s ON s.SubModelID = v.SubModelID
WHERE s.SubModelName = N'elite'
GROUP BY m.MakeID, m.Make, s.SubModelName
ORDER BY m.MakeID;
GO

-- ============================================================
-- Problem 24: Find two-door vehicles with engine displacement above 3 liters.
-- Approach A: reference solution (curated).
SELECT * FROM dbo.VehicleDetails WHERE Engine_Liter_Display > 3 AND NumDoors = 2;
GO

-- ============================================================
-- Problem 25: Find four-cylinder vehicles with OHV in the engine description.
-- Approach A: reference solution (curated).
SELECT m.Make, v.*
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
WHERE v.Engine LIKE '%OHV%' AND v.Engine_Cylinders = 4
ORDER BY m.Make;
GO

-- ============================================================
-- Problem 26: Find Sport Utility vehicles newer than 2020.
-- Approach A: reference solution (curated).
SELECT b.BodyName, v.*
FROM dbo.VehicleDetails AS v
JOIN dbo.Bodies AS b ON b.BodyID = v.BodyID
WHERE b.BodyName = N'Sport Utility' AND v.Year > 2020;
GO

-- ============================================================
-- Problem 27: Find coupe, hatchback and sedan vehicles.
-- Approach A: reference solution (curated).
SELECT b.BodyName, v.*
FROM dbo.VehicleDetails AS v
JOIN dbo.Bodies AS b ON b.BodyID = v.BodyID
WHERE b.BodyName IN (N'coupe', N'Hatchback', N'sedan');
GO

-- ============================================================
-- Problem 28: Find those body types in model years 2008, 2020 and 2021.
-- Approach A: reference solution (curated).
SELECT b.BodyName, v.*
FROM dbo.VehicleDetails AS v
JOIN dbo.Bodies AS b ON b.BodyID = v.BodyID
WHERE b.BodyName IN (N'coupe', N'Hatchback', N'sedan')
  AND v.Year IN (2008, 2020, 2021);
GO

-- ============================================================
-- Problem 29: Check whether any vehicle record exists for 1950.
-- Approach A: reference solution (curated).
SELECT CASE WHEN EXISTS (SELECT 1 FROM dbo.VehicleDetails WHERE Year = 1950)
            THEN 1 ELSE 0 END AS Found;
GO

-- Approach B: IF EXISTS: control-flow version, always returns a status.
IF EXISTS (SELECT 1 FROM dbo.VehicleDetails WHERE Year = 1950)
    SELECT 1 AS Found;
ELSE
    SELECT 0 AS Found;
GO
-- Review note: TOP 1 is not needed inside EXISTS; the engine only needs existence.

-- ============================================================
-- Problem 30: Convert numerical door counts into readable labels.
-- Approach A: reference solution (curated).
SELECT Vehicle_Display_Name, NumDoors,
       CASE NumDoors
           WHEN 0 THEN 'no doors' WHEN 1 THEN 'one door'
           WHEN 2 THEN 'two doors' WHEN 3 THEN 'three doors'
           WHEN 4 THEN 'four doors' WHEN 5 THEN 'five doors'
           WHEN 6 THEN 'six doors' WHEN 8 THEN 'eight doors'
           ELSE CASE WHEN NumDoors IS NULL THEN 'not set' ELSE 'unknown' END
       END AS DoorDescription
FROM dbo.VehicleDetails;
GO
-- Review note: CASE is easier to read than deeply nested IIF expressions.

-- ============================================================
-- Problem 31: Calculate vehicle age from the model year.
-- Approach A: reference solution (curated).
SELECT Vehicle_Display_Name, Year, YEAR(GETDATE()) - Year AS VehicleAge
FROM dbo.VehicleDetails ORDER BY VehicleAge;
GO
-- Review note: Age is based on model year, not exact production date.

-- ============================================================
-- Problem 32: Find vehicles between 15 and 25 model years old.
-- Approach A: reference solution (curated).
SELECT Vehicle_Display_Name, Year, YEAR(GETDATE()) - Year AS VehicleAge
FROM dbo.VehicleDetails
WHERE Year BETWEEN YEAR(GETDATE()) - 25 AND YEAR(GETDATE()) - 15;
GO

-- Approach B: Derived table: compute age then filter.
SELECT * FROM (
    SELECT Vehicle_Display_Name, Year, YEAR(GETDATE()) - Year AS VehicleAge
    FROM dbo.VehicleDetails
) AS ages WHERE VehicleAge BETWEEN 15 AND 25;
GO
-- Review note: A direct range on Year can support an index seek if an appropriate index exists; verify the plan.

-- ============================================================
-- Problem 33: Calculate minimum, maximum and average engine displacement.
-- Approach A: reference solution (curated).
SELECT MIN(Engine_CC) AS MinCC, MAX(Engine_CC) AS MaxCC,
       AVG(CAST(Engine_CC AS float)) AS AvgCC
FROM dbo.VehicleDetails;
GO

-- ============================================================
-- Problem 34: Find all vehicles tied for the smallest engine displacement.
-- Approach A: reference solution (curated).
SELECT * FROM dbo.VehicleDetails
WHERE Engine_CC = (SELECT MIN(Engine_CC) FROM dbo.VehicleDetails);
GO

-- Approach B: TOP 1 WITH TIES: preserve all rows sharing the extreme value.
SELECT TOP (1) WITH TIES * FROM dbo.VehicleDetails
WHERE Engine_CC IS NOT NULL ORDER BY Engine_CC ASC;
GO

-- ============================================================
-- Problem 35: Find all vehicles tied for the largest engine displacement.
-- Approach A: reference solution (curated).
SELECT * FROM dbo.VehicleDetails
WHERE Engine_CC = (SELECT MAX(Engine_CC) FROM dbo.VehicleDetails);
GO

-- Approach B: TOP 1 WITH TIES: preserve all rows sharing the extreme value.
SELECT TOP (1) WITH TIES * FROM dbo.VehicleDetails
WHERE Engine_CC IS NOT NULL ORDER BY Engine_CC DESC;
GO

-- ============================================================
-- Problem 36: Find vehicles below average engine displacement.
-- Approach A: reference solution (curated).
SELECT * FROM dbo.VehicleDetails
WHERE Engine_CC < (SELECT AVG(CAST(Engine_CC AS float)) FROM dbo.VehicleDetails);
GO

-- Approach B: SUM / COUNT: explicit average with NULL-safe denominator.
SELECT * FROM dbo.VehicleDetails
WHERE Engine_CC < (SELECT SUM(CAST(Engine_CC AS float)) / NULLIF(COUNT(Engine_CC), 0) FROM dbo.VehicleDetails);
GO

-- ============================================================
-- Problem 37: Count vehicles above average engine displacement.
-- Approach A: reference solution (curated).
SELECT COUNT(*) AS VehicleCount FROM dbo.VehicleDetails
WHERE Engine_CC > (SELECT AVG(CAST(Engine_CC AS float)) FROM dbo.VehicleDetails);
GO

-- Approach B: Explicit average using SUM and COUNT.
SELECT COUNT(*) AS VehicleCount FROM dbo.VehicleDetails
WHERE Engine_CC > (SELECT SUM(CAST(Engine_CC AS float)) / NULLIF(COUNT(Engine_CC), 0) FROM dbo.VehicleDetails);
GO

-- ============================================================
-- Problem 38: List distinct engine displacement values.
-- Approach A: reference solution (curated).
SELECT DISTINCT Engine_CC FROM dbo.VehicleDetails ORDER BY Engine_CC DESC;
GO

-- Approach B: GROUP BY: equivalent unique value list.
SELECT Engine_CC FROM dbo.VehicleDetails GROUP BY Engine_CC ORDER BY Engine_CC DESC;
GO

-- ============================================================
-- Problem 39: Find the three highest distinct engine displacement values.
-- Approach A: reference solution (curated).
SELECT DISTINCT TOP (3) Engine_CC FROM dbo.VehicleDetails
WHERE Engine_CC IS NOT NULL ORDER BY Engine_CC DESC;
GO

-- Approach B: DENSE_RANK: rank values without gaps, then remove duplicates.
SELECT DISTINCT Engine_CC FROM (
    SELECT Engine_CC, DENSE_RANK() OVER (ORDER BY Engine_CC DESC) AS ValueRank
    FROM dbo.VehicleDetails WHERE Engine_CC IS NOT NULL
) AS ranked WHERE ValueRank <= 3 ORDER BY Engine_CC DESC;
GO
-- Review note: ROW_NUMBER over raw vehicles does not return the three highest distinct values.

-- ============================================================
-- Problem 40: Return all vehicles in the three highest distinct engine displacements.
-- Approach A: reference solution (curated).
SELECT * FROM dbo.VehicleDetails
WHERE Engine_CC IN (SELECT DISTINCT TOP (3) Engine_CC FROM dbo.VehicleDetails
                   WHERE Engine_CC IS NOT NULL ORDER BY Engine_CC DESC)
ORDER BY Engine_CC DESC;
GO

-- Approach B: JOIN with the three unique displacement values.
SELECT v.* FROM dbo.VehicleDetails AS v
JOIN (SELECT DISTINCT TOP (3) Engine_CC FROM dbo.VehicleDetails
      WHERE Engine_CC IS NOT NULL ORDER BY Engine_CC DESC) AS top_values
ON top_values.Engine_CC = v.Engine_CC
ORDER BY v.Engine_CC DESC;
GO

-- Approach C: DENSE_RANK: return all tied vehicle rows.
SELECT * FROM (
    SELECT v.*, DENSE_RANK() OVER (ORDER BY Engine_CC DESC) AS ValueRank
    FROM dbo.VehicleDetails AS v WHERE Engine_CC IS NOT NULL
) AS ranked WHERE ValueRank <= 3 ORDER BY Engine_CC DESC;
GO
-- Review note: IN and JOIN may compile to similar plans; DENSE_RANK also returns a rank column.

-- ============================================================
-- Problem 41: Find the makes associated with the three highest engine displacements.
-- Approach A: reference solution (curated).
SELECT DISTINCT m.Make, v.Engine_CC
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
WHERE v.Engine_CC IN (SELECT DISTINCT TOP (3) Engine_CC FROM dbo.VehicleDetails
                     WHERE Engine_CC IS NOT NULL ORDER BY Engine_CC DESC)
ORDER BY v.Engine_CC DESC;
GO

-- Approach B: JOIN with top unique values.
SELECT DISTINCT m.Make, v.Engine_CC
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
JOIN (SELECT DISTINCT TOP (3) Engine_CC FROM dbo.VehicleDetails
      WHERE Engine_CC IS NOT NULL ORDER BY Engine_CC DESC) AS top_values
ON top_values.Engine_CC = v.Engine_CC
ORDER BY v.Engine_CC DESC;
GO

-- Approach C: DENSE_RANK approach: includes rank in output.
SELECT DISTINCT Make, Engine_CC, ValueRank FROM (
    SELECT m.Make, v.Engine_CC, DENSE_RANK() OVER (ORDER BY v.Engine_CC DESC) AS ValueRank
    FROM dbo.VehicleDetails AS v
    JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
    WHERE v.Engine_CC IS NOT NULL
) AS ranked WHERE ValueRank <= 3 ORDER BY Engine_CC DESC;
GO

-- ============================================================
-- Problem 42: Assign exercise-specific tax bands to distinct engine displacement values.
-- Approach A: reference solution (curated).
SELECT Engine_CC,
       CASE WHEN Engine_CC BETWEEN 0 AND 1000 THEN 100
            WHEN Engine_CC > 1000 AND Engine_CC <= 2000 THEN 200
            WHEN Engine_CC > 2000 AND Engine_CC <= 4000 THEN 300
            WHEN Engine_CC > 4000 AND Engine_CC <= 6000 THEN 400
            WHEN Engine_CC > 6000 AND Engine_CC <= 8000 THEN 500
            WHEN Engine_CC > 8000 THEN 600 ELSE 0 END AS ExerciseTax
FROM (SELECT DISTINCT Engine_CC FROM dbo.VehicleDetails) AS valueset
ORDER BY Engine_CC;
GO
-- Review note: These are fictional training thresholds, not legal tax rates. Deduplicating first expresses the intended grain.

-- ============================================================
-- Problem 43: Sum the number of doors across vehicles per make.
-- Approach A: reference solution (curated).
SELECT m.Make, SUM(v.NumDoors) AS TotalDoors
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
GROUP BY m.Make
ORDER BY TotalDoors; 
GO
-- Review note: COUNT(NumDoors) counts non-NULL vehicle records, not the number of doors.

-- ============================================================
-- Problem 44: Calculate the total number of doors for Ford vehicles.
-- Approach A: reference solution (curated).
SELECT m.Make, SUM(v.NumDoors) AS TotalDoors
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
WHERE m.Make = N'ford'
GROUP BY m.Make;
GO

-- Approach B: HAVING on the grouping key: equivalent filter; WHERE is clearer here.
SELECT m.Make, SUM(v.NumDoors) AS TotalDoors
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
GROUP BY m.Make HAVING m.Make = N'ford';
GO

-- ============================================================
-- Problem 45: Count models per manufacturer.
-- Approach A: reference solution (curated).
SELECT m.MakeID, m.Make, COUNT(*) AS ModelCount
FROM dbo.MakeModels AS mm
JOIN dbo.Makes AS m ON m.MakeID = mm.MakeID
GROUP BY m.MakeID, m.Make
ORDER BY ModelCount DESC;
GO

-- Approach B: Aggregate models before joining manufacturer names.
SELECT m.MakeID, m.Make, c.ModelCount FROM dbo.Makes AS m
JOIN (SELECT MakeID, COUNT(*) AS ModelCount FROM dbo.MakeModels GROUP BY MakeID) AS c
ON c.MakeID = m.MakeID ORDER BY c.ModelCount DESC;
GO

-- ============================================================
-- Problem 46: Find the top three manufacturers by model count.
-- Approach A: reference solution (curated).
SELECT TOP (3) m.MakeID, m.Make, COUNT(*) AS ModelCount
FROM dbo.MakeModels AS mm
JOIN dbo.Makes AS m ON m.MakeID = mm.MakeID
GROUP BY m.MakeID, m.Make
ORDER BY ModelCount DESC, m.MakeID;
GO

-- Approach B: DENSE_RANK: three distinct ranks, potentially more than three makes.
SELECT MakeID, Make, ModelCount, ModelRank FROM (
    SELECT m.MakeID, m.Make, COUNT(*) AS ModelCount,
           DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS ModelRank
    FROM dbo.MakeModels AS mm
    JOIN dbo.Makes AS m ON m.MakeID = mm.MakeID
    GROUP BY m.MakeID, m.Make
) AS ranked WHERE ModelRank <= 3 ORDER BY ModelRank, MakeID;
GO
-- Review note: Exactly three rows and top three ranks are different requirements.

-- ============================================================
-- Problem 47: Find the maximum number of models belonging to any one make.
-- Approach A: reference solution (curated).
SELECT MAX(ModelCount) AS MaxModelCount FROM (
    SELECT MakeID, COUNT(*) AS ModelCount FROM dbo.MakeModels GROUP BY MakeID
) AS counts;
GO

-- Approach B: TOP 1 over grouped counts: equivalent for a nonempty input.
SELECT TOP (1) COUNT(*) AS MaxModelCount FROM dbo.MakeModels
GROUP BY MakeID ORDER BY MaxModelCount DESC;
GO
-- Review note: No manufacturer join is needed for the count alone; empty inputs return NULL versus no row.

-- ============================================================
-- Problem 48: Return every manufacturer tied for the highest model count.
-- Approach A: reference solution (curated).
SELECT TOP (1) WITH TIES m.MakeID, m.Make, COUNT(*) AS ModelCount
FROM dbo.MakeModels AS mm
JOIN dbo.Makes AS m ON m.MakeID = mm.MakeID
GROUP BY m.MakeID, m.Make
ORDER BY ModelCount DESC;
GO

-- Approach B: DENSE_RANK: easily generalizes to top N ranks.
SELECT MakeID, Make, ModelCount FROM (
    SELECT m.MakeID, m.Make, COUNT(*) AS ModelCount,
           DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS ModelRank
    FROM dbo.MakeModels AS mm
    JOIN dbo.Makes AS m ON m.MakeID = mm.MakeID
    GROUP BY m.MakeID, m.Make
) AS ranked WHERE ModelRank = 1;
GO

-- Approach C: Compare with maximum grouped count.
;WITH Counts AS (
    SELECT m.MakeID, m.Make, COUNT(*) AS ModelCount
    FROM dbo.MakeModels AS mm
    JOIN dbo.Makes AS m ON m.MakeID = mm.MakeID
    GROUP BY m.MakeID, m.Make
)
SELECT * FROM Counts WHERE ModelCount = (SELECT MAX(ModelCount) FROM Counts);
GO
-- Review note: TOP 1 without WITH TIES loses other tied manufacturers.

-- ============================================================
-- Problem 49: Return every manufacturer tied for the lowest positive model count.
-- Approach A: reference solution (curated).
SELECT TOP (1) WITH TIES m.MakeID, m.Make, COUNT(*) AS ModelCount
FROM dbo.MakeModels AS mm
JOIN dbo.Makes AS m ON m.MakeID = mm.MakeID
GROUP BY m.MakeID, m.Make ORDER BY ModelCount ASC;
GO

-- Approach B: DENSE_RANK: lowest model count receives rank 1.
SELECT MakeID, Make, ModelCount FROM (
    SELECT m.MakeID, m.Make, COUNT(*) AS ModelCount,
           DENSE_RANK() OVER (ORDER BY COUNT(*) ASC) AS ModelRank
    FROM dbo.MakeModels AS mm
    JOIN dbo.Makes AS m ON m.MakeID = mm.MakeID
    GROUP BY m.MakeID, m.Make
) AS ranked WHERE ModelRank = 1;
GO

-- Approach C: MIN of grouped counts.
;WITH Counts AS (
    SELECT m.MakeID, m.Make, COUNT(*) AS ModelCount
    FROM dbo.MakeModels AS mm
    JOIN dbo.Makes AS m ON m.MakeID = mm.MakeID
    GROUP BY m.MakeID, m.Make
)
SELECT * FROM Counts WHERE ModelCount = (SELECT MIN(ModelCount) FROM Counts);
GO
-- Review note: INNER JOIN excludes manufacturers without models; use LEFT JOIN and COUNT(mm.ModelID) if zero-count makes should qualify.

-- ============================================================
-- Problem 50: Display fuel types in a random order.
-- Approach A: reference solution (curated).
SELECT * FROM dbo.FuelTypes ORDER BY NEWID();
GO
-- Review note: NEWID() randomizes the order; it can be expensive on large tables because it requires sorting.
