# Keyword → Service Cheat Sheet

SAA questions hide the answer in a few keywords. Learn the trigger words rather than every feature. Read this sheet first and again last.

## How to attack a question

1. Underline the **constraint words**: *least operational overhead*, *most cost-effective*, *highest availability*, *lowest latency*, *without code changes*, *minimal downtime*.
2. Eliminate answers that **break a hard number**, such as Lambda over 15 min, Spread placement over 7 per AZ, or an SQS standard queue where order is required.
3. Among the rest:
    - "Least operational overhead" → pick the **managed or serverless** option.
    - "Cost" → pick **Spot, Savings Plans, S3 tiers, or serverless pay-per-use**.
    - "HA" → pick **Multi-AZ**.
    - "DR" → pick **cross-Region**.

## Compute

| Trigger words | Answer |
|---|---|
| Keep metric at value, simplest scaling | ASG **target tracking** |
| Known time-based spike | **Scheduled** scaling |
| Recurring pattern, long boot, scale ahead | **Predictive** scaling |
| Different response per alarm breach size | **Step** scaling |
| App unhealthy but EC2 checks pass | Enable **ELB health checks** on ASG |
| Run code before terminate / after launch | **Lifecycle hooks** |
| Interruptible, cheapest | **Spot** |
| BYOL per core/socket | **Dedicated Host** |
| Flexible commitment incl. Fargate/Lambda | **Compute Savings Plan** |
| Guarantee capacity, no term | **On-Demand Capacity Reservation** |
| HPC low latency | **Cluster** placement group |
| Critical few instances, isolate failures | **Spread** placement group |
| HDFS/Cassandra/Kafka racks | **Partition** placement group |
| Containers without servers | **Fargate** |
| Kubernetes | **EKS** |
| > 15 min batch jobs | **AWS Batch** / ECS |
| Eliminate Lambda cold starts | **Provisioned concurrency** |
| Lambda exhausting DB connections | **RDS Proxy** |
| No SSH ports / no bastion | **SSM Session Manager** |

## Storage

| Trigger words | Answer |
|---|---|
| Shared Linux file system, multi-AZ | **EFS** |
| Windows SMB share, AD | **FSx for Windows** |
| HPC/ML file system with S3 | **FSx for Lustre** |
| NetApp / multi-protocol | **FSx for NetApp ONTAP** |
| High IOPS block | **io2 Block Express** |
| Cheap general SSD | **gp3** |
| Temporary scratch, highest IOPS | **Instance store** |
| On-prem NFS/SMB backed by S3 | **S3 File Gateway** |
| Replace tape backups | **Tape Gateway** |
| Online transfer/sync on-prem → AWS | **DataSync** |
| TB/PB, slow network | **Snowball Edge** |
| SFTP into S3 | **Transfer Family** |
| Unknown/changing access patterns (S3) | **S3 Intelligent-Tiering** |
| Write once, read many / compliance lock | **S3 Object Lock** / Glacier Vault Lock |
| Faster global uploads to S3 | **S3 Transfer Acceleration** |
| Cross-Region copy of objects | **S3 CRR** (versioning required) |

## Networking

| Trigger words | Answer |
|---|---|
| Private subnet outbound internet | **NAT Gateway** (one per AZ) |
| IPv6 outbound only | **Egress-only IGW** |
| Block an IP | **NACL deny** (or **WAF**) |
| Private S3/DynamoDB access, free | **Gateway endpoint** |
| Private access to other services / from on-prem | **Interface endpoint** (PrivateLink) |
| Expose service to many VPCs, overlapping CIDR | **PrivateLink + NLB** |
| Many VPCs, transitive | **Transit Gateway** |
| Quick encrypted hybrid link | **Site-to-Site VPN** |
| Dedicated consistent bandwidth | **Direct Connect** |
| Encrypt DX | **VPN over DX** / MACsec |
| DX to multiple Regions | **DX Gateway** |
| Path/host routing, HTTP | **ALB** |
| Static IP, TCP/UDP, extreme performance | **NLB** |
| Third-party appliances | **GWLB** |
| Canary % traffic | Route 53 **weighted** |
| Active-passive DR DNS | Route 53 **failover** |
| By country (compliance) | Route 53 **geolocation** |
| Lowest latency Region | Route 53 **latency** |
| Shift traffic with bias | Route 53 **geoproximity** |
| Zone apex to ELB | **Alias record** |
| Hybrid DNS | **Route 53 Resolver** endpoints |
| Cache static content globally | **CloudFront** |
| Private S3 behind CloudFront | **OAC** |
| Static anycast IPs, UDP, fast failover | **Global Accelerator** |
| DDoS protection + response team | **Shield Advanced** |
| SQL injection / XSS / rate-based rules | **WAF** |

