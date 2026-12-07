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

## Networking

### VPC sharing
Share specific subnets (not the whole VPC) via RAM with accounts in the same Organization. Participants launch their own resources into shared subnets; the owner keeps control of the VPC, route tables, NACLs and gateways. Participants can't see or change each other's resources.

### CloudFront beyond caching
Also accelerates dynamic, uncacheable HTTP(S) content and APIs: TLS terminates at the nearby edge, then traffic rides the AWS backbone with persistent connections to the origin. Security front door: WAF, Shield, geo restriction, signed URLs/cookies, OAC for private S3, field-level encryption. Edge logic: CloudFront Functions / Lambda@Edge (redirects, auth, header rewrites, A/B). Origin failover via origin groups. Supports uploads (POST/PUT) and WebSockets. Can cut data-out cost vs serving directly.

### CloudFront vs Global Accelerator
Both use AWS edge locations + backbone to improve global performance. **CloudFront**: HTTP/HTTPS only, caches content, proxies at layer 7, uses DNS names (IPs change), best for websites, media, APIs. **Global Accelerator**: no caching, layer 4 TCP and UDP, gives 2 static anycast IPs, fast deterministic Regional failover (no DNS TTL wait), endpoint weights/traffic dials, preserves client IP. Triggers → GA: UDP, gaming, IoT, VoIP, non-HTTP, "static IP for allowlisting", "instant failover between Regions". Triggers → CloudFront: cacheable content, HTTP features (WAF rules, signed URLs, edge functions), lowest cost for web delivery.

### Cross-zone load balancing
**On**: each load balancer node spreads traffic evenly across ALL registered targets in all enabled AZs. **Off**: each node only sends to targets in its own AZ, so traffic splits evenly per AZ first (e.g. 2 AZs get 50% each even if one has 2 instances and the other has 8 → uneven load per instance). Defaults: ALB always on (can turn off per target group), no charge. NLB and GWLB off by default; turning on incurs inter-AZ data charges. CLB off by default via API/CLI, on via console, no charge. Trigger: "uneven load across instances when AZs have different instance counts" → enable cross-zone load balancing.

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

## Integration & messaging

### SQS: moving a standard queue to FIFO
You can't convert an existing standard queue to FIFO. Delete it (or leave it) and create a new FIFO queue; its name must end in .fifo. Producers must send a message group ID (ordering is per group) and either a deduplication ID or turn on content-based deduplication (5-minute dedup window). Throughput: without batching, 300 API calls per second per action (send, receive, delete) = 300 messages/sec; with batching (up to 10 messages per call), 3,000 messages/sec. Trigger: needs ordering + exactly-once processing, and load is at or under 3,000 msg/sec → FIFO with batching. Over that: FIFO high-throughput mode (much higher limits) or keep standard (nearly unlimited throughput, at-least-once, best-effort order).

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
