# AWS notes updates — Dec 9, 2026

Instructions for Claude Code: apply each section below to the named file in `notes/aws/` of the `josepht96/learning` repo. Insert entries under the named section heading (append at the end of that section unless told to replace). Match the surrounding formatting. Commit to `main` with a message like "Add Dec 9 missed topics and cheat sheet gap fills". Route 53 Resolver is already covered in `03-networking.md`, so no change there.

---

## FILE: notes/certs/SAA/12-missed-topics.md

### → under `## Databases & caching`

### Aurora provisioned vs Aurora Serverless v2
Same storage and features underneath (6 copies across 3 AZs, Multi-AZ, read replicas, Global Database, RDS Proxy); only compute differs. **Provisioned**: pick an instance class, fixed capacity, pay per instance-hour busy or idle, Reserved Instances available; best for steady, predictable load. **Serverless v2**: set min/max Aurora Capacity Units (ACUs); scales in seconds without dropping connections, can pause at 0 when idle, pay per ACU-second, no RIs (Database Savings Plans cover it); best for spiky, intermittent or unpredictable load, dev/test, multi-tenant SaaS. A cluster can **mix** both (provisioned writer + Serverless v2 readers). Serverless v1 is retired. Trigger: "unpredictable workload, minimize cost and management" → Serverless v2; "steady load, lowest cost with commitment" → provisioned + RIs.

### → under `## Networking`

### Edge locations (and other infrastructure types)
AWS points of presence in hundreds of cities, close to users; they cache content and put traffic onto the AWS backbone. You can't run EC2 or databases there. **Regional edge caches** sit between edge locations and the origin. Used by CloudFront, CloudFront Functions/Lambda@Edge, Route 53, Global Accelerator, S3 Transfer Acceleration, edge-optimized API Gateway, WAF/Shield. Don't confuse: **Local Zone** = Region extension in a metro area that runs EC2/EBS for single-digit ms latency; **Wavelength** = compute in 5G carrier networks; **Outposts** = AWS racks in your data center. Trigger: "cache content near global users" → CloudFront/edge; "low-latency compute in a specific city" → Local Zone.

### → under `## Security`

### CloudFront field-level encryption
CloudFront encrypts specific POST form fields (card number, SSN) **at the edge** with a public key you upload (RSA); only the backend service holding the private key can decrypt. Fields stay encrypted through ALB, web servers, logs and caches. Setup: public key → field-level encryption profile (up to 10 fields) → config → cache behavior. Requires HTTPS. **Misconception:** HTTPS alone doesn't cover this; it protects data in transit but is decrypted at CloudFront/your servers. Not KMS: you manage the key pair. Trigger: "sensitive form data readable only by a specific backend service" → field-level encryption.

### → under `## Hybrid & data transfer`

### Storage Gateway: all gateway types (quick picker)
On-prem appliance gives local apps a familiar protocol with a local cache; data lives in AWS. **S3 File Gateway**: NFS/SMB → objects in S3. **FSx File Gateway**: SMB → FSx for Windows with a local cache (closed to new customers since late 2024). **Volume Gateway**: iSCSI block volumes backed up as EBS snapshots; cached mode = primary data in S3, stored mode = full data on-prem with async backup. **Tape Gateway**: iSCSI virtual tape library for existing backup software; tapes in S3, archived to Glacier/Deep Archive. Hook: files → File Gateway, blocks → Volume Gateway, tapes → Tape Gateway. Not for one-time bulk migration (DataSync or Snowball).

### → under `## Integration & messaging`

### Amazon EventBridge
Serverless event bus: **rules** pattern-match events from AWS services, your apps and SaaS partners and route them to targets (Lambda, SQS, SNS, Step Functions, Kinesis, API destinations). Default, custom and partner buses; **Scheduler** for cron/rate; **Pipes** for point-to-point source → filter/enrich → target; archive and replay; cross-account buses. vs SNS: simple high-throughput fan-out with little filtering. Trigger: "react to an AWS event", "run a Lambda on a schedule", "ingest SaaS events" → EventBridge.

