# Decoupling, Messaging & Streaming (SQS, SNS, EventBridge, Kinesis, MSK, Step Functions)

## 0. Which one? (start here)

| Pattern | Service | Keyword triggers |
|---|---|---|
| **Queue**: one consumer group pulls work, buffer between tiers | **SQS** | "decouple", "buffer", "absorb spikes", "worker", "process asynchronously", "don't lose orders" |
| **Pub/sub push** to many subscribers | **SNS** | "fan-out", "notify multiple systems", "email/SMS alerts" |
| **Event routing** with rules/filtering, SaaS & AWS service events, schedules | **EventBridge** | "react to AWS service events", "route events by content", "third-party SaaS events", "cron schedule", "cross-account event bus" |
| **Real-time stream**, ordered, replayable, many consumers reading the same data | **Kinesis Data Streams** | "real-time analytics", "clickstream", "IoT telemetry", "replay", "multiple apps consume same stream", "ordering per key" |
| **Load streaming data into storage** with no code | **Amazon Data Firehose** | "near real-time", "deliver to S3/Redshift/OpenSearch/Splunk", "serverless ingestion", "transform with Lambda" |
| **Apache Kafka** | **MSK** | "existing Kafka", "Kafka APIs", "large messages >1 MB" |
| **Existing app uses JMS/AMQP/MQTT/STOMP** (ActiveMQ/RabbitMQ) | **Amazon MQ** | "migrate on-prem message broker without code changes" |
| **Orchestrate multi-step workflow** with retries, branching, human approval | **Step Functions** | "workflow", "coordinate Lambdas", "state machine", "wait for approval" |
| Real-time SQL/Java stream processing | **Managed Service for Apache Flink** | "real-time analytics on stream with windows/aggregation" |

> **Rule of thumb:** SQS = *pull, one consumer per message, delete after processing.* SNS = *push, copy to every subscriber, no storage.* Kinesis = *ordered log, many readers, replay, records expire after retention.* EventBridge = *smart router with rules.*

## 1. Amazon SQS

### Standard vs FIFO

| | Standard | FIFO |
|---|---|---|
| Throughput | **Nearly unlimited** | 300 msg/s per API action (**3,000 with batching**); **high-throughput mode** goes much higher (tens of thousands/s per queue) |
| Delivery | **At-least-once** (occasional duplicates) | **Exactly-once processing** (dedup window **5 min**) |
| Ordering | Best-effort | **Strict, per message group ID** |
| Name | Any | Must end in **`.fifo`** |

- **Message group ID**: ordering within a group; different groups processed in parallel (e.g., group by customer ID).
- **Deduplication**: content-based (SHA-256 of body) or explicit dedup ID.
- **Can't convert** Standard ↔ FIFO; create a new queue.

### Key settings and numbers

- **Message size**: historically **256 KB** (the number most exam questions use). AWS raised the limit to 1 MiB in 2025. Bigger payloads → **SQS Extended Client Library** (store body in S3, pointer in SQS).
- **Retention**: default **4 days**, range 1 min – **14 days**.
- **Visibility timeout**: default **30 s**, max **12 h**. While a consumer processes, the message is hidden. If not deleted before timeout → **becomes visible again → processed twice**.
    - "Messages processed multiple times" → **increase visibility timeout** (≥ processing time; Lambda: AWS recommends 6× function timeout) or call `ChangeMessageVisibility`.
- **Long polling**: `ReceiveMessageWaitTimeSeconds` up to **20 s** → fewer empty responses, **lower cost**, lower latency. "Reduce empty receives / API cost" → long polling.
- **Delay queue**: delay delivery up to **15 minutes** (queue-level or per-message timer).
- **Dead-letter queue (DLQ)**: after **maxReceiveCount** failed receives, move to DLQ for analysis ("poison pill" messages). FIFO queue's DLQ must be FIFO. Set DLQ retention longer than source. **Redrive** back to source after fixing.
- **Batching**: up to 10 messages per Send/Receive/Delete call → lower cost.
- **Security**: SSE-SQS or **SSE-KMS**, HTTPS in transit, **queue access policy** (resource policy) for cross-account or allowing **SNS/S3** to send. VPC interface endpoint.
- **Temporary queues / request-response**: virtual queues via Temporary Queue Client.

