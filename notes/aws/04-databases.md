# Databases & Analytics

## 0. Database picker (start here)

| Need | Service |
|---|---|
| Relational, OLTP, standard engines (MySQL, PostgreSQL, MariaDB, Oracle, SQL Server, Db2) | **RDS** |
| Relational, higher performance/availability, MySQL/PostgreSQL compatible | **Aurora** |
| Relational with unpredictable/intermittent load | **Aurora Serverless v2** |
| Key-value / NoSQL, single-digit ms at any scale, serverless | **DynamoDB** |
| Microsecond reads in front of DynamoDB | **DAX** |
| In-memory cache, session store, leaderboards | **ElastiCache** (Redis OSS / Valkey / Memcached) |
| Durable in-memory primary database (Redis-compatible) | **MemoryDB** |
| Data warehouse, OLAP, BI, columnar | **Redshift** |
| Query data in S3 with SQL, serverless | **Athena** |
| MongoDB-compatible documents | **DocumentDB** |
| Graph (social networks, fraud, recommendations) | **Neptune** |
| Cassandra-compatible wide column | **Keyspaces** |
| Time series (IoT, metrics) | **Timestream** |
| Search, log analytics | **OpenSearch** |
| Ledger / immutable history | **QLDB** was retired in 2025 (AWS points to Aurora PostgreSQL), but older question banks may still use QLDB for "immutable, cryptographically verifiable ledger" |

**Engine notes:** MySQL (open source, huge ecosystem), PostgreSQL (advanced features, PostGIS for geospatial), MariaDB (MySQL fork), Oracle and SQL Server (commercial: License Included or BYOL), Aurora (MySQL/PostgreSQL compatible, best performance and AWS-native features). Pick the purpose-built database for the job: don't put time series in RDS (Timestream) or analytics in DynamoDB (Redshift, or Athena on S3).

## 1. Amazon RDS

**Managed:** provisioning, patching, backups, Multi-AZ, read replicas, monitoring. **No SSH** (except **RDS Custom** for Oracle/SQL Server, which gives OS access).

### Multi-AZ vs Read Replicas (most-tested RDS concept)

| | Multi-AZ (instance) | Multi-AZ DB **cluster** | Read Replicas |
|---|---|---|---|
| Purpose | **High availability / DR** | HA + read scaling | **Read scaling** |
| Replication | **Synchronous** | Semi-synchronous | **Asynchronous** (eventual consistency) |
| Standby readable? | **No** | **Yes (2 readable standbys)** | Yes |
| Failover | Automatic, DNS flips, ~60–120 s | Faster (~35 s) | Manual **promotion** (becomes standalone) |
| Scope | Same Region, other AZ | 3 AZs, MySQL/PostgreSQL | Same AZ, cross-AZ, **cross-Region** |
| Count | 1 standby | 2 readers | Up to 15 (MySQL/MariaDB/PostgreSQL), 5 for Oracle/SQL Server |

- "Reporting queries slow down production" → **read replica**, point reports at it.
- "Survive AZ failure automatically" → **Multi-AZ**.
- "DR in another Region with low RPO for RDS" → **cross-Region read replica** (promote on disaster) or automated backup replication.
- Read replicas can themselves be Multi-AZ. Replication within the Region is **free** of data transfer; cross-Region is charged.
- Converting Single-AZ → Multi-AZ: **no downtime** (snapshot + restore to standby behind the scenes).

### Backups

- **Automated backups**: daily snapshot + transaction logs, retention **1–35 days** (0 disables), **point-in-time restore** to any second (within ~5 min of now). Restore = **new DB instance**.
- **Manual snapshots**: kept until you delete them; copy cross-Region/account.
- Stopped RDS restarts automatically after **7 days**. For long-term idle: snapshot and delete.
- **AWS Backup** for centralized policies, cross-account, vault lock.

### Security

