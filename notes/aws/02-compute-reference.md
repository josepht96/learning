# Compute, Storage & Infrastructure: Service Reference

Companion to **02-compute.md**. That guide teaches the concepts and has practice questions. This doc is the service-by-service lookup, from the cheat sheet's "Compute, storage & infrastructure" tab.

## Virtual servers

### EC2
*Scope: AZ (lives in a subnet)*
- **What:** Resizable virtual servers. You choose the OS, instance type, storage and network.
- **Use when:** "Full control of the OS", lift-and-shift, custom software.
- **Cost:** Per second (Linux) + EBS. See 09-cost-billing.md for pricing models.
- **Gotchas:** You patch the OS (IaaS). Grant AWS access with an IAM role via instance profile, never stored keys. User data runs scripts at first boot.

### EC2 instance families
*Scope: availability varies by AZ*
- **What:** General purpose (M, T), compute optimized (C), memory optimized (R, X), storage optimized (I, D), accelerated (P, G, Inf, Trn).
- **Use when:** "High-performance computing" = C. "In-memory database" = R/X. "ML training" = P/Trn.
- **Cost:** Varies by family and size.
- **Gotchas:** T instances are burstable and run on CPU credits; sustained high CPU drains them.

### Graviton
*Scope: availability varies by region*
- **What:** AWS-designed ARM processors for EC2, Lambda, RDS and more.
- **Use when:** "Best price-performance", sustainability.
- **Cost:** Usually cheaper than equivalent x86.
- **Gotchas:** Software must support ARM (most Linux workloads do).

### Auto Scaling groups
*Scope: Region (spans AZs in a VPC)*
- **What:** Keeps the right number of EC2 instances running and replaces unhealthy ones.
- **Use when:** "Scale with demand", "self-healing".
- **Cost:** Free (pay for instances).
- **Gotchas:** Min/max/desired capacity. Policies: target tracking, step, scheduled, predictive. Uses launch templates. Deep dive in 01-auto-scaling.md.

### Placement groups
*Scope: Cluster = one AZ. Spread, partition = multiple AZs*
- **What:** Control how instances are placed on hardware.
- **Use when:** Cluster = lowest latency (HPC). Spread = critical instances on separate hardware. Partition = Kafka/Hadoop/Cassandra.
- **Cost:** Free.
- **Gotchas:** Cluster is a single AZ. Spread allows max 7 instances per AZ per group.

### EC2 Image Builder / AMIs
*Scope: Region (copy AMIs to other regions)*
- **What:** AMIs are machine images for launching instances; Image Builder automates building and patching them.
- **Use when:** "Golden image", "pre-baked AMI for faster launches".
- **Cost:** Free (pay for build resources and storage).
- **Gotchas:** AMIs are regional; copy them to use in other regions.

## Containers

### ECS
*Scope: Region (tasks spread across AZs)*
- **What:** AWS's own container orchestrator.
- **Use when:** "Run Docker containers on AWS" simply.
- **Cost:** Free (pay for EC2 or Fargate).
- **Gotchas:** Launch types: EC2 (you manage instances) or Fargate (serverless).

### EKS
*Scope: Region (control plane across AZs)*
- **What:** Managed Kubernetes control plane.
- **Use when:** "Kubernetes", "already using K8s", portability.
- **Cost:** Hourly per cluster + compute.
- **Gotchas:** Choose EKS only if you need Kubernetes; ECS is simpler.

### Fargate
*Scope: Region (tasks in chosen subnets)*
- **What:** Serverless compute for containers on ECS or EKS.
- **Use when:** "Containers without managing servers or clusters".
- **Cost:** Per vCPU and GB of memory per second.
- **Gotchas:** No access to the underlying host. Good for long-running services.

### ECR
*Scope: Region (replication available)*
- **What:** Managed container image registry.
- **Use when:** "Store container images".
- **Cost:** Per GB stored + data transfer.
- **Gotchas:** Includes image vulnerability scanning.

## Serverless

### Lambda
*Scope: Region*
- **What:** Runs functions in response to events, with no servers.
- **Use when:** "Run code in response to events", "short tasks", "scale to zero".
- **Cost:** Per request + per ms of duration (generous free tier).
- **Gotchas:** Max 15 minutes per run, up to 10 GB memory. Cold starts; provisioned concurrency fixes them.