### AWS Step Functions
Serverless workflow orchestration: a **state machine** coordinating Lambda, ECS, Batch, Glue, DynamoDB and 200+ services, with built-in retries, Catch, Choice, Parallel, Map, Wait, and human approval via task tokens. **Standard**: up to 1 year, exactly-once, priced per state transition. **Express**: up to 5 minutes, at-least-once, high volume. Trigger: "coordinate multiple Lambdas with retries/error handling", "manual approval step" → Step Functions. EventBridge **routes** events; Step Functions **orchestrates** ordered steps; often an EventBridge rule starts a workflow.

### Amazon Pinpoint
Marketing/engagement messaging: targeted email, SMS, push and voice to user **segments**, with campaigns, journeys, two-way SMS and engagement analytics (opens, clicks). vs SNS (simple fan-out) and SES (just email). Trigger: "personalized marketing messages to segments and track engagement" → Pinpoint. AWS ended support Oct 30, 2026 (SMS/push/voice live on as AWS End User Messaging), but older questions may name it.

### → under `## Management & IaC`

### AWS X-Ray
Distributed tracing: follows a request across services (API Gateway, Lambda, ECS/EC2, DynamoDB, SQS) and builds a **service map** with latency and errors per hop. Instrument with the X-Ray SDK/daemon or OpenTelemetry (ADOT); Lambda and API Gateway have an active-tracing toggle. Terms: traces, segments, subsegments, annotations (indexed) vs metadata (not indexed), sampling rules. vs CloudWatch (metrics/logs) and CloudTrail (who called which API). Trigger: "find which microservice causes latency or errors" → X-Ray.

### → NEW section at end of file: `## Billing & support`

### AWS Support plans (to review)
Review what each plan includes: response times, Trusted Advisor checks, TAM access, 24/7 phone/chat. AWS restructured plans in Dec 2025: current commercial lineup is Basic, Business Support+, Enterprise and Unified Operations. Developer, Business (classic) and Enterprise On-Ramp are closed to new sign-ups and end Jan 1, 2027 (still offered in GovCloud). Exam material may still use the old five tiers, so know both. Details in 09-cost-billing.md.

### Data transfer charges: free vs charged
**Free:** data in from the internet; EC2 → S3, DynamoDB, SQS, SNS in the **same Region** (even across AZs); EC2 ↔ EC2 in the same AZ over **private IP**; AWS origin → CloudFront; RDS Multi-AZ standby replication; ALB cross-zone. **Charged:** data out to the internet (first 100 GB/month free); EC2 traffic **between AZs** (~$0.01/GB each way); same AZ over a **public/Elastic IP**; **cross-Region** (S3 CRR, cross-Region replicas); NLB/GWLB cross-zone. **Hidden:** NAT gateway per-GB processing (private EC2 → S3 via NAT costs money; fix = free S3/DynamoDB **gateway endpoint**); interface endpoints charge hourly + per GB. Trigger: "reduce data transfer cost" → same AZ, private IPs, gateway endpoints, CloudFront for egress.

### Reserved Instances / reserved capacity: what's eligible
**Reservations (1 or 3 yr):** EC2 (Standard/Convertible, Regional/zonal); RDS RIs, which **cover Aurora** provisioned instances; DynamoDB reserved capacity (provisioned mode only); ElastiCache and MemoryDB reserved nodes; Redshift reserved nodes; OpenSearch reserved instances. **No RIs:** Lambda, Fargate (use a **Compute Savings Plan**), Aurora Serverless, S3, EBS, EFS (use storage classes). **Savings Plans:** Compute (EC2 + Lambda + Fargate), EC2 Instance (one family, one Region), SageMaker, and **Database** (new Dec 2025, 1 yr only: Aurora, RDS, DynamoDB, ElastiCache, DocumentDB, Neptune, Keyspaces, Timestream, DMS, OpenSearch; Gen 7+ instances, covers serverless). Trigger: "steady usage for 1–3 years" → RIs/Savings Plans; "steady Lambda/Fargate" → Compute Savings Plan; "guaranteed capacity in an AZ, no term" → On-Demand Capacity Reservation.

