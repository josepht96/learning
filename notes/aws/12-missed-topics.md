# Missed Topics

From the cheat sheet's "Missed topics" tab: things you got wrong or guessed on in practice exams. Re-read this before every practice test.

## Compute

### EC2 instance recovery
Fixes AWS hardware failures (failed system status check). Moves instance to new hardware keeping same instance ID, private IP, Elastic IP, metadata, EBS. No instance store. Failed instance status check (OS problem) → reboot instead. ASG replacement = new ID and IP.

### Spot requests
A spot request is your standing ask for Spot capacity: instance type, AZ, count, max price, valid-until date, and type. **One-time**: fulfilled once, then closes; if interrupted, nothing comes back. **Persistent**: stays open, so after an interruption it reopens and relaunches when capacity returns. Cancelling a request does NOT terminate its running instances; terminate them yourself. To stop a persistent request cleanly: cancel the request first, then terminate the instances (otherwise it just relaunches them). Stop/hibernate on interruption require a persistent request.

## Storage

### FSx for NetApp ONTAP
Managed NetApp storage. Multi-protocol (NFS + SMB + iSCSI), so Linux and Windows share data. Trigger: "migrate on-prem NetApp" or mixed Linux/Windows access. FSx for Windows = SMB + Active Directory only.

### EFS throughput modes: Bursting vs Provisioned (vs Elastic)
**Bursting**: throughput scales with how much data you store (baseline about 50 MiB/s per TiB), with burst credits to go higher for short periods. Small file systems get little baseline and can run out of credits → throttled. **Provisioned**: you set a fixed throughput regardless of storage size and pay for it. Trigger: "small amount of data but needs high, steady throughput" or "burst credits exhausted" → Provisioned. **Elastic** (now the default and AWS's recommendation): scales up and down automatically, pay per throughput used. Trigger: spiky or unpredictable throughput. Separate from performance mode (General Purpose vs Max I/O).

## Databases & caching

### ElastiCache for compute-intensive workloads
Doesn't speed up the computation. It caches results of expensive calculations or queries in memory so repeat requests skip the work (sub-ms reads). Best when the same results are requested over and over.

### Aurora provisioned vs Aurora Serverless v2
Same storage and features underneath (6 copies across 3 AZs, Multi-AZ, read replicas, Global Database, RDS Proxy); only compute differs. **Provisioned**: pick an instance class, fixed capacity, pay per instance-hour busy or idle, Reserved Instances available; best for steady, predictable load. **Serverless v2**: set min/max Aurora Capacity Units (ACUs); scales in seconds without dropping connections, can pause at 0 when idle, pay per ACU-second, no RIs (Database Savings Plans cover it); best for spiky, intermittent or unpredictable load, dev/test, multi-tenant SaaS. A cluster can **mix** both (provisioned writer + Serverless v2 readers). Serverless v1 is retired. Trigger: "unpredictable workload, minimize cost and management" → Serverless v2; "steady load, lowest cost with commitment" → provisioned + RIs.

## Networking

### VPC sharing
Share specific subnets (not the whole VPC) via RAM with accounts in the same Organization. Participants launch their own resources into shared subnets; the owner keeps control of the VPC, route tables, NACLs and gateways. Participants can't see or change each other's resources.

### CloudFront beyond caching
Also accelerates dynamic, uncacheable HTTP(S) content and APIs: TLS terminates at the nearby edge, then traffic rides the AWS backbone with persistent connections to the origin. Security front door: WAF, Shield, geo restriction, signed URLs/cookies, OAC for private S3, field-level encryption. Edge logic: CloudFront Functions / Lambda@Edge (redirects, auth, header rewrites, A/B). Origin failover via origin groups. Supports uploads (POST/PUT) and WebSockets. Can cut data-out cost vs serving directly.

### CloudFront vs Global Accelerator
Both use AWS edge locations + backbone to improve global performance. **CloudFront**: HTTP/HTTPS only, caches content, proxies at layer 7, uses DNS names (IPs change), best for websites, media, APIs. **Global Accelerator**: no caching, layer 4 TCP and UDP, gives 2 static anycast IPs, fast deterministic Regional failover (no DNS TTL wait), endpoint weights/traffic dials, preserves client IP. Triggers → GA: UDP, gaming, IoT, VoIP, non-HTTP, "static IP for allowlisting", "instant failover between Regions". Triggers → CloudFront: cacheable content, HTTP features (WAF rules, signed URLs, edge functions), lowest cost for web delivery.

### Cross-zone load balancing
**On**: each load balancer node spreads traffic evenly across ALL registered targets in all enabled AZs. **Off**: each node only sends to targets in its own AZ, so traffic splits evenly per AZ first (e.g. 2 AZs get 50% each even if one has 2 instances and the other has 8 → uneven load per instance). Defaults: ALB always on (can turn off per target group), no charge. NLB and GWLB off by default; turning on incurs inter-AZ data charges. CLB off by default via API/CLI, on via console, no charge. Trigger: "uneven load across instances when AZs have different instance counts" → enable cross-zone load balancing.

### Edge locations (and other infrastructure types)
AWS points of presence in hundreds of cities, close to users; they cache content and put traffic onto the AWS backbone. You can't run EC2 or databases there. **Regional edge caches** sit between edge locations and the origin. Used by CloudFront, CloudFront Functions/Lambda@Edge, Route 53, Global Accelerator, S3 Transfer Acceleration, edge-optimized API Gateway, WAF/Shield. Don't confuse: **Local Zone** = Region extension in a metro area that runs EC2/EBS for single-digit ms latency; **Wavelength** = compute in 5G carrier networks; **Outposts** = AWS racks in your data center. Trigger: "cache content near global users" → CloudFront/edge; "low-latency compute in a specific city" → Local Zone.

## Security

### SCPs and service-linked roles
SCPs do not affect service-linked roles (AWS-owned roles services use on your behalf), so org restrictions can't break AWS services. SCPs also don't apply to the management account and never grant permissions, only cap them.

### AD: AWS Managed Microsoft AD
A real Microsoft AD running in AWS (Directory Service), managed, Multi-AZ. Supports trusts with on-prem AD, MFA, Group Policy, schema extensions. Trigger: AD-aware apps in AWS (SQL Server, SharePoint), need a trust with on-prem, or AD must keep working if the on-prem link drops.

### AD: AD Connector
A proxy only. Stores nothing in AWS; forwards auth requests to your existing on-prem AD over VPN/Direct Connect. Trigger: use existing on-prem AD users for AWS (console SSO, WorkSpaces) without caching or syncing anything to the cloud. Breaks if the on-prem link is down.

### AD: Simple AD
Cheap, standalone AD-compatible directory (Samba-based), not real Microsoft AD. No trusts with on-prem, limited features. Trigger: small/basic directory, low cost, no on-prem AD involved.

### AD: quick picker + related services
Trust with on-prem or full AD features → Managed Microsoft AD. Just reuse on-prem AD, nothing in the cloud → AD Connector. Small and cheap, no on-prem → Simple AD. Related: FSx for Windows joins to AD; IAM Identity Center can use AD as its identity source; RDS for SQL Server supports Windows Authentication via Managed Microsoft AD.

### CloudFront field-level encryption
CloudFront encrypts specific POST form fields (card number, SSN) **at the edge** with a public key you upload (RSA); only the backend service holding the private key can decrypt. Fields stay encrypted through ALB, web servers, logs and caches. Setup: public key → field-level encryption profile (up to 10 fields) → config → cache behavior. Requires HTTPS. **Misconception:** HTTPS alone doesn't cover this; it protects data in transit but is decrypted at CloudFront/your servers. Not KMS: you manage the key pair. Trigger: "sensitive form data readable only by a specific backend service" → field-level encryption.

## Hybrid & data transfer

### Volume Gateway: stored vs cached
**Stored**: full dataset on-prem, async backups to S3 as EBS snapshots. Trigger: low-latency access to the entire dataset. **Cached**: primary copy in S3, only frequently used data cached on-prem. Trigger: limited on-prem storage, extend capacity into the cloud. (Guessed right, review.)

### S3 File Gateway
Storage Gateway appliance on-prem that exposes NFS/SMB file shares; files are stored as objects in S3, with a local cache for recent data. Ongoing hybrid access, not a one-time move. Trigger: on-prem apps keep using a file share, but data lands in S3 (then lifecycle to cheaper tiers).

### FSx File Gateway
Like File Gateway but in front of FSx for Windows File Server: low-latency local SMB cache of a Windows share in AWS. Trigger: branch offices need fast local access to an FSx for Windows share. (AWS stopped offering it to new customers, but older questions still use it.)

### Tape Gateway
Virtual tape library over iSCSI. Existing backup software (Veeam, NetBackup) writes to virtual tapes stored in S3, archived to Glacier / Deep Archive. Trigger: replace physical tapes without changing backup workflows.

### DataSync
Online data mover: agent on-prem copies from NFS, SMB, HDFS or object storage to S3, EFS or FSx (and back, or between AWS services). Scheduled, incremental, encrypted, verifies data, preserves metadata/permissions, bandwidth throttling. Trigger: migrate or regularly sync large file data over the network, one-time or recurring. It moves data; it doesn't give apps ongoing file access (that's File Gateway).