### AWS Batch
*Scope: Region*
- **What:** Runs batch jobs and provisions EC2, Spot or Fargate capacity for them.
- **Use when:** "Large-scale batch processing", "thousands of jobs".
- **Cost:** Free (pay for compute).
- **Gotchas:** For long jobs beyond Lambda's 15-minute limit.

## Managed platforms

### Elastic Beanstalk
*Scope: Region*
- **What:** PaaS: upload your code and it provisions EC2, load balancing, scaling and monitoring.
- **Use when:** "Deploy a web app quickly without managing infrastructure".
- **Cost:** Free (pay for underlying resources).
- **Gotchas:** You can still see and modify the resources it creates.

### Lightsail
*Scope: Region (instances in an AZ)*
- **What:** Simple virtual servers, databases and WordPress at a fixed monthly price.
- **Use when:** "Simplest way to launch a website", "predictable monthly price".
- **Cost:** Fixed monthly bundles.
- **Gotchas:** Limited compared with EC2. Good for small, simple apps.

## Global infrastructure

### Region
*Scope: contains 3+ AZs*
- **What:** A geographic area with multiple isolated AZs.
- **Use when:** Choose by compliance/data residency, latency to users, service availability, price.
- **Cost:** Prices vary by region.
- **Gotchas:** Data doesn't leave a region unless you move it.

### Availability Zone
*Scope: within a region*
- **What:** One or more data centers with independent power and networking, linked by low-latency connections.
- **Use when:** "High availability" = deploy across multiple AZs.
- **Cost:** Data transfer between AZs costs extra.
- **Gotchas:** Most regions have at least 3 AZs.

### Edge location
*Scope: global network*
- **What:** Points of presence for CloudFront, Route 53 and Global Accelerator.
- **Use when:** "Cache content close to users", "low-latency DNS".
- **Cost:** Billed through those services.
- **Gotchas:** Far more edge locations than regions. Not for running EC2.

### Local Zone
*Scope: extension of a parent region*
- **What:** An extension of a region in a major city, running EC2 and EBS close to users.
- **Use when:** "Single-digit ms latency for users in a specific city".
- **Cost:** Local Zone pricing.
- **Gotchas:** Not every service is available. Enable it per account.

### Wavelength Zone
*Scope: extension of a parent region (in a carrier network)*
- **What:** AWS compute inside telecom 5G networks.
- **Use when:** "Ultra-low latency for mobile devices", "5G".
- **Cost:** Wavelength pricing.
- **Gotchas:** Traffic from 5G devices stays in the carrier network.

### Outposts
*Scope: extension of a parent region (in your data center)*
- **What:** AWS-managed hardware installed in your own data center.
- **Use when:** "Run AWS services on-premises", data residency, low latency to on-premises systems.
- **Cost:** Multi-year commitment.
- **Gotchas:** AWS installs and maintains it; you provide space, power and network.

## Block storage

### EBS (overview)
*Scope: AZ (attaches to instances in the same AZ)*
- **What:** Network-attached block volumes for EC2 that persist independently of the instance.
- **Use when:** "Persistent storage for an EC2 instance"; boot volumes; databases on EC2.
- **Cost:** Per GB-month provisioned (+ IOPS/throughput on some types).
- **Gotchas:** Locked to one AZ: to move a volume, snapshot it and restore in another AZ. Usually one instance per volume (Multi-Attach only on io1/io2). Encrypt with KMS; the root volume is deleted on termination by default.

### EBS gp3
*Scope: AZ*
- **What:** General purpose SSD. Baseline 3,000 IOPS and 125 MB/s at any size; buy more IOPS or throughput separately.
- **Use when:** Default choice for boot volumes, dev/test and most apps.
- **Cost:** Cheapest SSD option.
- **Gotchas:** Performance is set independently of size, unlike gp2. Usually 20% cheaper than gp2.

### EBS gp2
*Scope: AZ*
- **What:** Older general purpose SSD where IOPS scale with size (3 IOPS per GB); small volumes burst to 3,000.
- **Use when:** Legacy volumes; "IOPS tied to volume size".
- **Cost:** Slightly more than gp3.
- **Gotchas:** To get more IOPS you have to buy a bigger volume. Migrate to gp3.

### EBS io2 Block Express / io1
*Scope: AZ*
- **What:** Provisioned IOPS SSD: the highest performance, sub-millisecond latency, IOPS you specify.
- **Use when:** "Mission-critical database", "sustained high IOPS", "more than 16,000 IOPS".
- **Cost:** Most expensive (pay per GB + per provisioned IOPS).
- **Gotchas:** Only types that support Multi-Attach to several instances in one AZ. io2 adds higher durability than other EBS types.