- **Encryption at rest** (KMS) must be chosen **at creation**. To encrypt an existing unencrypted DB: **snapshot → copy snapshot with encryption → restore**. Read replicas of encrypted DB are encrypted; you can't have an unencrypted replica of an encrypted primary.
- **In transit**: SSL/TLS (can force via parameter group, e.g., `rds.force_ssl`).
- **IAM database authentication** (MySQL, PostgreSQL, MariaDB): token-based, no password.
- **Secrets Manager**: store and **auto-rotate** DB credentials (native RDS integration). (Parameter Store can store but doesn't auto-rotate.)
- Security groups control network access.

### Performance & operations

- **RDS Proxy**: connection pooling, **reduces failover time up to 66%**, enforces IAM auth, pulls creds from Secrets Manager. Must be in VPC. Classic with **Lambda**.
- **Connection management**: watch `max_connections`, pool connections in the app or with RDS Proxy, and spread read connections across replicas.
- **Storage autoscaling**: grows storage automatically when low. Set a sensible maximum.
- **Performance Insights**: find the queries causing load (wait events, top SQL).
- **Enhanced Monitoring**: OS-level metrics (vs CloudWatch hypervisor-level).
- **Blue/Green Deployments**: safe major version upgrades/schema changes with fast switchover.

## 2. Amazon Aurora

- MySQL- and PostgreSQL-compatible; up to ~5× MySQL / 3× PostgreSQL performance.
- **Storage**: shared cluster volume, **6 copies across 3 AZs**, auto grows in 10 GB increments to **128 TiB**. Tolerates loss of 2 copies for writes, 3 for reads. Self-healing.
- **Up to 15 Aurora Replicas**, sub-10 ms lag (share storage), automatic failover to a replica in **< 30 s** (set **failover priority tiers** 0–15).
- **Endpoints**: **Cluster (writer) endpoint**, **Reader endpoint** (load-balances across replicas), **Custom endpoints** (subset of instances, e.g., bigger instances for analytics), Instance endpoints.
- **Aurora Auto Scaling**: replica count by CPU/connections.
- **Aurora Serverless v2**: scales capacity (ACUs) in fine increments instantly, up to 128 ACUs, and can now pause at 0 ACUs when idle; set min/max ACUs to control cost. Mix with provisioned instances. For **variable, unpredictable, intermittent** workloads, dev/test, multi-tenant SaaS.
- **Aurora Global Database**: one primary Region + read-only secondary Regions; storage-level replication typically **< 1 s**; promote secondary in **< 1 minute (RTO)**, RPO ~1 s. "Global low-latency reads + cross-Region DR for relational" → Global Database. **Write forwarding** lets secondaries forward writes.
- **Backtrack** (MySQL): rewind the DB in place to a prior time without restore.
- **Cloning**: copy-on-write, fast, cheap clone for testing (faster than snapshot restore).
- **Parallel Query** (MySQL): pushes query processing down to the storage layer for faster analytical queries on live data.
- **Aurora ML**, **Babelfish** (SQL Server T-SQL on Aurora PostgreSQL), **zero-ETL** to Redshift.
- **Storage configurations** (chosen per cluster; same storage, different billing): **Aurora Standard** = lower instance and storage price, pay per I/O request; best for low-to-moderate I/O. **Aurora I/O-Optimized** = no I/O charges, higher instance and storage price; predictable bills, usually cheaper once I/O is more than ~25% of Aurora spend (AWS cites up to 40% savings). Works with provisioned and Serverless v2. Switch Standard → I/O-Optimized once every 30 days; back to Standard anytime. "I/O-heavy or unpredictable I/O costs" → I/O-Optimized; "low I/O, minimize cost" → Standard.

## 3. Amazon DynamoDB

### Data model

- Table → items (max **400 KB**) → attributes. Primary key = **Partition key** (hash) or **Partition + Sort key** (composite).
- Choose a **high-cardinality** partition key to avoid **hot partitions**.
- Design tips: composite sort keys (e.g., `STATUS#DATE`) give flexible range queries; **sparse indexes** only index items that have the attribute; **Query** (by key) is far cheaper and faster than **Scan** (reads the whole table); keep items small and put big blobs in S3.

### Capacity modes

- **On-demand**: pay per request; instant scaling; **unpredictable/spiky/new** workloads.
- **Provisioned**: set RCU/WCU; **Auto Scaling** (target tracking via Application Auto Scaling); cheaper for **steady, predictable** traffic; can use reserved capacity.
- **RCU** = 1 strongly consistent read/s of up to **4 KB** (or 2 eventually consistent). **WCU** = 1 write/s of up to **1 KB**. Transactions cost **2×**.
    - Example: 10 strongly consistent reads/s of 6 KB items → each = 2 RCU (round up 6/4) → **20 RCU**. Eventually consistent → 10 RCU.
    - 5 writes/s of 2.5 KB → 3 WCU each → **15 WCU**.
- Throttling → `ProvisionedThroughputExceededException` → exponential backoff, better key design, or DAX for reads.
- **Table classes**: Standard, and **Standard-IA** for tables that are stored a lot but read rarely (cheaper storage, pricier reads/writes).

### Indexes

| | Global Secondary Index (GSI) | Local Secondary Index (LSI) |
|---|---|---|
| Key | **Different partition key** (and sort key) | **Same partition key**, different sort key |
| When created | **Any time** | **Only at table creation** |
| Consistency | Eventually consistent only | Strong or eventual |
| Capacity | **Its own** RCU/WCU (throttled GSI can throttle the base table writes) | Shares table's |
| Limit | 20 per table (default) | 5 per table |

### Features

- **DAX**: in-memory cache for DynamoDB, **microsecond** reads, API-compatible (minimal code change). Item cache + query cache. (ElastiCache is for aggregation results / generic caching.)
- **DynamoDB Streams**: ordered item-level changes, retained **24 h** → trigger **Lambda** (event-driven: send email on new user, replicate, audit). Alternative: **Kinesis Data Streams for DynamoDB** (longer retention, more consumers).
- **Global Tables**: **multi-Region, multi-active** (read/write in every Region), last-writer-wins (and multi-Region strong consistency option). Requires streams.
- **TTL**: auto-delete expired items at no cost (sessions, temp data).
- **Backups**: **PITR** (continuous, up to 35 days), on-demand backups, **export to S3** (no RCU consumed, requires PITR), import from S3.
- **Transactions**: ACID across multiple items/tables.
- **Fine-grained access** with IAM conditions (`dynamodb:LeadingKeys`) → users only access their own items (Cognito + web identity).
- **Gateway VPC endpoint** for private access.
- Big objects → store in **S3**, keep pointer in DynamoDB.

## 4. ElastiCache and MemoryDB

| | Redis OSS / Valkey | Memcached |
|---|---|---|
| Persistence / backup | **Yes** (snapshots, AOF) | No |
| Replication / Multi-AZ failover | **Yes** | No |
| Data types | Rich (sorted sets → **leaderboards**, pub/sub, geo) | Simple key-value |
| Threads | Mostly single-threaded per shard | **Multithreaded** |
| Sharding | Cluster mode | Yes (client-side) |

- Pick Redis/Valkey for HA, persistence, complex types. Pick Memcached for simplest, multithreaded, no persistence.
- Redis/Valkey use cases: session store, leaderboards (sorted sets), geospatial lookups, **rate limiting** (counters with expiry), pub/sub.
- **Caching strategies**: **Lazy loading / cache-aside** (load on miss; stale data possible) vs **Write-through** (write to cache on every DB write; fresh but wasteful). Add **TTL** to both.
- **Session store** for stateless web tiers → ElastiCache (or DynamoDB).
- Requires app code changes (unlike DAX's drop-in API).
- **Redis AUTH** / IAM auth, encryption in transit/at rest.
- **MemoryDB**: Redis-compatible, **durable Multi-AZ transactional log** → use as primary DB, not just cache.
- **ElastiCache Serverless** exists for no-capacity-planning.
- A cache pays off when reads far outnumber writes, the same data is requested repeatedly, and the cache costs less than scaling the database.

## 5. Analytics services (often in SAA questions with databases)

- **Redshift**: columnar MPP data warehouse, petabyte scale, SQL/BI. **RA3** nodes separate compute and managed storage. **Redshift Serverless**. **Spectrum** = query S3 data from Redshift without loading. **Concurrency scaling**. Snapshots auto to S3; **cross-Region snapshot copy** for DR (KMS: snapshot copy grant). Multi-AZ for RA3. Load from S3 via **COPY** (Firehose uses this).
- **Athena**: serverless SQL on S3 (Presto/Trino). Pay per TB scanned → use **columnar formats (Parquet/ORC), compression, partitioning** to cut cost. Federated query to other sources. Query **CloudTrail, VPC Flow Logs, ALB logs** in S3.
- **AWS Glue**: serverless ETL (Spark), **Data Catalog** (metadata used by Athena/Redshift Spectrum/EMR), **crawlers** infer schema, Glue DataBrew (visual prep, 250+ built-in transforms), job bookmarks (process only new data).
- **Lake Formation**: build a **data lake** on S3 quickly with centralized **fine-grained permissions** (row/column level) across Athena/Redshift/EMR.
- **EMR**: managed Hadoop/Spark/Hive/HBase/Presto clusters; use Spot for task nodes. EMR Serverless.
- **OpenSearch**: search, log analytics, dashboards (often fed by Firehose/CloudWatch Logs). Not a primary DB.
- **QuickSight**: serverless BI dashboards, ML insights (anomalies, forecasts), embedded analytics, **SPICE** in-memory engine, per-user or capacity pricing.
- **Amazon Managed Service for Apache Flink** (formerly Kinesis Data Analytics): real-time stream processing.
- **Amazon MWAA** (Managed Workflows for Apache Airflow): orchestrate data pipelines written as Python DAGs. Step Functions is the AWS-native alternative.

## 6. Migration

- **DMS (Database Migration Service)**: migrate with **minimal downtime**, source stays live; **CDC** (change data capture) for continuous replication. Homogeneous (Oracle → Oracle) or heterogeneous (Oracle → Aurora PostgreSQL).
- **SCT (Schema Conversion Tool)** / DMS Schema Conversion: convert schema for **heterogeneous** migrations.
- RDS MySQL → Aurora MySQL: create an **Aurora read replica** of RDS and promote, or snapshot restore.
- Huge datasets / limited bandwidth → **Snowball Edge** + DMS.

## 7. Scenario cheat list

| Scenario | Answer |
|---|---|
| Read-heavy relational, slow reports | Read replicas (or Aurora replicas + reader endpoint) |
| Automatic AZ failover for RDS | Multi-AZ |
| Encrypt existing unencrypted RDS | Snapshot → encrypted copy → restore |
| Lambda exhausting DB connections | RDS Proxy |
| Rotate DB passwords automatically | Secrets Manager |
| Global relational DR, RPO ~1 s, RTO < 1 min | Aurora Global Database |
| Unpredictable relational workload | Aurora Serverless v2 |
| Quickly test against production copy | Aurora cloning |
| Undo a bad UPDATE in Aurora MySQL quickly | Backtrack |
| Key-value, millions of req/s, serverless | DynamoDB |
| Spiky / unknown traffic on DynamoDB | On-demand mode |
| Microsecond reads on DynamoDB, no code changes | DAX |
| Query DynamoDB by a different attribute after creation | GSI |
| React to new DynamoDB items | Streams → Lambda |
| Multi-Region active-active NoSQL | DynamoDB Global Tables |
| Expire session data automatically | DynamoDB TTL |
| Real-time leaderboard | ElastiCache Redis sorted sets |
| SQL on S3 logs, serverless, cheap | Athena (+ Parquet, partitions) |
| BI warehouse joining large datasets | Redshift |
| Data lake permissions at column level | Lake Formation |
| Migrate Oracle → Aurora PostgreSQL with minimal downtime | SCT + DMS (CDC) |

**Small-business lens:** DynamoDB on-demand or Aurora Serverless v2 means near-zero cost at low traffic and no capacity planning, which is ideal for a new SaaS. Use Secrets Manager + RDS Proxy if Lambda talks to a relational DB.

---

# Practice Questions — Databases

**Q1.** A reporting job is slowing down a production RDS PostgreSQL database. What's the most cost-effective fix?
A) Multi-AZ  B) Read replica for reporting  C) Larger instance  D) DAX

