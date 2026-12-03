# SQL Server Problem Solving

A self-study SQL Server portfolio based on 54 database exercises involving vehicle data analysis and employee-manager relationships. The focus is on solving problems with multiple T-SQL approaches, comparing result semantics, and learning how to evaluate query performance.

## 日本語概要

SQL Server（T-SQL）の自主学習として、車両データの分析と従業員・上司の関係を扱う54問のSQL演習に取り組みました。JOIN、サブクエリ、CTE、ウィンドウ関数などを用いた複数の解法を比較し、処理結果の違い、可読性、実行計画による性能評価について学習しました。教材のデータベースを使用した学習プロジェクトであり、業務経験ではありません。

## Skills practiced

- Microsoft SQL Server, T-SQL, database restore, relational tables and keys
- INNER / LEFT / CROSS JOIN, self-joins and views
- Aggregation, GROUP BY, HAVING, DISTINCT and NULL handling
- Subqueries, derived tables, CTEs, EXISTS and conditional expressions
- Window functions: ROW_NUMBER, DENSE_RANK and partitioned aggregates
- Ranking, ties, indexing and execution-plan analysis concepts

## Repository structure

| File | Purpose |
|---|---|
| [01_VehicleMakesDB.sql](sql/01_VehicleMakesDB.sql) | Problems 01–50: vehicle data analysis |
| [02_EmployeesDB.sql](sql/02_EmployeesDB.sql) | Problems 51–54: employee-manager self-joins |
| [03_Database_Exercises.sql](sql/03_Database_Exercises.sql) | Row counts, index experiments and measurement examples |
| [Learning Notes](docs/Learning_Notes.md) | Correctness and performance comparisons |
| [Original Query Variants](docs/Original_Query_Variants.md) | Original attempts and alternative approaches, not a runnable script |

## Database overview

VehicleMakesDB uses these seven tables in the vehicle lookup exercise: `VehicleDetails`, `Makes`, `MakeModels`, `SubModels`, `Bodies`, `DriveTypes`, `FuelTypes`. `EmployeesDB` uses a self-referencing `Employees` table with `EmployeeID` and `ManagerID`. These are tables referenced in the exercises, not an exhaustive schema inventory.

The original study notes mention approximately 272,000 vehicle records. This is not a verified row count; run the exact count in `03_Database_Exercises.sql` on your restored copy before citing a figure in an interview.

## How to run

1. Install Microsoft SQL Server and SQL Server Management Studio (SSMS). SQL Server 2016 SP1 or newer supports the view syntax used here.
2. Obtain the authorized course backups (`VehicleMakesDB.bak`, `EmployeesDB.bak`) from the course provider. Backups and source data are not included.
3. Restore both databases through SSMS: Databases → Restore Database → Device → select the backup. Use a test instance and avoid overwriting existing databases. Confirm the database names match the scripts.
4. Open `sql/01_VehicleMakesDB.sql`, then `sql/02_EmployeesDB.sql`. Run one problem or approach at a time. Problem 01 creates a view; execute it before Problem 02. Read the notes about different output semantics.
5. Use `sql/03_Database_Exercises.sql` to inspect the dataset and compare execution statistics. The optional index commands are commented out.

## Problem index

- **01** — Create a view with vehicle details and descriptive lookup values.
- **02** — Count vehicle records by manufacturer.
- **03** — Count vehicle records from 1950 through 2000.
- **04** — Count vehicles per make from 1950 through 2000.
- **05** — Find makes with more than 12,000 vehicle records in 1950–2000.
- **06** — Show period counts by make alongside the overall vehicle count.
- **07** — Calculate each make’s 1950–2000 count as a share of all vehicle records.
- **08** — Count gas-powered vehicle records per make during 1950–2000.
- **09** — List gas-powered vehicles.
- **10** — List distinct makes associated with gas-powered vehicles.
- **11** — Count distinct makes with gas-powered vehicles.
- **12** — Count all vehicle records per make.
- **13** — Find makes with more than 20,000 vehicle records.
- **14** — Find make names starting with B.
- **15** — Find make names ending with W.
- **16** — List makes associated with front-wheel-drive vehicles.
- **17** — Count distinct makes with front-wheel-drive vehicles.
- **18** — Count front-wheel-drive vehicles per make.
- **19** — Find make/drive-type groups with more than 10,000 vehicles.
- **20** — List vehicles with missing door-count information.
- **21** — Count vehicles with missing door-count information.
- **22** — Calculate the share of vehicles with a missing door count.
- **23** — Find makes associated with the Elite submodel.
- **24** — Find two-door vehicles with engine displacement above 3 liters.
- **25** — Find four-cylinder vehicles with OHV in the engine description.
- **26** — Find Sport Utility vehicles newer than 2020.
- **27** — Find coupe, hatchback and sedan vehicles.
- **28** — Find those body types in model years 2008, 2020 and 2021.
- **29** — Check whether any vehicle record exists for 1950.
- **30** — Convert numerical door counts into readable labels.
- **31** — Calculate vehicle age from the model year.
- **32** — Find vehicles between 15 and 25 model years old.
- **33** — Calculate minimum, maximum and average engine displacement.
- **34** — Find all vehicles tied for the smallest engine displacement.
- **35** — Find all vehicles tied for the largest engine displacement.
- **36** — Find vehicles below average engine displacement.
- **37** — Count vehicles above average engine displacement.
- **38** — List distinct engine displacement values.
- **39** — Find the three highest distinct engine displacement values.
- **40** — Return all vehicles in the three highest distinct engine displacements.
- **41** — Find the makes associated with the three highest engine displacements.
- **42** — Assign exercise-specific tax bands to distinct engine displacement values.
- **43** — Sum the number of doors across vehicles per make.
- **44** — Calculate the total number of doors for Ford vehicles.
- **45** — Count models per manufacturer.
- **46** — Find the top three manufacturers by model count.
- **47** — Find the maximum number of models belonging to any one make.
- **48** — Return every manufacturer tied for the highest model count.
- **49** — Return every manufacturer tied for the lowest positive model count.
- **50** — Display fuel types in a random order.
- **51** — List employees who have a matching manager, with the manager name.
- **52** — List all employees, including those with no matching manager.
- **53** — Use the employee’s own name when a manager name is missing.
- **54** — List employees reporting to manager ID 1.

## Learning source and attribution

The exercises were studied as part of the Programming Advices curriculum by Dr. Mohammed Abu-Hadhoud (https://programmingadvices.com/). This repository is a personal learning portfolio, not an original course or a production system. Original notes include personal attempts, instructor solutions, community suggestions and AI-assisted alternatives. The curated reference scripts and documentation were edited with AI assistance; no claim is made that every solution was independently authored. The prompts are descriptive reconstructions from the submitted queries. Review the course's terms before publicly posting solutions; no course backups or proprietary course materials are included here. The scripts have been statically reviewed but not executed against the original databases; performance is not benchmarked.