### EBS st1
*Scope: AZ*
- **What:** Throughput Optimized HDD for large, sequential reads and writes.
- **Use when:** Big data, data warehouses, log processing, Kafka.
- **Cost:** Low cost per GB.
- **Gotchas:** Can't be a boot volume. Poor for small random I/O.

### EBS sc1
*Scope: AZ*
- **What:** Cold HDD: the lowest-cost EBS volume for rarely accessed data.
- **Use when:** "Lowest cost", "infrequently accessed", sequential data.
- **Cost:** Lowest EBS cost.
- **Gotchas:** Can't be a boot volume. Lowest performance.

### Instance store
*Scope: instance (physically attached disk)*
- **What:** Temporary disk physically attached to the host, with very high IOPS.
- **Use when:** Caches, buffers, scratch data, temporary files.
- **Cost:** Included in the instance price.
- **Gotchas:** Data is lost when the instance stops, terminates or the hardware fails. Never for data you need to keep.

### EBS snapshots
*Scope: Region (stored in S3; copy across regions)*
- **What:** Point-in-time, incremental backups of EBS volumes.
- **Use when:** Back up volumes; move a volume to another AZ or region; create AMIs.
- **Cost:** Per GB-month of changed data; archive tier is cheaper.
- **Gotchas:** Copy snapshots to another region for disaster recovery. Recycle Bin protects against accidental deletion. Fast Snapshot Restore removes first-read latency.

## Object storage

### S3 (overview)
*Scope: Region (bucket names are global)*
- **What:** Object storage for any amount of data; objects up to 5 TB; designed for 99.999999999% durability.
- **Use when:** Static files, backups, data lakes, static websites.
- **Cost:** Per GB-month by storage class + requests + data out.
- **Gotchas:** Strongly consistent reads after writes. Versioning, lifecycle rules, replication (cross-region or same-region), Object Lock (WORM), presigned URLs, Block Public Access.

### S3 Standard
*Scope: Region (3+ AZs)*
- **What:** Default class for frequently accessed data.
- **Use when:** Active data, websites, content distribution.
- **Cost:** Highest storage price of the multi-AZ classes; no retrieval fee.
- **Gotchas:** No minimum storage duration.

### S3 Intelligent-Tiering
*Scope: Region (3+ AZs)*
- **What:** Automatically moves objects between access tiers based on use.
- **Use when:** "Unknown or changing access patterns".
- **Cost:** Small monitoring fee per object; no retrieval fees.
- **Gotchas:** Best default when you can't predict access. Optional archive tiers for very cold data.

### S3 Standard-IA
*Scope: Region (3+ AZs)*
- **What:** Infrequent Access: for data read rarely but needed quickly.
- **Use when:** "Accessed monthly but needs millisecond access"; backups.
- **Cost:** Lower storage price + per-GB retrieval fee.
- **Gotchas:** 30-day minimum storage charge; objects under 128 KB billed as 128 KB.

### S3 One Zone-IA
*Scope: AZ (single zone)*
- **What:** Like Standard-IA but stored in one AZ, for less.
- **Use when:** "Re-creatable data", secondary backup copies.
- **Cost:** Cheaper than Standard-IA + retrieval fee.
- **Gotchas:** Data is lost if that AZ is destroyed. 30-day minimum.

### S3 Express One Zone
*Scope: AZ (single zone)*
- **What:** Highest-performance S3 class with single-digit millisecond latency.
- **Use when:** "Lowest latency S3" for ML training and analytics.
- **Cost:** Higher storage price, cheaper requests.
- **Gotchas:** Uses directory buckets in one AZ. Put compute in the same AZ.

### S3 Glacier Instant Retrieval
*Scope: Region (3+ AZs)*
- **What:** Archive storage with millisecond retrieval.
- **Use when:** "Accessed about once a quarter but needs immediate access" (medical images, news archives).
- **Cost:** Very low storage price + higher retrieval fee.
- **Gotchas:** 90-day minimum storage charge.

### S3 Glacier Flexible Retrieval
*Scope: Region (3+ AZs)*
- **What:** Archive storage with retrieval in minutes to hours: expedited 1-5 min, standard 3-5 hours, bulk 5-12 hours.
- **Use when:** Backups and archives where hours of waiting is fine.
- **Cost:** Lower storage price; retrieval cost depends on speed.
- **Gotchas:** 90-day minimum storage charge. Free bulk retrievals.