**Q2.** An RDS MySQL database must fail over automatically if its AZ fails, with no data loss. What should you use?
A) Read replica in another AZ  B) Multi-AZ deployment  C) Cross-Region snapshot  D) DynamoDB Global Tables

**Q3.** An existing RDS database is unencrypted, and compliance now requires encryption at rest. What do you do?
A) Enable encryption in console  B) Snapshot, copy the snapshot with encryption, restore  C) Create an encrypted read replica  D) Use SSL

**Q4.** A global app needs relational reads with low latency in 3 Regions and DR with RTO under 1 minute. What's the solution?
A) RDS cross-Region read replicas  B) Aurora Global Database  C) DynamoDB Global Tables  D) Multi-AZ

**Q5.** A developer ran a bad DELETE on Aurora MySQL 10 minutes ago. What's the fastest recovery that doesn't create a new cluster?
A) PITR restore  B) Backtrack  C) Snapshot restore  D) Cloning

**Q6.** An app reads 20 items/s, 7 KB each, with strongly consistent reads. How many RCUs?
A) 20  B) 35  C) 40  D) 70

**Q7.** A DynamoDB-backed app needs microsecond read latency with minimal code changes. What should you add?
A) ElastiCache Redis  B) DAX  C) Read replicas  D) Global Tables