### Snowball Edge
Physical rugged device AWS ships to you; load data, ship it back, it goes into S3. Storage Optimized (bulk transfer) vs Compute Optimized (edge compute, e.g. remote sites, ships, no connectivity). Trigger: TBs to PBs, slow or no network, transfer would take weeks over the wire. Rule of thumb: if network transfer takes more than about a week, use Snowball.

### Transfer Family
Managed SFTP, FTPS, FTP and AS2 endpoints backed by S3 or EFS. Users keep their existing clients and workflows. Trigger: partners or customers upload/download files via SFTP; replace a self-run SFTP server.

### S3 Transfer Acceleration
Uploads go to the nearest CloudFront edge, then over the AWS backbone to the bucket. Trigger: users far from the bucket's Region uploading over the internet need faster uploads. Combine with multipart upload for big files.

### Data transfer: quick picker
- Apps on-prem need ongoing file access to cloud storage → **File Gateway**
- Replace tapes → **Tape Gateway**
- Block volumes backed by S3 → **Volume Gateway**
- Move or sync files over the network → **DataSync**
- Too much data / too slow a network → **Snowball Edge**
- Partners use SFTP → **Transfer Family**
- Databases → **DMS**
- Whole servers lift-and-shift → **Application Migration Service**
- Faster long-distance uploads to S3 → **Transfer Acceleration**
- Common combo: Snowball for the initial bulk load, then DataSync for ongoing changes.