### → NEW section at end of file: `## Analytics`

### Amazon QuickSight
Serverless BI: interactive dashboards and reports for business users. Sources: Athena, Redshift, RDS/Aurora, S3, OpenSearch, on-prem DBs, SaaS. **SPICE** in-memory engine for fast dashboards; ML insights (anomalies, forecasts), natural-language Q&A, embedded dashboards, row/column-level security, pay-per-session readers. Folded into Amazon Quick Suite in 2025 (as Quick Sight), but the exam says QuickSight. Pipeline: S3 → Glue → Athena → QuickSight. vs Athena (SQL, no dashboards), Redshift (warehouse), CloudWatch dashboards (ops metrics). Trigger: "dashboards/BI for business users", "embed analytics in an app" → QuickSight.

---

## FILE: notes/certs/SAA/09-cost-billing.md

### → REPLACE the `- **Gotchas:**` line under `### AWS Support plans` with:

- **Gotchas:** Lineup changed Dec 2025: Basic, Business Support+, Enterprise, Unified Operations. Developer, Business (classic) and Enterprise On-Ramp end Jan 1, 2027 (they stay in GovCloud). Exam questions may still use the old five tiers: designated TAM and Concierge billing team = Enterprise; pooled TAM = Enterprise On-Ramp; full Trusted Advisor + 24/7 phone/chat = Business and up; Basic = billing/account help only.

### → add at end of `## Account & billing` (before the `---` above "Deeper notes")

### AWS Marketplace
*Scope: Account (Private Marketplace can be set org-wide)*
- **What:** Digital catalog to find, buy and deploy third-party software, data and services (AMIs, SaaS, containers, ML models), billed on your AWS bill.
- **Use when:** "Buy third-party software preconfigured to run on AWS", "consolidate vendor billing on the AWS invoice".
- **Cost:** Vendor's price (hourly, annual or subscription).
- **Gotchas:** Private Marketplace lets admins restrict what users can buy. Not the same as the RI Marketplace, where you sell unused Standard RIs.

### AWS help resources (re:Post, Knowledge Center, Partner Network, Professional Services, Trust & Safety)
*Scope: Global*
- **What:** re:Post: community Q&A with AWS experts. Knowledge Center: AWS-written answers to common questions. AWS Partner Network (APN): consulting and technology partners. Professional Services: AWS's own consultants. Trust & Safety team: report abuse (spam, DDoS, phishing) coming from AWS resources.
- **Use when:** "Find a partner to help migrate" = APN. "Report suspected abuse from AWS IP addresses" = Trust & Safety. "Community Q&A" = re:Post. "Official answers to common questions" = Knowledge Center.
- **Cost:** Mostly free; partners and Professional Services are paid.
- **Gotchas:** Mostly a Cloud Practitioner topic. TAMs and the Concierge team come with Enterprise-tier support, not these.

---

## FILE: notes/certs/SAA/06-security.md

### → add at end of `## Identity & access`

### IAM Access Analyzer
*Scope: Region (account or organization as the zone of trust)*
- **What:** Finds resources shared outside your account or organization (S3 buckets, KMS keys, IAM roles, Lambda, SQS), finds unused access, validates policies, and can generate least-privilege policies from CloudTrail activity.
- **Use when:** "Identify resources shared with an external entity", "generate a least-privilege policy from actual usage", "find unused permissions".
- **Cost:** External access findings free; unused access analysis paid.
- **Gotchas:** Different from the IAM credential report (lists users and credential status) and Access Advisor (when services were last accessed).

### → add at end of `## Logging & audit`

### Amazon Security Lake
*Scope: Organization, multi-Region*
- **What:** Centralizes security logs (CloudTrail, VPC Flow Logs, Route 53, Security Hub findings, third-party sources) into a data lake in your account using the open OCSF format.
- **Use when:** "Centralize security data from AWS and third-party sources in a standard format for analysis".
- **Cost:** Per GB ingested and normalized + S3 storage.
- **Gotchas:** Security Hub = findings and posture checks; Security Lake = raw log storage.

---

## FILE: notes/certs/SAA/07-management-monitoring.md