### SQS patterns for the exam

- **Decouple web tier from processing tier**: web → SQS → worker ASG. If workers die, messages wait (durability).
- **Scale workers on queue depth**: backlog-per-instance custom metric + target tracking (see Auto Scaling guide).
- **Lambda + SQS**: event source mapping polls; batch size up to 10,000 (standard) with batching window; **partial batch response** (`ReportBatchItemFailures`) so only failed messages retry; max concurrency setting on the event source.
- **Throttle-protect a database**: write requests into SQS, a controlled consumer writes to DB at sustainable rate.
- **S3 event → SQS** for reliable processing of uploaded files.

## 2. Amazon SNS

- **Topics**; publishers push; subscribers: **SQS, Lambda, HTTP/S, email, SMS, mobile push, Firehose**.
- **Fan-out pattern**: **SNS → multiple SQS queues** so each downstream service processes every message independently and durably. (Classic: "order placed → fulfillment, analytics, and email all need it".) Queue access policy must allow SNS to send.
- **Message filtering**: **subscription filter policies** (JSON on message attributes or body) so each subscriber gets only the messages it wants (e.g., only `order_type = "premium"`).
- **SNS FIFO topics**: ordering + dedup; subscribers SQS FIFO/standard queues (and Lambda in some configurations).
- No persistence/retry storage beyond delivery retries → **DLQ (SQS) per subscription** for failed deliveries.
- Max message 256 KB (extended client library with S3 for larger).
- Encryption with KMS, access policies for cross-account publishing.
- **S3 event notifications** can target SNS, SQS, Lambda, or **EventBridge** (EventBridge gives advanced filtering and many targets).

## 3. Amazon EventBridge

- **Event buses**: **default** (AWS service events), **custom** (your apps), **partner** (SaaS: Zendesk, Datadog, Shopify, etc.).
- **Rules** match event patterns (by source, detail-type, fields) → route to **targets** (Lambda, SQS, SNS, Step Functions, Kinesis, ECS tasks, API destinations (any HTTP API), another bus...).
- **Schedules**: **EventBridge Scheduler** for cron/rate/one-time at scale. "Run a Lambda every night at 2 AM serverlessly" → EventBridge schedule.
- **Archive & replay** events. **Schema registry** (generate code bindings).
- **Cross-account / cross-Region** event delivery (bus resource policies), e.g., centralize security events from all org accounts.
- **EventBridge Pipes**: point-to-point source → filter → enrich → target (e.g., SQS → Step Functions) with no glue code.
- Common: "**React when an EC2 instance changes state / when GuardDuty finds something / when an S3 object is created / when a CloudTrail API call happens**" → EventBridge rule.

**SNS vs EventBridge:** SNS = high-throughput simple fan-out, SMS/email/mobile push. EventBridge = content-based routing to many target types, SaaS integration, schedules, archive/replay.

## 4. Kinesis family

### Kinesis Data Streams (KDS)

- **Shards** = unit of capacity (provisioned mode):
    - **Write: 1 MB/s or 1,000 records/s per shard**
    - **Read: 2 MB/s per shard** shared across consumers (standard), or **2 MB/s per consumer per shard with Enhanced Fan-Out** (push via HTTP/2, ~70 ms latency).
- **On-demand mode**: auto scales capacity (default up to 200 MB/s write, scaling based on peak of last 30 days); **provisioned mode**: you manage shard count (split/merge = resharding).
- **Partition key** → determines shard → **ordering guaranteed per partition key** (within a shard). Hot partition key → `ProvisionedThroughputExceeded`; use a better-distributed key.
- **Retention**: default **24 h**, up to **365 days**. **Replay** possible (consumers track position/checkpoint).
- Record max **1 MB** (data blob).
- Producers: SDK, **KPL** (batching, aggregation), Kinesis Agent, IoT, CloudWatch Logs subscription. Consumers: **KCL** (uses DynamoDB for checkpoints, one worker per shard max), Lambda, Firehose, Flink.
- Data is **not deleted on consumption**; multiple apps read the same data independently (unlike SQS).
- Encryption with KMS, VPC endpoints.

