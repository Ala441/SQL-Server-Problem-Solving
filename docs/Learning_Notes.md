# Learning notes | SQL Server

The submitted exercises contain multiple approaches, instructor examples, AI-assisted suggestions, and experiments. The curated scripts emphasize readable SQL and explicit result semantics. No benchmark was executed for this publication draft.

| Problem | Comparison / lesson |
|---|---|
| 2, 4 | GROUP BY returns one row per group; window counts retain details. |
| 5, 13, 19 | HAVING is direct; a derived table or CTE can improve organization. Neither is guaranteed faster. |
| 6–7 | Whole-table and period totals are different denominators. |
| 11, 17 | COUNT(DISTINCT) and EXISTS can express equivalent goals when keys and NULL behavior match. |
| 29 | EXISTS tests existence; SELECT 1, SELECT * and TOP 1 inside EXISTS generally do not imply different scan behavior. |
| 31–32 | Use model-year subtraction; a direct year range can be index-friendly. |
| 34–35 | Preserve ties and exclude NULL from extreme-value comparisons. |
| 39–41 | DENSE_RANK ranks distinct values; ROW_NUMBER numbers individual records. IN and JOIN performance depends on the plan. |
| 42 | Deduplicate before classification when output is one row per distinct displacement. Tax bands are fictional. |
| 43 | SUM counts doors; COUNT counts non-NULL rows. SUM ignores NULL inputs. |
| 45–49 | Group by key; distinguish exactly three results from three ranks; handle ties. |
| 47 | MAX and TOP 1 differ on empty inputs and neither is universally faster. |
| 50 | ORDER BY NEWID() shuffles rows but can require a costly sort. |
| 51–53 | INNER JOIN and LEFT JOIN have different semantics. COALESCE and ISNULL can differ in type behavior. |
| 54 | A CASE repeating the WHERE condition is unnecessary. Filter by a unique manager ID when possible. |

## Performance experiment

1. Restore a disposable course database. Record SQL Server version, data volume and existing indexes.
2. Verify that compared queries produce the same result (including duplicates, NULL and ties).
3. Turn on `SET STATISTICS IO ON` and `SET STATISTICS TIME ON` and include the actual execution plan in SSMS.
4. Compare logical reads, CPU time, elapsed time and plan operators across repeated runs under similar conditions. Do not clear shared caches.
5. Record the measurements before claiming a speed advantage. The optimizer can rewrite subqueries, joins, CTEs and filters into similar plans.

## Learning Background

These SQL exercises are based on the Programming Advices course by Dr. Mohammed Abu-Hadhoud. I practiced multiple solutions and compared different SQL techniques. AI assistance was used to organize and review the code.