### Storage Gateway: all gateway types (quick picker)
On-prem appliance gives local apps a familiar protocol with a local cache; data lives in AWS. **S3 File Gateway**: NFS/SMB → objects in S3. **FSx File Gateway**: SMB → FSx for Windows with a local cache (closed to new customers since late 2024). **Volume Gateway**: iSCSI block volumes backed up as EBS snapshots; cached mode = primary data in S3, stored mode = full data on-prem with async backup. **Tape Gateway**: iSCSI virtual tape library for existing backup software; tapes in S3, archived to Glacier/Deep Archive. Hook: files → File Gateway, blocks → Volume Gateway, tapes → Tape Gateway. Not for one-time bulk migration (DataSync or Snowball).

## Integration & messaging

### SQS: moving a standard queue to FIFO
You can't convert an existing standard queue to FIFO. Delete it (or leave it) and create a new FIFO queue; its name must end in .fifo. Producers must send a message group ID (ordering is per group) and either a deduplication ID or turn on content-based deduplication (5-minute dedup window). Throughput: without batching, 300 API calls per second per action (send, receive, delete) = 300 messages/sec; with batching (up to 10 messages per call), 3,000 messages/sec. Trigger: needs ordering + exactly-once processing, and load is at or under 3,000 msg/sec → FIFO with batching. Over that: FIFO high-throughput mode (much higher limits) or keep standard (nearly unlimited throughput, at-least-once, best-effort order).

### Amazon EventBridge
Serverless event bus: **rules** pattern-match events from AWS services, your apps and SaaS partners and route them to targets (Lambda, SQS, SNS, Step Functions, Kinesis, API destinations). Default, custom and partner buses; **Scheduler** for cron/rate; **Pipes** for point-to-point source → filter/enrich → target; archive and replay; cross-account buses. vs SNS: simple high-throughput fan-out with little filtering. Trigger: "react to an AWS event", "run a Lambda on a schedule", "ingest SaaS events" → EventBridge.

