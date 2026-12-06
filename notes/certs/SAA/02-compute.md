# Compute, Storage for Compute, Containers & Serverless

## 1. EC2 purchasing options (heavily tested)

| Option | Commitment | Discount | Use when |
|---|---|---|---|
| **On-Demand** | None | 0% | Short-term, unpredictable, can't be interrupted |
| **Reserved Instances – Standard** | 1 or 3 yr | Up to ~72% | Steady-state; instance family won't change |
| **Reserved Instances – Convertible** | 1 or 3 yr | Up to ~66% | Steady, but you may need to **change instance family/OS** |
| **Savings Plans – Compute** | $/hr for 1 or 3 yr | Up to ~66% | Flexible across **family, Region, OS, EC2 + Fargate + Lambda** |
| **Savings Plans – EC2 Instance** | $/hr, 1 or 3 yr | Up to ~72% | Locked to a family in one Region (size/OS/AZ flexible) |
| **Spot** | None | Up to ~90% | Fault-tolerant, flexible: batch, CI, big data, stateless web behind ASG. **2-minute interruption notice** |
| **Dedicated Instances** | — | — | Hardware not shared with other customers |
| **Dedicated Hosts** | On-demand or reserved | — | **BYOL** licensing by socket/core (Windows Server, SQL Server, Oracle), compliance needing host visibility |
| **On-Demand Capacity Reservations** | None (pay whether used or not) | 0% (combine with SP/RI for discount) | **Guarantee capacity** in a specific AZ, e.g., for a DR event or a known launch |

- RI payment options: All Upfront > Partial Upfront > No Upfront (bigger upfront = bigger discount).
- **Zonal RIs** reserve capacity; **Regional RIs** don't but offer AZ/size flexibility.
- Spot **Fleet** / EC2 Fleet: mix of Spot + On-Demand across many pools to hit a target capacity.
- Spot **blocks** are discontinued. If an answer needs "uninterrupted for 6 hours", Spot is wrong.

**Exam keywords:** "license per physical core" → Dedicated Host. "Steady 24/7 for 3 years" → Reserved/Savings Plan. "Can be interrupted, cheapest" → Spot. "Must guarantee capacity in AZ during an event, no long-term commitment" → On-Demand Capacity Reservation.

## 2. Instance families (just enough)

- **General purpose (M, T)**: T = burstable with CPU credits (T3 unlimited mode).
- **Compute optimized (C)**: batch, HPC, gaming servers, ML inference, encoding.
- **Memory optimized (R, X, z)**: in-memory DBs, caches, real-time analytics.
- **Storage optimized (I, D, H)**: high random IOPS on local NVMe instance store (I), dense HDD (D).
- **Accelerated (P, G, Inf, Trn)**: GPUs/ML.
- **Graviton (letter "g", e.g., m7g)**: ARM, best price-performance.

## 3. Placement groups

| Type | Layout | Use |
|---|---|---|
| **Cluster** | Packed in one AZ, low-latency 10–100 Gbps network | **HPC**, tightly coupled, lowest latency. Risk: AZ failure takes all |
| **Spread** | Each instance on distinct hardware; **max 7 running instances per AZ** per group | Small number of **critical** instances that must not fail together |
| **Partition** | Groups of instances on separate racks (up to **7 partitions per AZ**), hundreds of instances | **Hadoop/HDFS, Cassandra, Kafka**: rack-aware distributed systems |

## 4. Instance storage options

| | EBS | Instance Store | EFS | FSx |
|---|---|---|---|---|
| Type | Network block | Physically attached block | Managed NFS | Managed file systems |
| Durability | Persists independent of instance; AZ-scoped | **Ephemeral**: lost on stop/terminate/hardware fail | Regional (multi-AZ) or One Zone | Depends on type |
| Share across instances | Only io1/io2 **Multi-Attach** (same AZ, up to 16 Nitro) | No | **Yes**, thousands, across AZs | Yes |
| OS | Any | Any | **Linux only** (POSIX) | Windows (FSx Windows), Linux (Lustre/OpenZFS), multi (ONTAP) |

**EBS volume types:**

