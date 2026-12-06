# Databases: Service Reference

Companion to **04-databases.md**. That guide teaches the concepts and has practice questions. This doc is the service-by-service lookup, from the cheat sheet's "Databases" tab. Analytics services (Redshift, Athena, Glue and so on) are in 05-integration-analytics-reference.md.

## Relational

### RDS (overview)
*Scope: AZ (in a VPC subnet group; Multi-AZ adds a standby)*
- **What:** Managed relational databases: MySQL, PostgreSQL, MariaDB, Oracle, SQL Server and Db2.
- **Use when:** "Managed relational database", "move an existing SQL database to AWS".
- **Cost:** Per instance-hour + storage + backups beyond free amount.
- **Gotchas:** AWS patches the engine and OS; no SSH access. Automated backups kept 1-35 days with point-in-time restore. Storage autoscaling available.

### RDS Multi-AZ
*Scope: Region (primary and standby in different AZs)*
- **What:** Synchronous standby copy in another AZ with automatic failover.
- **Use when:** "High availability", "survive an AZ failure", "automatic failover".
- **Cost:** About double the instance cost.
- **Gotchas:** For availability, not performance: the classic standby can't serve reads. Failover takes a minute or two and the DNS endpoint stays the same.

### RDS read replicas
*Scope: same region or cross-region*
- **What:** Asynchronous, readable copies of the database.
- **Use when:** "Read-heavy workload", "offload reporting queries", cross-region DR.
- **Cost:** Per replica instance + cross-region data transfer.
- **Gotchas:** For scaling reads, not HA. Replication lag means reads can be slightly stale. Can be promoted to a standalone database.

### RDS Proxy
*Scope: Region (in a VPC)*
- **What:** Managed connection pool in front of RDS or Aurora.
- **Use when:** "Lambda functions exhaust database connections"; faster failover.
- **Cost:** Per vCPU-hour of the database.
- **Gotchas:** Can enforce IAM authentication and pull credentials from Secrets Manager.

### RDS Custom
*Scope: AZ*
- **What:** RDS for Oracle and SQL Server with access to the underlying OS.
- **Use when:** "Need OS-level access or custom software on a managed database".
- **Cost:** Per instance-hour.
- **Gotchas:** You take on more responsibility than with regular RDS.

### Aurora
*Scope: Region (cluster storage across 3 AZs, in a VPC)*
- **What:** AWS-built MySQL- and PostgreSQL-compatible database with higher performance and availability than standard RDS.
- **Use when:** "High performance relational", "MySQL/PostgreSQL compatible", "up to 15 read replicas".
- **Cost:** Per instance-hour + storage + I/O (or I/O-Optimized pricing).
- **Gotchas:** Storage keeps 6 copies across 3 AZs and grows automatically. Writer and reader endpoints. Failover is typically faster than RDS Multi-AZ. **Aurora cloning** creates a copy-on-write clone of a cluster in minutes, much faster than restoring a snapshot. The clone shares storage with the source and you only pay for pages that change, so it's ideal for dev/test copies of production data (exam cue: "quickly create a test copy of a production Aurora database"). Clones can be shared across accounts.

### Aurora Serverless v2
*Scope: Region*
- **What:** Aurora that scales capacity up and down automatically in small increments.
- **Use when:** "Unpredictable or variable workload", "intermittent use".
- **Cost:** Per capacity unit-second + storage.
- **Gotchas:** Scales almost instantly; you set minimum and maximum capacity.

### Aurora Global Database
*Scope: multi-region*
- **What:** Replicates an Aurora database to other regions, typically in under a second.
- **Use when:** "Cross-region DR with RPO of about 1 second and RTO under a minute"; low-latency global reads.
- **Cost:** Instance and storage costs in each region + replication.
- **Gotchas:** Secondary regions are read-only until you promote one.

## NoSQL

### DynamoDB
*Scope: Region (serverless, outside your VPC)*
- **What:** Serverless key-value and document database with single-digit millisecond latency at any scale.
- **Use when:** "Serverless NoSQL", "key-value", "millions of requests per second", session data.
- **Cost:** On-demand (per request) or provisioned capacity + storage.
- **Gotchas:** Design around a partition key (plus optional sort key). GSIs and LSIs for other query patterns. Streams for change data capture, TTL to expire items, point-in-time recovery.