### AWS Step Functions
Serverless workflow orchestration: a **state machine** coordinating Lambda, ECS, Batch, Glue, DynamoDB and 200+ services, with built-in retries, Catch, Choice, Parallel, Map, Wait, and human approval via task tokens. **Standard**: up to 1 year, exactly-once, priced per state transition. **Express**: up to 5 minutes, at-least-once, high volume. Trigger: "coordinate multiple Lambdas with retries/error handling", "manual approval step" → Step Functions. EventBridge **routes** events; Step Functions **orchestrates** ordered steps; often an EventBridge rule starts a workflow.

### Amazon Pinpoint
Marketing/engagement messaging: targeted email, SMS, push and voice to user **segments**, with campaigns, journeys, two-way SMS and engagement analytics (opens, clicks). vs SNS (simple fan-out) and SES (just email). Trigger: "personalized marketing messages to segments and track engagement" → Pinpoint. AWS ended support Oct 30, 2026 (SMS/push/voice live on as AWS End User Messaging), but older questions may name it.

## Management & IaC

### CloudFormation: templates
A JSON/YAML file describing the infrastructure you want (infrastructure as code). Sections: Resources (the only required one), Parameters (inputs), Mappings (lookup tables, e.g. AMI per Region), Conditions, Outputs (values to show or export to other stacks), plus Transform for SAM/macros. Stored in S3 when deployed. It's just the blueprint; nothing exists until you create a stack from it.

### CloudFormation: stacks
A stack is the set of real resources created from one template, managed as one unit in one account and Region. Update the template → CloudFormation updates the stack; delete the stack → all its resources are deleted (unless DeletionPolicy: Retain or Snapshot). Change sets preview changes before applying. Failed create/update rolls back automatically. Drift detection finds manual changes. Nested stacks reuse common templates; cross-stack references use exported Outputs + Fn::ImportValue. Stack policies protect resources from updates.

### CloudFormation: StackSets
Deploy the same template as stacks across multiple accounts and Regions in one operation. An admin account manages stack instances in target accounts. With AWS Organizations (service-managed permissions), it can auto-deploy to new accounts added to an OU. Trigger: "deploy a baseline (IAM roles, Config rules, CloudTrail) to every account/Region in the organization" → StackSets.

### CloudFormation: quick picker
Template = blueprint. Stack = one deployed copy in one account/Region. StackSet = many stacks from one template across accounts/Regions. Related: Service Catalog lets users self-serve approved CloudFormation products; Elastic Beanstalk uses CloudFormation under the hood; CDK and SAM generate CloudFormation templates.

### Systems Manager (SSM): overview
Toolbox for managing fleets of servers (EC2 and on-prem/hybrid, Windows and Linux) at scale. Requires the SSM Agent on the instance (preinstalled on Amazon Linux and many AMIs) and an IAM instance profile (AmazonSSMManagedInstanceCore); private instances reach SSM via NAT or VPC endpoints. Once registered, it's a "managed node." Exam trigger: "manage/patch/run commands across many instances without SSH or bastion hosts."

### SSM: Session Manager
Browser or CLI shell into instances with no SSH keys, no open port 22, no bastion host. Access controlled by IAM; sessions can be logged to CloudTrail, S3 and CloudWatch Logs. Trigger: "secure shell access without opening inbound ports or managing keys" → Session Manager. Port forwarding works too.

### SSM: Parameter Store (vs Secrets Manager)
Hierarchical key-value store for config and secrets (/app/prod/db-url). SecureString encrypts with KMS. Standard tier free; versioning; referenced from CloudFormation, Lambda, ECS. No built-in rotation. Secrets Manager: costs per secret but has automatic rotation (native for RDS/Aurora/Redshift/DocumentDB) and cross-Region replication. Trigger: "rotate database credentials automatically" → Secrets Manager; "store config/parameters cheaply" → Parameter Store.

### SSM: Run Command, State Manager, Automation
**Run Command**: run a script/command (SSM document) on many instances at once, by tag, with rate control and output to S3/CloudWatch. No SSH. **State Manager**: keeps instances in a defined state on a schedule (e.g. agent installed, config applied). **Automation**: multi-step runbooks for common ops tasks (patch and rebuild an AMI, restart, remediate); often triggered by EventBridge or AWS Config remediation.