- **gp3**: default SSD. 3,000 IOPS / 125 MB/s baseline, scale IOPS and throughput **independently** of size (up to 16,000 IOPS). Cheaper than gp2.
- **gp2**: IOPS tied to size (3 IOPS/GB, burst). Legacy.
- **io2 Block Express / io1**: provisioned IOPS SSD, up to 256,000 IOPS (io2 BE). For **critical databases, sub-ms latency**, Multi-Attach.
- **st1**: throughput HDD for **big sequential** (logs, data warehouses, Kafka). Can't be boot.
- **sc1**: cold HDD, lowest cost, infrequent access. Can't be boot.
- Snapshots are stored in S3 (incremental). Copy across Regions for DR. **Fast Snapshot Restore** removes first-read latency. **Recycle Bin** protects from accidental delete. Snapshot **Archive** tier is 75% cheaper.
- **Encryption**: an unencrypted volume can't be encrypted in place → snapshot → copy with encryption → create volume. Default encryption can be turned on per Region.
- **Data Lifecycle Manager (DLM)** automates EBS snapshots; **AWS Backup** centralizes backups across services/accounts.

**FSx options:**

- **FSx for Windows File Server**: SMB, Active Directory, DFS. "Windows file share" → this.
- **FSx for Lustre**: **HPC/ML** high-performance parallel FS; links to **S3** (lazy load / export).
- **FSx for NetApp ONTAP**: multi-protocol (NFS, SMB, iSCSI), snapshots, compression/dedup; "migrate NetApp on-prem".
- **FSx for OpenZFS**: migrate ZFS workloads, low latency NFS.

**EFS storage classes**: Standard, Infrequent Access, Archive. **Lifecycle policies** move files after N days. Throughput modes: **Elastic** (recommended), Provisioned, Bursting. Performance modes: General Purpose (default), Max I/O (legacy).

## 5. EC2 features that show up in questions

- **User data** runs at first boot (as root). **Instance metadata** at 169.254.169.254; **IMDSv2** requires session token (more secure, enforce it).
- **Hibernate**: saves RAM to encrypted EBS root; fast resume for long-initializing apps. Root must be encrypted EBS.
- **Elastic IP**: static public IPv4; charged (all public IPv4 is now charged hourly). Prefer DNS / load balancers.
- **ENI**: virtual NIC; can move a secondary ENI between instances for failover; bound to AZ.
- **EC2 Instance Connect / Session Manager**: SSH without opening port 22 (Session Manager needs SSM agent + IAM role, no inbound ports, no bastion).
- **Golden AMI**: pre-bake software for faster boot. AMIs are **Regional**; copy to other Regions. **EC2 Image Builder** automates AMI pipelines.
- **EC2 instance recovery** (CloudWatch alarm on system status check → recover): same instance ID, private IP, EIP, metadata.
- **Nitro Enclaves**: isolated processing of highly sensitive data.

## 6. Containers

- **ECR**: private Docker registry (image scanning, lifecycle policies, cross-Region replication).
- **ECS launch types:**
    - **EC2**: you manage the instances (capacity providers can auto scale them).
    - **Fargate**: serverless; no instances to manage. "Run containers without managing servers" → **Fargate**.
- **IAM roles in ECS**: **Task role** = permissions for the app (e.g., read S3). **Task execution role** = pull images from ECR, push logs, read secrets. **EC2 instance profile** = for the ECS agent on EC2 launch type.
- **ECS Service Auto Scaling**: target tracking on CPU/memory/ALB request count (Application Auto Scaling).
- **EKS**: managed Kubernetes; "already using Kubernetes / need portability / open-source tooling" → EKS. Node options: managed node groups, self-managed, Fargate. **Karpenter** / Cluster Autoscaler for nodes.
- **App Runner**: simplest way to run a web app or API from source or container. No infra knowledge.
- **ECS Anywhere / EKS Anywhere**: run on-prem.

## 7. Serverless compute: Lambda

Numbers to memorize:

- Timeout max **15 minutes** (≥15 min jobs → ECS/Fargate, Batch, Step Functions).
- Memory 128 MB – **10,240 MB** (CPU scales with memory).
- `/tmp` ephemeral storage up to **10 GB**.
- Deployment package: 50 MB zipped / 250 MB unzipped; **container image up to 10 GB**.
- Default **1,000 concurrent executions** per Region (soft limit).
- Environment variables 4 KB.

Concepts:

- **Reserved concurrency**: guarantees AND caps concurrency for a function (protects downstream DB; also prevents one function starving others).
- **Provisioned concurrency**: pre-initialized environments → **eliminate cold starts**. Can be auto scaled (Application Auto Scaling, including scheduled).
- **SnapStart** (Java, Python, .NET): reduces cold start via snapshot.
- **Invocation types**: synchronous (API Gateway, ALB), asynchronous (S3, SNS, EventBridge: built-in retries ×2, **DLQ or on-failure destination**), **event source mapping** (polling: SQS, Kinesis, DynamoDB Streams, MSK).
- **Lambda in VPC**: needed to reach private RDS/ElastiCache; gets ENIs (Hyperplane). For internet access from VPC Lambda → NAT Gateway. Use **RDS Proxy** to avoid DB connection exhaustion.
- **Lambda@Edge / CloudFront Functions**: see networking guide.
- **Function URLs**: simple HTTPS endpoint without API Gateway.

## 8. Other compute

- **AWS Batch**: managed batch job scheduling on EC2/Spot/Fargate. "Long-running batch jobs, > 15 min, queue of jobs" → Batch.
- **Elastic Beanstalk**: PaaS for web apps (you give code, it creates ASG/ELB/etc.). Deployment modes: all-at-once, rolling, rolling with additional batch, immutable, traffic splitting, blue/green (swap URLs).
- **Lightsail**: simple VPS bundles; low-cost, simple apps. Rarely the answer on SAA except "least technical experience".
- **Outposts**: AWS racks in your data center. **Local Zones**: AWS compute closer to a metro area (low latency to users). **Wavelength**: in 5G carrier networks (ultra-low latency mobile).
- **VMware Cloud on AWS**: lift VMware workloads.

## 9. High availability patterns for compute

- ASG across **at least 2 AZs** + ALB → survives AZ failure.
- Multi-Region: Route 53 failover/latency routing + replicated data.
- DR strategies (RTO/RPO, cost ascending): **Backup & Restore** (hours) → **Pilot Light** (core DB replicated, servers off) → **Warm Standby** (scaled-down full copy running) → **Multi-Site Active/Active** (near-zero). **AWS Elastic Disaster Recovery (DRS)** = continuous block replication for servers.

## 10. Extra notes (merged from the earlier domain notes)

### Design principles
- **Stateless apps scale horizontally**: keep session data in ElastiCache or DynamoDB, or in signed cookies / JWTs, so any instance can serve any request.
- **Horizontal vs vertical scaling**: scaling out adds instances (ASG + load balancer). Scaling up changes instance size, which **requires stopping an EC2 instance** and is capped by the largest size.
- **Immutable infrastructure**: replace servers instead of patching them in place (new AMI or container image → instance refresh or new deployment). Less configuration drift, easy rollback.
- **Remove single points of failure**: multiple AZs, load balancing, ASG self-healing, managed services with built-in redundancy, health checks with automated failover.
- **Service quotas**: limits are per account per Region. Monitor them in Service Quotas, request increases ahead of launches, and handle throttling with retries plus exponential backoff.

### Performance extras
- **Enhanced networking**: **ENA** (up to 100+ Gbps on modern instances) and **EFA** (OS-bypass for HPC/ML, supports MPI). "Tightly coupled HPC with lowest latency" → cluster placement group + EFA.
- **Graviton** gives roughly 40% better price-performance than comparable x86 for many workloads (web servers, containers, open-source databases).
- **EBS-optimized instances** give EBS dedicated bandwidth (default on current generations). **RAID 0** striping across volumes adds performance but no redundancy.
- EBS throughput ceilings: gp3 up to **1,000 MB/s**, io2 Block Express up to **4,000 MB/s**, st1 **500 MB/s**, sc1 **250 MB/s**. Non-Block-Express io1/io2 tops out around **64,000 IOPS**.
- EBS annual failure rate is about **0.1–0.2%**, which is why you snapshot. A snapshot can be restored into **any AZ in the Region**.
- Lambda: use **AWS Lambda Power Tuning** to find the cheapest memory setting; arm64 (Graviton) functions are about 20% cheaper.

### S3 performance and protection
- Request rates: **3,500 PUT/COPY/POST/DELETE** and **5,500 GET/HEAD** per second **per prefix**. Spread keys across prefixes for more.
- **Multipart upload** (recommended > 100 MB, required > 5 GB), **byte-range fetches** for parallel or partial downloads, **Transfer Acceleration** for long-distance uploads.
- Durability is 11 nines; availability ranges from 99.5% (One Zone-IA) to 99.99% (Standard).
- **Versioning** protects against overwrites and deletes; **MFA Delete** requires MFA to delete versions or suspend versioning (root user only).
- **Object Lock** (WORM; needs versioning): **Compliance mode** (no one, not even root, can delete before the retention date), **Governance mode** (users with a special permission can override), **Legal hold** (no expiry, stays until removed).