### → add at end of `## Monitoring`

### Managed Grafana / Managed Service for Prometheus
*Scope: Region*
- **What:** Managed open-source monitoring. Prometheus collects and queries container metrics; Grafana builds dashboards across many data sources.
- **Use when:** "Monitor EKS/containers with Prometheus without running servers", "Grafana dashboards".
- **Cost:** Prometheus per metric ingested/stored; Grafana per user.
- **Gotchas:** If the question doesn't require open-source tools, CloudWatch is usually the answer.

### → add at end of `## Operations`

### Access methods: Console, CLI, SDKs, CloudShell
*Scope: Account*
- **What:** Console: web UI. CLI: command-line scripting. SDKs: call AWS APIs from application code. CloudShell: browser-based shell, already authenticated, with the CLI installed. All use the same APIs underneath.
- **Use when:** "Automate tasks with scripts" = CLI. "From application code" = SDK. "No local setup or credentials to configure" = CloudShell.
- **Cost:** Free.
- **Gotchas:** Programmatic access uses access keys or, better, temporary credentials via roles or IAM Identity Center. Console uses a password + MFA.

### → add at end of `## Governance`

### Service Quotas
*Scope: Account, per Region*
- **What:** View and request increases for per-account, per-Region service limits from one place; set CloudWatch alarms when usage nears a quota.
- **Use when:** "Hitting a limit on EC2 instances or Lambda concurrency", "request a quota increase".
- **Cost:** Free.
- **Gotchas:** Some quotas are hard limits that can't be raised. Quota request templates in Organizations apply increases to new accounts automatically.

### Well-Architected Tool
*Scope: Account*
- **What:** Console tool that reviews a workload against the six Well-Architected pillars and tracks an improvement plan.
- **Use when:** "Review an architecture against AWS best practices".
- **Cost:** Free.
- **Gotchas:** Gives questions and recommendations; it doesn't change resources. Lenses add domain-specific checks (serverless, SaaS).

---

## FILE: notes/certs/SAA/11-ml-other-services.md

### → add these rows at the end of the table under `## Machine learning (pre-trained unless noted)`

| **Forecast** | Time-series forecasting (demand, inventory, staffing) from historical data | "Predict future product demand from historical sales" | Closed to new customers since 2024 (SageMaker Canvas is the successor); older questions may still name it |
| **Fraud Detector** | Managed ML to detect online fraud (fake sign-ups, payment fraud) | "Identify potentially fraudulent online activity" | Not GuardDuty (threats to your AWS account) or Macie (sensitive data in S3) |
| **Amazon Q** | Generative AI assistant: Q Business answers from company data; Q Developer helps with code and the console | "Gen AI assistant over internal documents" = Q Business; "AI coding help" = Q Developer | Bedrock = build your own gen AI apps; Q = ready-made assistant |

### → add these rows at the end of the table under `## IoT & other`

| **Kinesis Video Streams** | Ingests, stores and processes video streams from cameras and devices | "Stream video from security cameras for analysis" (often with Rekognition Video) | Kinesis Data Streams is for data records, not video |
| **MediaConvert** (and Elastic Transcoder) | File-based video transcoding into formats and resolutions for different devices | "Convert uploaded videos into multiple formats" | Elastic Transcoder is the older service, retired in favor of MediaConvert; old questions may still name it |

---

## FILE: notes/certs/SAA/04-databases.md

### → REPLACE the bullet `- **Aurora I/O-Optimized**: predictable pricing for I/O-heavy workloads.` in the Aurora section with:

- **Storage configurations** (chosen per cluster; same storage, different billing): **Aurora Standard** = lower instance and storage price, pay per I/O request; best for low-to-moderate I/O. **Aurora I/O-Optimized** = no I/O charges, higher instance and storage price; predictable bills, usually cheaper once I/O is more than ~25% of Aurora spend (AWS cites up to 40% savings). Works with provisioned and Serverless v2. Switch Standard → I/O-Optimized once every 30 days; back to Standard anytime. "I/O-heavy or unpredictable I/O costs" → I/O-Optimized; "low I/O, minimize cost" → Standard.