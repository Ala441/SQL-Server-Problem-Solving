-- Supplementary database exercises (SQL Server / T-SQL).
-- Restore the course backup yourself in SSMS before running these scripts.
-- No backup, private paths, destructive commands or server ownership changes included.
USE VehicleMakesDB;
GO
-- Inspect table count and approximate row counts (metadata).
SELECT COUNT(*) AS TotalTables FROM sys.tables;
SELECT t.name AS TableName, SUM(p.rows) AS ApproximateRows
FROM sys.tables AS t JOIN sys.partitions AS p ON p.object_id = t.object_id
WHERE p.index_id IN (0, 1)
GROUP BY t.name ORDER BY ApproximateRows DESC;
-- Exact count for the primary table.
SELECT COUNT_BIG(*) AS VehicleRecords FROM dbo.VehicleDetails;
GO
-- Example: inspect grouped data alongside individual records.
SELECT ID, MakeID, COUNT(*) OVER (PARTITION BY MakeID) AS VehiclesPerMake
FROM dbo.VehicleDetails;
GO
-- Optional index experiment. Run only on a disposable restored copy.
-- First inspect existing indexes; a similar index may already exist.
SELECT name, type_desc FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.VehicleDetails');
-- CREATE NONCLUSTERED INDEX IX_Portfolio_VehicleDetails_EngineCC
-- ON dbo.VehicleDetails (Engine_CC) INCLUDE (MakeID);
-- DROP INDEX IX_Portfolio_VehicleDetails_EngineCC ON dbo.VehicleDetails;
GO
-- Compare logically equivalent formulations using the actual execution plan in SSMS.
-- Use Include Actual Execution Plan (Ctrl+M), and compare IO and elapsed time.
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO
SELECT COUNT(DISTINCT v.MakeID) AS MakeCount
FROM dbo.VehicleDetails AS v
JOIN dbo.Makes AS m ON m.MakeID = v.MakeID
JOIN dbo.DriveTypes AS d ON d.DriveTypeID = v.DriveTypeID
WHERE d.DriveTypeName = N'FWD';
SELECT COUNT(*) AS MakeCount FROM dbo.Makes AS m
WHERE EXISTS (SELECT 1 FROM dbo.VehicleDetails AS v
              JOIN dbo.DriveTypes AS d ON d.DriveTypeID = v.DriveTypeID
              WHERE v.MakeID = m.MakeID AND d.DriveTypeName = N'FWD');
GO
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