### Amazon Data Firehose (formerly Kinesis Data Firehose)

- **Fully managed, serverless, auto-scaling** delivery to: **S3, Redshift (via S3 + COPY), OpenSearch, Splunk, HTTP endpoints, and partners (Datadog, New Relic...), Apache Iceberg tables**.
- **Near real-time**: buffers by size (1–128 MB) or time (0–900 s); zero-buffering option for low latency. (Older notes say "60 seconds minimum": that limit is gone.)
- Optional **Lambda transformation**, **format conversion to Parquet/ORC** (with Glue schema), compression, dynamic partitioning into S3 prefixes.
- **No data storage, no replay**; failed records go to an S3 backup bucket.
- Source can be direct PUT, KDS, MSK, CloudWatch Logs, IoT, etc.

**KDS vs Firehose (very common):**

| | Kinesis Data Streams | Data Firehose |
|---|---|---|
| Latency | **Real-time** (~200 ms; 70 ms EFO) | **Near real-time** (buffered) |
| Management | Shards (or on-demand) | Fully managed |
| Custom consumers | Yes (KCL, Lambda, multiple apps) | No; fixed destinations |
| Storage/replay | Yes, 1–365 days | No |
| "Load into S3/Redshift/OpenSearch with least effort" | ✗ | ✓ |
| "Real-time custom processing, replay, multiple consumers" | ✓ | ✗ |

Frequent combo: **KDS (ingest, real-time apps) → Firehose (archive to S3) → Athena/Glue**.

### Other Kinesis / streaming

- **Managed Service for Apache Flink**: real-time SQL/Java/Python stream processing (windows, anomaly detection) on KDS/MSK.
- **Kinesis Video Streams**: ingest video from cameras for ML (Rekognition) / playback.
- **Amazon MSK**: managed **Apache Kafka** (brokers, ZooKeeper/KRaft managed); **MSK Serverless**; **MSK Connect**. Choose when the requirement says Kafka, or needs large message sizes / long retention (unlimited with tiered storage).

## 5. SQS vs SNS vs Kinesis summary

| | SQS | SNS | Kinesis Data Streams |
|---|---|---|---|
| Model | Pull (consumers poll) | Push to subscribers | Pull (shard iterators) or push (EFO) |
| Data after consume | **Deleted** | Not stored | **Retained** until retention ends |
| Consumers | Many workers, each message to **one** | Each subscriber gets a copy | Many apps each read **all** data |
| Ordering | FIFO queues only | FIFO topics only | Per shard / partition key |
| Capacity planning | None | None | Shards (or on-demand) |
| Replay | No | No | **Yes** |

## 6. Step Functions (orchestration)

- **State machines** in JSON (Amazon States Language), visual workflow. States: Task, Choice, Parallel, **Map** (iterate; **Distributed Map** for millions of S3 objects), Wait, Pass, Succeed, Fail.
- **Built-in retries, catch/error handling**, timeouts.
- **Standard workflows**: up to **1 year**, exactly-once execution, auditable history. Long-running, **human approval** (task token callback pattern, `.waitForTaskToken`).
- **Express workflows**: up to **5 minutes**, high volume (100k+/s), at-least-once, cheaper. IoT ingestion, streaming transforms.
- **SDK integrations** to 200+ services directly (no Lambda glue needed).
- Keywords: "coordinate multiple Lambda functions with error handling", "order processing workflow", "manual approval step", "avoid long-running Lambda waiting" → Step Functions.
- **SWF** is legacy; Step Functions is the modern answer. For Python-defined data pipelines, **MWAA** (managed Airflow) is the other option.

## 7. Amazon MQ

- Managed **ActiveMQ** and **RabbitMQ**. Supports JMS, AMQP, MQTT, OpenWire, STOMP.
- Choose when **migrating an existing broker without rewriting** apps. Otherwise prefer SQS/SNS (more scalable, serverless).
- HA: active/standby across 2 AZs (ActiveMQ), cluster (RabbitMQ).