**Q8.** After launch, a team needs to query a DynamoDB table by "email", which isn't the partition key. What should they do?
A) Add an LSI  B) Add a GSI  C) Scan the table  D) Recreate the table

**Q9.** A startup can't predict traffic on its new DynamoDB table and wants no capacity planning. Which mode?
A) Provisioned with auto scaling  B) On-demand  C) Reserved capacity  D) DAX

**Q10.** When a new order is written to DynamoDB, a confirmation email must be sent. What's the most serverless design?
A) Cron polling  B) DynamoDB Streams → Lambda → SES  C) SQS FIFO  D) Kinesis Firehose

**Q11.** A gaming company needs a real-time leaderboard sorted by score. Which service?
A) RDS  B) ElastiCache Redis (sorted sets)  C) Memcached  D) Redshift

**Q12.** Analysts want to run SQL on CSV logs in S3 at the lowest cost and query faster. What should they do?
A) Load into Redshift  B) Athena, converting data to partitioned Parquet  C) EMR cluster 24/7  D) RDS

**Q13.** An app needs DB credentials rotated every 30 days automatically. Which service?
A) Parameter Store  B) Secrets Manager  C) KMS  D) IAM roles

**Q14.** An Oracle DB must migrate to Aurora PostgreSQL with minimal downtime. Which tools?
A) DMS only  B) SCT + DMS with CDC  C) Snowball  D) DataSync

