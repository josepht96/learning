# SAA-C03 Exam Domains → Where to Study

The official task statements for each domain, kept from the original domain notes, with a pointer to the docs that cover each one. Use this to study by exam weight; use README.md to study by topic.

## Domain 1: Design Secure Architectures (30%)

### Task Statement 1.1: Design secure access to AWS resources

**Covered in:** 06-security.md (IAM, Identity Center, Organizations/SCPs, STS, federation, resource policies), 12-missed-topics.md (SCPs, AD options), 10-cloud-concepts.md (shared responsibility)

**Knowledge of:**

- Access controls and management across multiple accounts
- AWS federated access and identity services (IAM, IAM Identity Center)
- AWS global infrastructure (Availability Zones, Regions)
- AWS security best practices (principle of least privilege)
- The AWS shared responsibility model

**Skills in:**

- Applying AWS security best practices to IAM users and root users (MFA)
- Designing a flexible authorization model that includes IAM users, groups, roles, and policies
- Designing a role-based access control strategy (AWS STS, role switching, cross-account access)
- Designing a security strategy for multiple AWS accounts (AWS Control Tower, SCPs)
- Determining the appropriate use of resource policies for AWS services

### Task Statement 1.2: Design secure workloads and applications

**Covered in:** 03-networking.md §1–3, 8 + 03-networking-reference.md (SGs, NACLs, endpoints, WAF, Shield, VPN, Direct Connect), 06-security.md (Cognito, GuardDuty, Macie, Secrets Manager)

**Knowledge of:**

- Application configuration and credentials security
- AWS service endpoints
- Control ports, protocols, and network traffic on AWS
- Secure application access
- Security services with appropriate use cases (Amazon Cognito, GuardDuty, Macie)
- Threat vectors external to AWS (DDoS, SQL injection)

**Skills in:**

- Designing VPC architectures with security components (security groups, route tables, NACLs, NAT gateways)
- Determining network segmentation strategies (public/private subnets)
- Integrating AWS services to secure applications (AWS Shield, WAF, IAM Identity Center, Secrets Manager)
- Securing external network connections to and from AWS Cloud (VPN, Direct Connect)

### Task Statement 1.3: Determine appropriate data security controls

**Covered in:** 06-security.md (KMS, encryption by service, ACM, data classification), 02-compute.md §10 (S3 versioning, MFA Delete, Object Lock), 04-databases.md §1 (RDS encryption, backups), 08-migration-dr.md, 02-compute-reference.md (AWS Backup)

**Knowledge of:**

- Data access and governance
- Data recovery
- Data retention and classification
- Encryption and appropriate key management

**Skills in:**

- Aligning AWS technologies to meet compliance requirements
- Encrypting data at rest (AWS KMS)
- Encrypting data in transit (AWS Certificate Manager using TLS)
- Implementing access policies for encryption keys
- Implementing data backups and replications
- Implementing policies for data access, lifecycle, and protection
- Rotating encryption keys and renewing certificates

---

## Domain 2: Design Resilient Architectures (26%)

### Task Statement 2.1: Design scalable and loosely coupled architectures

**Covered in:** 05-integration-streaming.md (SQS, SNS, EventBridge, Step Functions), 01-auto-scaling.md, 03-networking.md §4, 6–7 (ELB, CloudFront, API Gateway), 02-compute.md §6–7, 10 (containers, Lambda, stateless design), 04-databases.md §4 (caching)

**Knowledge of:**

- API creation and management (Amazon API Gateway)
- AWS managed services with appropriate use cases
- Caching strategies
- Design principles for microservices
- Event-driven architectures
- Horizontal scaling and vertical scaling
- Stateless vs. stateful applications
- Appropriate use of edge accelerators (CloudFront)
- Load balancing concepts
- Multi-tier architectures
- Queuing and messaging

**Skills in:**

- Designing event-driven, microservices, and multi-tier architectures
- Determining scaling strategies for components
- Determining AWS services for loose coupling
- Determining when to use read replicas
- Determining when to use containers vs. serverless

### Task Statement 2.2: Design highly available and/or fault-tolerant architectures

**Covered in:** 08-migration-dr.md (RTO/RPO, DR strategies), 02-compute.md §9–10 (HA patterns, immutable infrastructure, quotas), 04-databases.md §1–3 (Multi-AZ, Aurora, Global Database, Global Tables), 03-networking.md §5 (Route 53 routing and health checks)

**Knowledge of:**

- AWS global infrastructure (Availability Zones, Regions)
- AWS managed services with appropriate use cases
- Basic networking concepts (route tables, VPC)
- Disaster recovery (DR) strategies
- Distributed design patterns
- Failover strategies
- Immutable infrastructure
- Load balancing concepts
- Proxy server concepts
- Service quotas and throttling
- Storage options and characteristics

**Skills in:**

- Determining automation techniques to ensure infrastructure integrity
- Determining AWS services for high availability and fault tolerance
- Identifying metrics based on business requirements to deliver highly available solution
- Implementing designs to mitigate single points of failure
- Implementing strategies to ensure data durability and availability

---

## Domain 3: Design High-Performing Architectures (24%)

### Task Statement 3.1: Determine high-performing and/or scalable storage solutions

**Covered in:** 02-compute.md §4, 10 (EBS, EFS, FSx, S3 performance), 02-compute-reference.md (storage classes, Storage Gateway, DataSync, Snowball), 12-missed-topics.md (data transfer picker, EFS throughput modes)

**Knowledge of:**

- Hybrid storage solutions
- Storage services with appropriate use cases
- Storage types with associated characteristics

**Skills in:**

- Determining storage services and configurations for performance
- Determining storage services for data migration

### Task Statement 3.2: Design high-performing and elastic compute solutions