## 8. Other "auxiliary" services frequently bundled with these questions

- **API Gateway → SQS/Kinesis direct integration**: ingest without Lambda.
- **AppSync**: managed **GraphQL** API with real-time subscriptions (WebSockets), offline sync for mobile.
- **SES**: send email (transactional/marketing). (SNS email is for simple notifications to subscribers.)
- **AWS AppFlow**: no-code data transfer between **SaaS apps (Salesforce, Slack, Zendesk) and AWS** (S3, Redshift).
- **AWS Transfer Family**: managed **SFTP/FTPS/FTP/AS2** into S3/EFS: "partners upload via SFTP".
- **DataSync**: online data transfer on-prem ↔ S3/EFS/FSx (scheduled, incremental, encryption, verification).
- **Snow family** (Snowball Edge): offline transfer for **TBs–PBs** when network is too slow; edge compute.
- **Storage Gateway**: hybrid storage: **S3 File Gateway** (NFS/SMB to S3), **FSx File Gateway**, **Volume Gateway** (iSCSI, cached/stored), **Tape Gateway** (virtual tape library → Glacier).
- **IoT Core**: MQTT device connectivity, rules engine → Kinesis/Lambda/DynamoDB.

## 9. Scenario cheat list

| Scenario | Answer |
|---|---|
| Orders must not be lost if processing tier fails | SQS between tiers |
| Process orders **in order per customer**, no duplicates | SQS **FIFO** with MessageGroupId = customer ID |
| Same message to email service, analytics, inventory | **SNS → multiple SQS** (fan-out) |
| Each subscriber only wants some message types | SNS subscription **filter policies** (or EventBridge rules) |
| Messages being processed twice | Increase **visibility timeout** |
| Too many empty ReceiveMessage calls | **Long polling** (WaitTimeSeconds up to 20) |
| Failing messages blocking processing | **DLQ** with maxReceiveCount |
| Message payloads of 5 MB | S3 + SQS Extended Client (store payload in S3) |
| Delay processing of new messages by 5 min | **Delay queue** |
| Clickstream real-time analytics, multiple consumers, replay | **Kinesis Data Streams** |
| Stream logs to S3/Redshift/OpenSearch, no admin | **Data Firehose** |
| Convert streaming JSON to Parquet in S3 | Firehose record format conversion |
| KDS consumers lagging, multiple apps share throughput | **Enhanced fan-out** |
| `ProvisionedThroughputExceeded` on KDS | More shards / on-demand mode / better partition key |
| Existing Kafka workloads | **MSK** |
| Migrate ActiveMQ app with no code changes | **Amazon MQ** |
| React to EC2 state change / AWS API call | **EventBridge** rule |
| Ingest Salesforce/Zendesk events | EventBridge partner bus (or AppFlow for bulk data) |
| Serverless cron job | **EventBridge Scheduler** → Lambda |
| Multi-step workflow with retries and manual approval | **Step Functions** Standard (task token) |
| High-volume short event processing workflows | Step Functions **Express** |
| Partners upload files via SFTP into S3 | **Transfer Family** |
| Move 500 TB with slow internet | **Snowball Edge** |

**Small-business lens:** SQS + Lambda + EventBridge Scheduler + Step Functions gives you a fully serverless backend that costs almost nothing at low volume. Reach for Kinesis only when you truly need ordered real-time streams; Firehose → S3 → Athena is the cheapest analytics pipeline.

---

# Practice Questions — Integration & Streaming

**Q1.** A web tier writes orders directly to a processing tier that sometimes gets overwhelmed and loses orders. What's the most reliable decoupling?
A) SNS topic  B) SQS queue  C) Kinesis Firehose  D) ElastiCache

**Q2.** A bank must process transactions for each account in exact order with no duplicates, while processing different accounts in parallel. What should it use?
A) SQS standard  B) SQS FIFO with message group ID = account ID  C) SNS standard  D) Kinesis Firehose

