# Integration, Streaming & Analytics: Service Reference

Companion to **05-integration-streaming.md**. That guide teaches the concepts and has practice questions. This doc is the service-by-service lookup, from the cheat sheet's "Integration & analytics" tab.

## Application integration

### SQS
*Scope: Region (outside your VPC)*
- **What:** Fully managed message queue. Consumers poll for messages, process them, then delete them.
- **Use when:** "Decouple components", "buffer traffic spikes", "don't lose orders when the backend is slow".
- **Cost:** Per million requests (generous free tier).
- **Gotchas:** Standard: at-least-once delivery, best-effort order, near-unlimited throughput. FIFO: strict order and exactly-once processing, lower throughput. Visibility timeout, dead-letter queues, retention up to 14 days, long polling.

### SNS
*Scope: Region*
- **What:** Pub/sub: publish once and SNS pushes a copy to every subscriber (SQS, Lambda, HTTP, email, SMS, mobile push).
- **Use when:** "Fan-out", "notify multiple systems of one event", "send email or SMS alerts".
- **Cost:** Per million publishes + per delivery.
- **Gotchas:** Stores nothing, so subscribers must be reachable. SNS to several SQS queues is the classic fan-out. Filter policies live on subscriptions. FIFO topics deliver only to SQS.

### EventBridge
*Scope: Region (buses can send across regions and accounts)*
- **What:** Serverless event bus that routes events to targets using content-based rules; includes a scheduler and SaaS event sources.
- **Use when:** "React to AWS service events", "route events by content", "run a task on a schedule", "SaaS integration".
- **Cost:** Per million events.
- **Gotchas:** Richer filtering than SNS, plus archive and replay. AWS services publish events here (EC2 state changes, GuardDuty findings). EventBridge Scheduler replaces cron on a server.

### Step Functions
*Scope: Region*
- **What:** Visual workflows that orchestrate Lambda, ECS, Glue and other services, with retries, branching and waits.
- **Use when:** "Orchestrate a multi-step workflow", "order processing with retries", "human approval step".
- **Cost:** Per state transition (Standard) or per request and duration (Express).
- **Gotchas:** Standard workflows run up to a year with exactly-once steps. Express workflows are for high-volume, short runs (up to 5 minutes).

### Amazon MQ
*Scope: Region (brokers in a VPC, multi-AZ option)*
- **What:** Managed Apache ActiveMQ and RabbitMQ message brokers.
- **Use when:** "Migrate an existing app that uses JMS, AMQP or MQTT without code changes".
- **Cost:** Per broker instance-hour + storage.
- **Gotchas:** Not serverless: you choose and size brokers. For new cloud-native apps, use SQS and SNS.

### AppFlow
*Scope: Region*
- **What:** No-code data transfer between SaaS apps (Salesforce, Slack, ServiceNow and more) and AWS services like S3 and Redshift.
- **Use when:** "Move Salesforce data into S3 or Redshift on a schedule".
- **Cost:** Per flow run + data processed.
- **Gotchas:** Can filter, map and validate fields along the way.

## Streaming

### Kinesis Data Streams
*Scope: Region*
- **What:** Real-time data stream split into shards; multiple consumers read the same data and can replay it.
- **Use when:** "Real-time clickstream, IoT or log data", "multiple consumers", "replay data".
- **Cost:** On-demand, or per shard-hour + data.
- **Gotchas:** Ordered within a shard (by partition key). Retention 24 hours by default, up to 365 days. Consumers pull; enhanced fan-out gives each consumer dedicated throughput.

### Data Firehose
*Scope: Region*
- **What:** Fully managed delivery of streaming data into S3, Redshift, OpenSearch, Splunk and HTTP endpoints.
- **Use when:** "Load streaming data into S3 or Redshift with no code", "near real-time".
- **Cost:** Per GB ingested.
- **Gotchas:** Buffers by size or time, so it's near real-time, not instant. Can transform records with Lambda and convert to Parquet. No replay. Formerly Kinesis Data Firehose.

### MSK
*Scope: Region (brokers in a VPC across AZs)*
- **What:** Managed Apache Kafka, provisioned or serverless.
- **Use when:** "Kafka", "migrate an existing Kafka workload".
- **Cost:** Per broker-hour + storage, or serverless.
- **Gotchas:** Kafka-compatible, so existing Kafka tools and clients work. Kinesis is the simpler AWS-native alternative.

## Analytics

### Glue
*Scope: Region*
- **What:** Serverless ETL on Spark or Python, plus the Glue Data Catalog and crawlers.
- **Use when:** "Serverless ETL", "convert CSV to Parquet", "discover schemas of data in S3".
- **Cost:** Per DPU-hour for jobs; Data Catalog per object and request.
- **Gotchas:** The Data Catalog is shared by Athena, Redshift Spectrum and EMR. Glue Studio builds jobs visually; Glue DataBrew is no-code data prep.

### EMR
*Scope: Region (a cluster runs in one AZ, in a VPC)*
- **What:** Managed Spark, Hadoop, Hive and Presto, on EC2 clusters, EKS or serverless.
- **Use when:** "Big data processing with Spark or Hadoop", "migrate on-premises Hadoop".
- **Cost:** EC2 cost + EMR fee per instance, or serverless.
- **Gotchas:** More control than Glue, more to manage. Use Spot Instances for task nodes to cut cost.

### Lake Formation
*Scope: Region*
- **What:** Builds and secures a data lake on S3 with fine-grained permissions down to column and row.
- **Use when:** "Centralized permissions for a data lake", "column-level access control".
- **Cost:** Free (pay for underlying services).
- **Gotchas:** Built on the Glue Data Catalog. Shares data lake tables across accounts.

### QuickSight
*Scope: Region (account-wide)*
- **What:** Serverless business intelligence dashboards and visualizations.
- **Use when:** "BI dashboards", "visualize data for business users".
- **Cost:** Per user per month, or capacity pricing.
- **Gotchas:** Connects to Athena, Redshift, RDS, S3 and more.

### Athena
*Scope: Region (serverless)*
- **What:** Serverless SQL queries on data stored in S3.
- **Use when:** "Query logs or data in S3 with SQL, no infrastructure".
- **Cost:** Per TB scanned.
- **Gotchas:** Partition and use columnar formats like Parquet to scan less and pay less. Uses the Glue Data Catalog.

### Redshift
*Scope: AZ (provisioned cluster, Multi-AZ option) or Region (Serverless)*
- **What:** Columnar data warehouse for SQL analytics on large datasets.
- **Use when:** "Data warehouse", "BI dashboards", "complex analytical queries".
- **Cost:** Per node-hour or Serverless per RPU-hour + storage.
- **Gotchas:** Not for transactional workloads. Redshift Spectrum queries data directly in S3.

### OpenSearch Service
*Scope: Region (domain across AZs, optionally in a VPC)*
- **What:** Managed search and log analytics (OpenSearch/Elasticsearch).
- **Use when:** "Full-text search", "log analytics", "search a product catalog".
- **Cost:** Per instance-hour + storage, or serverless.
- **Gotchas:** Often fed from DynamoDB or S3; not a primary database.