### SSM: Patch Manager, Maintenance Windows, Inventory, OpsCenter
**Patch Manager**: automates OS (and some app) patching using patch baselines and patch groups; reports compliance. **Maintenance Windows**: schedule when patching or other tasks run. **Inventory**: collects installed software, OS and config data from instances. **OpsCenter/Explorer**: central view of operational issues (OpsItems). **Distributor**: package and deploy software. **Fleet Manager**: GUI to view and manage nodes. Trigger: "patch hundreds of instances on a schedule and report compliance" → Patch Manager + Maintenance Windows.

### AWS X-Ray
Distributed tracing: follows a request across services (API Gateway, Lambda, ECS/EC2, DynamoDB, SQS) and builds a **service map** with latency and errors per hop. Instrument with the X-Ray SDK/daemon or OpenTelemetry (ADOT); Lambda and API Gateway have an active-tracing toggle. Terms: traces, segments, subsegments, annotations (indexed) vs metadata (not indexed), sampling rules. vs CloudWatch (metrics/logs) and CloudTrail (who called which API). Trigger: "find which microservice causes latency or errors" → X-Ray.

## Billing & support

### AWS Support plans (to review)
Review what each plan includes: response times, Trusted Advisor checks, TAM access, 24/7 phone/chat. AWS restructured plans in Dec 2025: current commercial lineup is Basic, Business Support+, Enterprise and Unified Operations. Developer, Business (classic) and Enterprise On-Ramp are closed to new sign-ups and end Jan 1, 2027 (still offered in GovCloud). Exam material may still use the old five tiers, so know both. Details in 09-cost-billing.md.

### Data transfer charges: free vs charged
**Free:** data in from the internet; EC2 → S3, DynamoDB, SQS, SNS in the **same Region** (even across AZs); EC2 ↔ EC2 in the same AZ over **private IP**; AWS origin → CloudFront; RDS Multi-AZ standby replication; ALB cross-zone. **Charged:** data out to the internet (first 100 GB/month free); EC2 traffic **between AZs** (~$0.01/GB each way); same AZ over a **public/Elastic IP**; **cross-Region** (S3 CRR, cross-Region replicas); NLB/GWLB cross-zone. **Hidden:** NAT gateway per-GB processing (private EC2 → S3 via NAT costs money; fix = free S3/DynamoDB **gateway endpoint**); interface endpoints charge hourly + per GB. Trigger: "reduce data transfer cost" → same AZ, private IPs, gateway endpoints, CloudFront for egress.

### Reserved Instances / reserved capacity: what's eligible
**Reservations (1 or 3 yr):** EC2 (Standard/Convertible, Regional/zonal); RDS RIs, which **cover Aurora** provisioned instances; DynamoDB reserved capacity (provisioned mode only); ElastiCache and MemoryDB reserved nodes; Redshift reserved nodes; OpenSearch reserved instances. **No RIs:** Lambda, Fargate (use a **Compute Savings Plan**), Aurora Serverless, S3, EBS, EFS (use storage classes). **Savings Plans:** Compute (EC2 + Lambda + Fargate), EC2 Instance (one family, one Region), SageMaker, and **Database** (new Dec 2025, 1 yr only: Aurora, RDS, DynamoDB, ElastiCache, DocumentDB, Neptune, Keyspaces, Timestream, DMS, OpenSearch; Gen 7+ instances, covers serverless). Trigger: "steady usage for 1–3 years" → RIs/Savings Plans; "steady Lambda/Fargate" → Compute Savings Plan; "guaranteed capacity in an AZ, no term" → On-Demand Capacity Reservation.

## Analytics

### Amazon QuickSight
Serverless BI: interactive dashboards and reports for business users. Sources: Athena, Redshift, RDS/Aurora, S3, OpenSearch, on-prem DBs, SaaS. **SPICE** in-memory engine for fast dashboards; ML insights (anomalies, forecasts), natural-language Q&A, embedded dashboards, row/column-level security, pay-per-session readers. Folded into Amazon Quick Suite in 2025 (as Quick Sight), but the exam says QuickSight. Pipeline: S3 → Glue → Athena → QuickSight. vs Athena (SQL, no dashboards), Redshift (warehouse), CloudWatch dashboards (ops metrics). Trigger: "dashboards/BI for business users", "embed analytics in an app" → QuickSight.