## Databases

| Trigger words | Answer |
|---|---|
| Automatic failover relational | **RDS Multi-AZ** |
| Offload reads | **Read replicas** |
| Global relational, RTO < 1 min | **Aurora Global Database** |
| Variable relational load | **Aurora Serverless v2** |
| Key-value, serverless, massive scale | **DynamoDB** |
| Microsecond DynamoDB reads | **DAX** |
| Multi-Region active-active NoSQL | **DynamoDB Global Tables** |
| React to table changes | **DynamoDB Streams → Lambda** |
| Session store / cache / leaderboard | **ElastiCache (Redis/Valkey)** |
| Data warehouse / OLAP | **Redshift** |
| SQL on S3, serverless | **Athena** |
| ETL, Data Catalog | **Glue** |
| Data lake permissions | **Lake Formation** |
| Graph relationships | **Neptune** |
| MongoDB | **DocumentDB** |
| Cassandra | **Keyspaces** |
| Time series | **Timestream** |
| DB migration, minimal downtime | **DMS** (+ **SCT** if engines differ) |
| Rotate DB credentials | **Secrets Manager** |

## Integration & streaming

| Trigger words | Answer |
|---|---|
| Decouple, buffer, async | **SQS** |
| Strict order + no duplicates | **SQS FIFO** |
| Fan-out to many | **SNS → SQS** |
| Route AWS/SaaS events, schedules | **EventBridge** |
| Real-time stream, replay, multiple consumers | **Kinesis Data Streams** |
| Deliver stream to S3/Redshift/OpenSearch | **Data Firehose** |
| Kafka | **MSK** |
| JMS/AMQP/MQTT existing broker | **Amazon MQ** |
| Workflow orchestration | **Step Functions** |
| GraphQL | **AppSync** |
| SaaS → S3 data flows | **AppFlow** |

## Security & management (quick hits)

| Trigger words | Answer |
|---|---|
| Central multi-account governance, SCPs | **Organizations** / **Control Tower** |
| Share resources across accounts (TGW, subnets) | **RAM** |
| Who made this API call | **CloudTrail** |
| Resource config history / compliance rules | **AWS Config** |
| Threat detection from logs | **GuardDuty** |
| Vulnerability scanning EC2/ECR/Lambda | **Inspector** |
| Find PII in S3 | **Macie** |
| Aggregate security findings | **Security Hub** |
| Manage encryption keys | **KMS** (CloudHSM for single-tenant HSM / FIPS 140-2 Level 3 control) |
| TLS certificates | **ACM** |
| User sign-up/sign-in for apps | **Cognito User Pools** |
| Temporary AWS creds for app users | **Cognito Identity Pools** |
| Workforce SSO across accounts | **IAM Identity Center** |
| Cost visibility / alerts | **Cost Explorer** / **Budgets** |
| Right-size recommendations | **Compute Optimizer** |
| Infrastructure as code | **CloudFormation** (StackSets for multi-account/Region) |

## Numbers worth memorizing

- Lambda: **15 min**, **10 GB** memory, **10 GB** /tmp, **1,000** concurrency default.
- SQS: retention **4 days** default (max **14**), visibility **30 s** default (max **12 h**), long poll **20 s**, delay **15 min**, FIFO **300/3,000** msg/s.
- Kinesis shard: **1 MB/s or 1,000 rec/s in**, **2 MB/s out**. Retention **24 h → 365 days**.
- DynamoDB: item **400 KB**, RCU = **4 KB** strong, WCU = **1 KB**.
- RDS backups **1–35 days**. Aurora **6 copies / 3 AZs**, **15 replicas**, failover **< 30 s**.
- VPC: **/16–/28**, **5 reserved IPs** per subnet.
- VPN tunnel **1.25 Gbps**.
- Spread placement **7 per AZ**.
- ASG cooldown default **300 s**. Lifecycle hook default **1 h**.
- S3 object max **5 TB**. Multipart recommended > **100 MB**, required > **5 GB**.
- S3 request rate: **3,500 writes** and **5,500 reads** per second **per prefix**.
- S3 durability **11 nines**; EBS annual failure rate **0.1–0.2%**.