**Covered in:** 02-compute.md (instance families, placement groups, enhanced networking, Lambda, containers, Batch), 01-auto-scaling.md

**Knowledge of:**

- AWS compute services with appropriate use cases
- Distributed computing concepts
- Queuing and messaging concepts
- Scalability capabilities
- Serverless technologies
- Virtualization technologies

**Skills in:**

- Decoupling workloads
- Identifying metrics and conditions for scaling
- Selecting appropriate compute options and features
- Selecting appropriate resource type and size

### Task Statement 3.3: Determine high-performing database solutions

**Covered in:** 04-databases.md (RDS, Aurora, DynamoDB, ElastiCache, specialized DBs), 04-databases-reference.md

**Knowledge of:**

- AWS global infrastructure (Availability Zones, Regions)
- Caching strategies and services (ElastiCache)
- Data access patterns (read-intensive vs. write-intensive)
- Database capacity planning (capacity units, instance types)
- Database connections and proxies
- Database engines with appropriate use cases
- Database replication (read replicas)
- Database types and services (serverless, relational vs. non-relational, in-memory)

**Skills in:**

- Configuring read replicas to meet business requirements
- Designing database architectures
- Determining appropriate database engines
- Determining appropriate database types for specific workloads
- Integrating caching to meet business requirements

### Task Statement 3.4: Determine high-performing network architectures

**Covered in:** 03-networking.md (VPC design, endpoints, CloudFront, Global Accelerator, Direct Connect, VPN, Route 53, monitoring), 12-missed-topics.md (CloudFront vs Global Accelerator, cross-zone LB)

**Knowledge of:**

- Edge networking services
- Network architecture (VPC, subnets, route tables)
- Network connection options (Direct Connect, VPN)
- Network performance metrics and monitoring

**Skills in:**

- Selecting appropriate network services for performance
- Determining network configuration for high throughput
- Implementing edge services for performance

### Task Statement 3.5: Determine high-performing data ingestion and transformation solutions

**Covered in:** 05-integration-streaming.md §4 (Kinesis, Firehose, MSK), 04-databases.md §5–6 (Glue, EMR, Lake Formation, Athena, Redshift, QuickSight, MWAA, DMS), 05-integration-analytics-reference.md

**Knowledge of:**

- Data analytics and visualization services
- Data ingestion patterns
- Data transfer services and migration
- ETL (Extract, Transform, Load) services
- Streaming data services

**Skills in:**

- Building and securing data lakes
- Designing data streaming architectures
- Designing solutions for data transfer and migration
- Implementing visualization services
- Selecting appropriate compute options for data processing

---

## Domain 4: Design Cost-Optimized Architectures (20%)

### Task Statement 4.1: Design cost-optimized storage solutions

**Covered in:** 09-cost-billing.md (storage cost habits), 02-compute-reference.md (S3 classes, EBS types), 02-compute.md §4

**Knowledge of:**

- Access options (S3 presigned URLs, VPC endpoints)
- AWS cost management tools
- AWS storage services with appropriate use cases
- Backup strategies
- Block storage options (EBS volume types)
- Data lifecycles
- Hybrid storage options
- Storage access patterns
- Storage tiering
- Storage types with associated characteristics

**Skills in:**

- Designing appropriate backup and retention policies
- Determining correct storage class based on use case
- Determining most cost-effective data transfer method
- Determining when storage auto-scaling is required
- Managing S3 object lifecycles
- Selecting appropriate backup/archival solution
- Selecting appropriate storage tier
- Selecting correct data lifecycle for storage

### Task Statement 4.2: Design cost-optimized compute solutions

**Covered in:** 09-cost-billing.md (pricing models, rightsizing, Lambda/Fargate pricing), 02-compute.md §1, 01-auto-scaling.md §9

**Knowledge of:**

- AWS cost management service features
- AWS cost management tools
- AWS global infrastructure
- AWS purchasing options (Spot, Reserved, Savings Plans)
- Distributed computing strategies (edge processing)
- Hybrid compute options (Outposts)
- Instance types, families, and sizes
- Optimization of compute utilization
- Scaling strategies
- Serverless compute options

**Skills in:**

- Determining appropriate load balancing strategy
- Determining appropriate scaling methods and strategies
- Determining cost-effective AWS compute services
- Determining required instance size based on business requirements
- Selecting appropriate instance family for workload
- Selecting appropriate instance size for workload

### Task Statement 4.3: Design cost-optimized database solutions

**Covered in:** 09-cost-billing.md (database cost habits), 04-databases.md

**Knowledge of:**

- AWS cost management service features
- AWS cost management tools
- Caching strategies
- Data retention policies
- Database capacity planning (capacity units, instance types)
- Database connections and proxies
- Database engines with appropriate use cases
- Database replication (read replicas)
- Database types and services (serverless, relational vs. non-relational)

**Skills in:**

- Designing appropriate backup and retention policies
- Determining an appropriate database engine
- Determining cost-effective AWS database services
- Determining cost-effective AWS database types (serverless, relational vs. non-relational)

### Task Statement 4.4: Design cost-optimized network architectures

**Covered in:** 09-cost-billing.md (network cost numbers), 03-networking.md §9

**Knowledge of:**

- AWS cost management service features
- AWS cost management tools
- Data transfer costs
- Load balancing concepts
- NAT gateways
- Network connectivity (VPN, Direct Connect)
- Network routing, topology, and peering
- Network services with appropriate use cases

**Skills in:**

- Configuring appropriate NAT gateway types
- Configuring appropriate network connections (Direct Connect, VPN)
- Configuring appropriate network routes to minimize costs
- Determining strategic needs for CDN and edge caching
- Reviewing existing workloads for network optimizations
- Selecting appropriate throttling strategy
- Selecting bandwidth allocation for network devices