**Q3.** A new order must trigger fulfillment, invoicing, and analytics independently, and each must reliably get every order even if one is down. What's the design?
A) One SQS queue, three consumers  B) SNS topic fanning out to three SQS queues  C) Three Lambdas polling DynamoDB  D) Firehose

**Q4.** Consumers report processing the same SQS message twice. Processing takes about 90 s. What's the fix?
A) Use long polling  B) Increase the visibility timeout above 90 s  C) Add a DLQ  D) Enable a delay queue

**Q5.** An app makes many empty ReceiveMessage calls, which drives up cost. What's the fix?
A) Short polling  B) Long polling with WaitTimeSeconds = 20  C) FIFO queue  D) Increase retention

**Q6.** Some malformed messages fail repeatedly and block the workers. What's the solution?
A) Increase retention  B) DLQ with a maxReceiveCount redrive policy  C) Visibility timeout 0  D) SNS

**Q7.** Clickstream data must be analyzed in real time by 3 applications, and the data must be replayable for 7 days. Which service?
A) SQS  B) Kinesis Data Streams with 7-day retention  C) Data Firehose  D) SNS

**Q8.** IoT data must land in S3 as Parquet for Athena, with the least operational overhead. Which service?
A) KDS + custom consumer  B) Data Firehose with format conversion  C) SQS + EC2  D) MSK

**Q9.** A Kinesis stream has 5 consumer applications, and each is throttled because they share 2 MB/s per shard. What's the fix?
A) Add SQS  B) Enhanced fan-out  C) Lower retention  D) Use Firehose

**Q10.** A company is migrating an on-prem app that uses RabbitMQ and AMQP, and wants no code changes. Which service?
A) SQS  B) SNS  C) Amazon MQ  D) MSK

**Q11.** Security wants a Lambda function invoked every time any EC2 security group changes in any account in the organization. Which service?
A) SNS  B) EventBridge rule on CloudTrail events, using a cross-account bus  C) SQS  D) Config only

**Q12.** An order workflow calls 5 Lambda functions in sequence, with retries, a branch on payment result, and a manual approval that can take days. Which service?
A) SQS chain  B) Step Functions Standard with a task token  C) Step Functions Express  D) EventBridge Pipes

**Q13.** A Lambda function should run every night at 2 AM. Which service is the most serverless?
A) EC2 cron  B) EventBridge Scheduler  C) SQS delay queue  D) Step Functions Wait state looping

**Q14.** Only orders with "priority = high" should go to the SMS-alert subscriber, while all orders go to the archive queue. What should you use?
A) Two topics  B) An SNS subscription filter policy on the SMS subscription  C) Lambda router  D) SQS FIFO

**Q15.** A KDS stream throws ProvisionedThroughputExceeded even though total throughput is below capacity, and most records share the same partition key. What's the fix?
A) Increase retention  B) Use a higher-cardinality partition key  C) Enhanced fan-out  D) Switch to Firehose

**Q16.** External partners must upload files with SFTP directly into an S3 bucket. Which service?
A) DataSync  B) Transfer Family  C) Storage Gateway  D) Snowcone

## Answers

1. **B.** SQS durably buffers the work.
2. **B.** FIFO preserves order per group, and different groups run in parallel.
3. **B.** Classic fan-out. Each queue holds its own copy.
4. **B.** The visibility timeout must exceed processing time.
5. **B.** Long polling cuts empty responses.
6. **B.** A DLQ isolates poison messages.
7. **B.** Multiple consumers, replay, and retention up to 365 days.
8. **B.** Firehose converts to Parquet with no servers to manage.
9. **B.** Enhanced fan-out gives each consumer a dedicated 2 MB/s per shard.
10. **C.** Amazon MQ supports AMQP for RabbitMQ.
11. **B.** EventBridge plus CloudTrail API events, forwarded across accounts.
12. **B.** Standard workflows run up to 1 year and support callback tokens.
13. **B.** EventBridge Scheduler.
14. **B.** A filter policy on that subscription.
15. **B.** A hot partition key concentrates traffic on one shard.
16. **B.** Transfer Family provides managed SFTP into S3.