### Snow family status
- **Snowball Edge** is the current device: Storage Optimized (~80 TB usable, bulk transfer) and Compute Optimized (edge compute).
- **Snowcone** and **Snowmobile** are discontinued. Older question banks may still use Snowcone for "small, portable, rugged" and Snowmobile for "exabytes".

**Small-business lens:** Graviton + gp3 + Savings Plan (Compute) is the cheap, flexible default. Fargate or Lambda avoids paying for idle servers early on.

---

# Practice Questions — Compute

**Q1.** A company runs a Windows SQL Server licensed per physical core and wants to reuse existing licenses on AWS. Which option?
A) Dedicated Instances  B) Dedicated Hosts  C) Spot  D) Convertible RIs

**Q2.** A workload runs 24/7 for the next 3 years, but the team may move from x86 to Graviton and possibly to Fargate. Best cost option?
A) Standard RIs  B) EC2 Instance Savings Plan  C) Compute Savings Plan  D) Spot

**Q3.** An HPC app needs the lowest possible network latency between nodes. Which placement group?
A) Spread  B) Partition  C) Cluster  D) None

**Q4.** A Cassandra cluster of 60 nodes must minimize correlated hardware failures and be rack-aware. Which placement group?
A) Cluster  B) Spread  C) Partition  D) Dedicated Hosts

**Q5.** Several Linux instances across 3 AZs need a shared POSIX file system that scales automatically. Best choice?
A) EBS Multi-Attach  B) EFS  C) FSx for Windows  D) Instance store

**Q6.** A database on EC2 needs 50,000 sustained IOPS with sub-millisecond latency. Which volume?
A) gp2  B) st1  C) io2 Block Express  D) sc1

**Q7.** An ML training job needs a high-performance file system that reads training data from S3. Which service?
A) EFS  B) FSx for Lustre  C) FSx for Windows  D) S3 Glacier

**Q8.** A Lambda function processes video files and takes up to 40 minutes. What should you do?
A) Increase Lambda timeout to 40 minutes  B) Run it on ECS Fargate or AWS Batch  C) Use provisioned concurrency  D) Increase memory

**Q9.** A Lambda function behind API Gateway has unacceptable cold-start latency for a latency-sensitive API. Fix?
A) Reserved concurrency  B) Provisioned concurrency  C) Increase timeout  D) Put it in a VPC

**Q10.** Hundreds of Lambda invocations are exhausting connections on an RDS MySQL database. Best fix?
A) Bigger RDS instance  B) RDS Proxy  C) Read replicas  D) ElastiCache

**Q11.** An ECS task on Fargate must read objects from an S3 bucket. Where do you grant permission?
A) EC2 instance profile  B) Task execution role  C) Task role  D) S3 ACL

**Q12.** A company needs guaranteed EC2 capacity in a specific AZ for a 2-week event, with no long-term commitment.
A) Zonal Reserved Instances  B) On-Demand Capacity Reservation  C) Spot Fleet  D) Savings Plan

**Q13.** Admins must manage EC2 instances in private subnets with no bastion host and no inbound ports open. Solution?
A) EC2 Instance Connect with port 22 open  B) Systems Manager Session Manager  C) VPN  D) NAT Gateway

**Q14.** Company wants DR with RTO of ~10 minutes and moderate cost: a scaled-down but fully functional copy running in another Region. Strategy?
A) Backup & restore  B) Pilot light  C) Warm standby  D) Multi-site active/active

## Answers

1. **B.** Per-socket/core BYOL needs host-level visibility = Dedicated Host.
2. **C.** Compute Savings Plan spans instance families, architectures, and Fargate/Lambda.
3. **C.** Cluster gives the lowest latency (single AZ).
4. **C.** Partition, because it's rack-aware and scales to hundreds of instances. Spread caps at 7 per AZ.
5. **B.** EFS: multi-AZ, NFS/POSIX, elastic.
6. **C.** Provisioned IOPS SSD for high sustained IOPS.
7. **B.** FSx for Lustre integrates with S3 for HPC/ML.
8. **B.** Lambda's max is 15 minutes.
9. **B.** Provisioned concurrency pre-warms environments.
10. **B.** RDS Proxy pools and shares connections.
11. **C.** The task role gives app permissions. The execution role is for ECR pulls and logs.
12. **B.** Capacity Reservations have no term commitment.
13. **B.** Session Manager needs no inbound ports and no bastion.
14. **C.** Warm standby runs a scaled-down full environment. Pilot light only keeps the core data layer running.