**Q15.** A relational dev database is used only a few hours a day at unpredictable times. Cheapest managed option?
A) RDS Multi-AZ  B) Aurora Serverless v2  C) Aurora with 15 replicas  D) Redshift

**Q16.** The analytics team wants a separate set of larger Aurora replicas for heavy queries, without affecting app reads. What should they use?
A) Reader endpoint  B) Custom endpoint  C) Cluster endpoint  D) RDS Proxy

## Answers

1. **B.** A read replica offloads read/report traffic.
2. **B.** Multi-AZ uses synchronous replication with automatic failover.
3. **B.** Encryption can't be enabled in place.
4. **B.** Aurora Global Database gives sub-second replication and fast promotion.
5. **B.** Backtrack rewinds in place.
6. **C.** 7 KB → 2 RCU per read (round up 7/4) × 20 = **40**.
7. **B.** DAX is API-compatible and gives microsecond reads.
8. **B.** A GSI can be added any time, with a different partition key.
9. **B.** On-demand needs no capacity planning.
10. **B.** Event-driven and serverless.
11. **B.** Redis sorted sets.
12. **B.** Columnar, partitioned data reduces bytes scanned.
13. **B.** Secrets Manager has native rotation.
14. **B.** A heterogeneous migration needs schema conversion, and CDC keeps downtime minimal.
15. **B.** Aurora Serverless v2 scales with the load.
16. **B.** A custom endpoint targets a subset of instances.
