# Task 20 — Developer A vs. Developer B

## 1. Same result?

Rows returned by A: 419597 Rows returned by B: 419597 How I proved they are identical: I made COUNT(\*) for each query and compared the count of both

## 2. Actual execution plans

![Developer A plan](screenshots/01-dev-a-actual-plan.png)
![Developer B plan](screenshots/02-dev-b-actual-plan.png)

## 3. Operators (every operator: what it does, why SQL Server chose it)

Both plans use the same operators.

| Logical operation   | Physical operation      | What it does in these plans                                               |
| ------------------- | ----------------------- | ------------------------------------------------------------------------- |
| Index Scan          | Nonclustered Index Scan | Reads the keys from Enrollments and StudentProfiles for the full report.  |
| Aggregate           | Stream Aggregate        | Groups the ordered enrollment rows by StudentId within each worker.       |
| Repartition Streams | Parallelism             | Routes equal IDs to the same worker for the final aggregate and join.     |
| Aggregate           | Hash Match              | Combines the enrollment groups into one row per StudentId.                |
| Bitmap Create       | Bitmap                  | Builds a filter from the enrollment IDs to screen candidate student rows. |
| Inner Join          | Hash Match              | Matches the grouped enrollment IDs to student profiles.                   |
| Sort                | Sort                    | Orders the joined rows for the order by.                                  |
| Gather Streams      | Parallelism             | Combines the sorted worker streams for the final select.                  |

## 4. Duplicate enrollments (where each plan removes them)

In both plans, Stream Aggregate groups enrollment rows by StudentId on each worker. After repartitioning, Hash Match (Aggregate) combines those groups into 419,597 distinct student IDs before the join. This handles repeat enrollments for both A's distinct and B's exists.

## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)

Both plans use nonclustered index scans on Enrollments and StudentProfiles and a sort of the joined rows ... Stream Aggregate and Hash Match (Aggregate) on Enrollments. no Index seeks and table scans

## 6. STATISTICS IO and TIME

![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)
![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)

## 7. Five runs after warm-up

| Run | Order | A elapsed (ms) | B elapsed (ms) |
| --- | ----- | -------------- | -------------- |
| 1   | A → B | 8,050          | 6,906          |
| 2   | B → A | 7,088          | 7,110          |
| 3   | A → B | 6,917          | 7,046          |
| 4   | B → A | 7,014          | 6,883          |
| 5   | A → B | 7,010          | 7,043          |
| Avg |       | **7,215.8**    | **6,997.6**    |

## 8. Comparison

| Metric                    | Developer A                                                                                 | Developer B                                                                                 |
| ------------------------- | ------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------- |
| Returned rows             | 419,597                                                                                     | 419,597                                                                                     |
| Logical reads             | 21,076                                                                                      | 21,076                                                                                      |
| Physical reads            | 4                                                                                           | 0                                                                                           |
| Average CPU time (ms)     | 4,127.8                                                                                     | 4,118.8                                                                                     |
| Average elapsed time (ms) | 7,215.8                                                                                     | 6,997.6                                                                                     |
| Main logical operators    | Index Scan, Aggregate, Repartition Streams, Bitmap Create, Inner Join, Sort, Gather Streams | Index Scan, Aggregate, Repartition Streams, Bitmap Create, Inner Join, Sort, Gather Streams |
| Main physical operators   | Nonclustered Index Scan, Stream Aggregate, Hash Match, Parallelism, Bitmap, Sort            | Nonclustered Index Scan, Stream Aggregate, Hash Match, Parallelism, Bitmap, Sort            |
| Estimated subtree cost    | 20.6694                                                                                     | 20.6694                                                                                     |
| Final conclusion          | Faster in some rounds                                                                       | Lower average elapsed time by 218.2 ms                                                      |

## 9. Conclusion

Which one is faster, why, and could it flip if the data grows or the indexes change?
Both queries recorded the same logical read count in every round, and their average CPU times were close, Developer B had the lower average elapsed time in this test.
Yes, as data grows SQL server may change the plan it decides to use
