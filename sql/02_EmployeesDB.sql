-- EmployeesDB | SQL Server / T-SQL
-- Curated from course practice notes; prompts inferred from queries.
-- Revised queries and comments are AI-assisted editorial cleanup.
-- Alternatives illustrate different techniques; compare output semantics and plans.
USE [EmployeesDB];
GO

-- ============================================================
-- Problem 51: List employees who have a matching manager, with the manager name.
-- Approach A: reference solution (curated).
SELECT e.Name, e.ManagerID, e.Salary, m.Name AS ManagerName
FROM dbo.Employees AS e
JOIN dbo.Employees AS m ON m.EmployeeID = e.ManagerID;
GO
-- Review note: A self-join resolves names dynamically; hard-coded CASE mappings break when managers change. INNER JOIN excludes employees without a matching manager.

-- ============================================================
-- Problem 52: List all employees, including those with no matching manager.
-- Approach A: reference solution (curated).
SELECT e.Name, e.ManagerID, e.Salary, m.Name AS ManagerName
FROM dbo.Employees AS e
LEFT JOIN dbo.Employees AS m ON m.EmployeeID = e.ManagerID;
GO

-- Approach B: Display a label rather than SQL NULL (different presentation).
SELECT e.Name, e.ManagerID, e.Salary, COALESCE(m.Name, N'No manager') AS ManagerName
FROM dbo.Employees AS e
LEFT JOIN dbo.Employees AS m ON m.EmployeeID = e.ManagerID;
GO

-- ============================================================
-- Problem 53: Use the employee’s own name when a manager name is missing.
-- Approach A: reference solution (curated).
SELECT e.Name, e.ManagerID, e.Salary, COALESCE(m.Name, e.Name) AS ManagerName
FROM dbo.Employees AS e
LEFT JOIN dbo.Employees AS m ON m.EmployeeID = e.ManagerID;
GO

-- Approach B: ISNULL: SQL Server-specific two-argument alternative.
SELECT e.Name, e.ManagerID, e.Salary, ISNULL(m.Name, e.Name) AS ManagerName
FROM dbo.Employees AS e
LEFT JOIN dbo.Employees AS m ON m.EmployeeID = e.ManagerID;
GO

-- Approach C: CASE: explicit NULL test.
SELECT e.Name, e.ManagerID, e.Salary,
       CASE WHEN m.Name IS NULL THEN e.Name ELSE m.Name END AS ManagerName
FROM dbo.Employees AS e
LEFT JOIN dbo.Employees AS m ON m.EmployeeID = e.ManagerID;
GO
-- Review note: COALESCE is standard SQL; ISNULL and COALESCE can differ in result type/nullability.

-- ============================================================
-- Problem 54: List employees reporting to manager ID 1.
-- Approach A: reference solution (curated).
SELECT e.Name, e.ManagerID, e.Salary, m.Name AS ManagerName
FROM dbo.Employees AS e
JOIN dbo.Employees AS m ON m.EmployeeID = e.ManagerID
WHERE e.ManagerID = 1;
GO

-- Approach B: EXISTS: filter by manager name if no manager-name output is needed.
SELECT e.Name, e.ManagerID, e.Salary FROM dbo.Employees AS e
WHERE EXISTS (SELECT 1 FROM dbo.Employees AS m
              WHERE m.EmployeeID = e.ManagerID AND m.Name = N'mohammed');
GO

-- Approach C: IN: support multiple managers with the same name (different identifier criterion).
SELECT e.Name, e.ManagerID, e.Salary FROM dbo.Employees AS e
WHERE e.ManagerID IN (SELECT EmployeeID FROM dbo.Employees WHERE Name = N'mohammed');
GO
-- Review note: CASE WHEN ManagerID = 1 is redundant after WHERE ManagerID = 1. Filtering by name is not equivalent to filtering by ID unless that name uniquely identifies the same manager.