### S3 Glacier Deep Archive
*Scope: Region (3+ AZs)*
- **What:** The cheapest storage in AWS, for data kept for years and rarely read.
- **Use when:** "Retain 7-10 years for compliance", "lowest cost".
- **Cost:** Lowest storage price.
- **Gotchas:** Retrieval within 12 hours (standard) or 48 hours (bulk). 180-day minimum storage charge.

## File storage

### EFS
*Scope: Region (multi-AZ) or One Zone*
- **What:** Managed NFS file system for Linux that grows and shrinks automatically.
- **Use when:** "Shared file system for many Linux instances across AZs".
- **Cost:** Per GB-month used; IA and Archive classes cheaper.
- **Gotchas:** Linux/NFS only, not Windows. Mount targets in each AZ. Lifecycle policies move cold files to cheaper classes.

### FSx for Windows File Server
*Scope: AZ or multi-AZ*
- **What:** Managed Windows file shares over SMB, integrated with Active Directory.
- **Use when:** "Windows applications need shared storage", SMB, NTFS, AD.
- **Cost:** Per GB-month + throughput.
- **Gotchas:** The Windows answer when EFS doesn't fit.

### FSx for Lustre
*Scope: AZ*
- **What:** High-performance parallel file system with sub-millisecond latency.
- **Use when:** HPC, ML training, video rendering, "process S3 data at high speed".
- **Cost:** Per GB-month by deployment type.
- **Gotchas:** Can link to an S3 bucket, presenting objects as files. Scratch (temporary) vs persistent options.

### FSx for NetApp ONTAP
*Scope: AZ or multi-AZ*
- **What:** Managed NetApp storage with NFS, SMB and iSCSI.
- **Use when:** "Migrate existing NetApp/NAS", multi-protocol access.
- **Cost:** Per GB-month + throughput.
- **Gotchas:** Keeps NetApp features like snapshots, cloning and replication.

### FSx for OpenZFS
*Scope: AZ or multi-AZ*
- **What:** Managed ZFS file system over NFS.
- **Use when:** "Migrate ZFS or Linux file servers".
- **Cost:** Per GB-month + throughput.
- **Gotchas:** Low latency; supports snapshots and clones.

## Hybrid & transfer

### Storage Gateway
*Scope: Region (gateway runs on-premises)*
- **What:** Connects on-premises apps to AWS storage. S3 File Gateway: NFS/SMB shares backed by S3. Volume Gateway: iSCSI volumes backed up to AWS. Tape Gateway: virtual tapes in S3 and Glacier.
- **Use when:** "On-premises apps need access to cloud storage"; replacing physical tape backups.
- **Cost:** Per GB stored + requests.
- **Gotchas:** Keeps a local cache for low latency. Tape Gateway works with existing backup software.

### DataSync
*Scope: Region (agent runs on-premises)*
- **What:** Automated online transfer between on-premises storage (NFS, SMB, HDFS) or other clouds and S3, EFS or FSx.
- **Use when:** "Migrate or sync large amounts of file data on a schedule".
- **Cost:** Per GB transferred.
- **Gotchas:** Verifies data integrity and handles retries. Online, so it needs network bandwidth.

### Snowball Edge
*Scope: shipped device (imports to a region)*
- **What:** Physical device AWS ships to you for offline data transfer, with optional edge compute.
- **Use when:** "Tens of TB to PB over a slow network", disconnected or remote sites.
- **Cost:** Per device job + shipping.
- **Gotchas:** Use when network transfer would take weeks. Check current device availability.

### Transfer Family
*Scope: Region*
- **What:** Managed SFTP, FTPS and FTP servers that store files in S3 or EFS.
- **Use when:** "Partners upload files via SFTP".
- **Cost:** Per hour endpoint is enabled + per GB.
- **Gotchas:** Keeps existing file-transfer workflows without running servers.

## Backup

### AWS Backup
*Scope: Region (cross-region and cross-account copies)*
- **What:** Central backup policies for EBS, EC2, RDS, Aurora, DynamoDB, EFS, FSx, S3 and more.
- **Use when:** "Centralize and automate backups across services and accounts".
- **Cost:** Per GB of backup storage + restores.
- **Gotchas:** Backup plans set schedules and retention. Vault Lock makes backups immutable (WORM).