### DynamoDB global tables
*Scope: multi-region*
- **What:** Multi-region, multi-active replication of a DynamoDB table.
- **Use when:** "Active-active across regions", global low-latency reads and writes.
- **Cost:** Replicated write costs in each region.
- **Gotchas:** Any region accepts writes; last writer wins on conflicts.

### DAX
*Scope: Region (cluster in a VPC)*
- **What:** In-memory cache in front of DynamoDB.
- **Use when:** "Microsecond read latency for DynamoDB".
- **Cost:** Per node-hour.
- **Gotchas:** Works with the DynamoDB API, so few code changes. Only for DynamoDB; use ElastiCache for other databases.

### DocumentDB
*Scope: Region (cluster in a VPC)*
- **What:** Managed MongoDB-compatible document database.
- **Use when:** "MongoDB", "JSON documents".
- **Cost:** Per instance-hour + storage + I/O.
- **Gotchas:** Uses an Aurora-like storage layer across AZs.

### Keyspaces
*Scope: Region (serverless)*
- **What:** Serverless Apache Cassandra-compatible database.
- **Use when:** "Cassandra", "migrate a Cassandra workload".
- **Cost:** Per request or provisioned capacity + storage.
- **Gotchas:** Uses the Cassandra query language (CQL).

### Neptune
*Scope: Region (cluster in a VPC)*
- **What:** Managed graph database.
- **Use when:** "Social network", "relationships", "fraud rings", "knowledge graph".
- **Cost:** Per instance-hour + storage + I/O.
- **Gotchas:** Gremlin, openCypher and SPARQL queries.

### Timestream
*Scope: Region*
- **What:** Time-series database.
- **Use when:** "IoT sensor data", "metrics over time".
- **Cost:** By data written, stored and queried.
- **Gotchas:** Built-in time-series functions.

### QLDB
*Scope: Region*
- **What:** Ledger database with an immutable, verifiable history.
- **Use when:** Older exam questions: "immutable, cryptographically verifiable transaction log".
- **Cost:** N/A (retired).
- **Gotchas:** AWS has retired QLDB, so it's less likely on new exams.

## In-memory

### ElastiCache
*Scope: Region (cluster in a VPC, nodes in AZs)*
- **What:** Managed in-memory cache using Valkey, Redis OSS or Memcached.
- **Use when:** "Cache database queries", "session store", "leaderboard", "reduce database load".
- **Cost:** Per node-hour or serverless.
- **Gotchas:** Valkey/Redis: replication, Multi-AZ, persistence, sorted sets, pub/sub. Memcached: simple, multithreaded, no replication or persistence. Your app must handle caching logic.

### MemoryDB
*Scope: Region (in a VPC, multi-AZ)*
- **What:** Durable Redis/Valkey-compatible in-memory database.
- **Use when:** "In-memory speed as a primary database with durability".
- **Cost:** Per node-hour + data written.
- **Gotchas:** Unlike ElastiCache, data is durably stored in a multi-AZ transaction log.

## Migration

### DMS
*Scope: Region (replication instance in a VPC)*
- **What:** Migrates data between databases, with ongoing change data capture.
- **Use when:** "Migrate a database with minimal downtime".
- **Cost:** Per replication instance-hour or serverless capacity.
- **Gotchas:** Moves data, not stored procedures or schema logic. Source stays online during migration.

### Schema Conversion (SCT / DMS SC)
*Scope: desktop tool or Region*
- **What:** Converts schemas and code between different database engines.
- **Use when:** "Oracle to Aurora PostgreSQL" or any engine change.
- **Cost:** Free (pay for DMS).
- **Gotchas:** Use first for heterogeneous migrations, then DMS moves the data.

### Zero-ETL integrations
*Scope: Region*
- **What:** Automatically replicates data from Aurora, RDS or DynamoDB into Redshift for analytics.
- **Use when:** "Analytics on transactional data without building ETL pipelines".
- **Cost:** Mostly the source and target costs.
- **Gotchas:** Near real-time; no pipelines to maintain.
