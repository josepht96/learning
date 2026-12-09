# Cost & Billing: Service Reference

From the cheat sheet's "Cost & billing" tab. Cost is about 20% of SAA (vs about 12% of CLF). Purchasing options are explained in more depth in section 1 of 02-compute.md.

## Visibility & reporting

### Cost Explorer
*Scope: Account (org-wide from management account)*
- **What:** Charts of past spend by service, account, tag or region, plus forecasts.
- **Use when:** "Visualize spend over time", "forecast next month's bill."
- **Cost:** Console free; API per request.
- **Gotchas:** Includes Savings Plan and RI recommendations and coverage reports.

### Data Exports (Cost and Usage Report)
*Scope: Account or organization*
- **What:** The most detailed line-item billing data, delivered to S3.
- **Use when:** "Most granular cost data"; analyze billing with Athena or QuickSight.
- **Cost:** Free (pay for S3 storage).
- **Gotchas:** Raw data, not a dashboard. Pair with Athena for queries.

### Cost allocation tags
*Scope: Organization (activated in management account)*
- **What:** Tags like Project or Team that break down costs in billing reports.
- **Use when:** "Track costs per project, team or customer."
- **Cost:** Free.
- **Gotchas:** Must be activated in the Billing console before they appear. Not retroactive.

### Cost Categories
*Scope: Organization (management account)*
- **What:** Rules that group costs into your own buckets (teams, products, environments).
- **Use when:** Map spend to business units without perfect tagging.
- **Cost:** Free.
- **Gotchas:** Works alongside tags and accounts in Cost Explorer and Budgets.

### Billing Conductor
*Scope: Organization*
- **What:** Creates custom pricing views for chargeback or reselling.
- **Use when:** "Show each business unit or customer its own rates."
- **Cost:** Per account per month.
- **Gotchas:** Changes what groups see, not what AWS charges you.

## Alerts & control

### AWS Budgets
*Scope: Account (can track linked accounts)*
- **What:** Alerts when actual or forecasted cost, usage, or RI/Savings Plan coverage crosses a threshold.
- **Use when:** "Alert me when spend will exceed $X"; budget per team.
- **Cost:** A couple of budgets free, then a small daily fee each.
- **Gotchas:** Budget actions can apply an IAM or SCP policy, or stop EC2/RDS instances, when a threshold is hit.

### Cost Anomaly Detection
*Scope: Account or organization*
- **What:** Uses ML to spot unusual spend and alert you.
- **Use when:** "Detect unexpected cost spikes automatically."
- **Cost:** Free.
- **Gotchas:** Learns your normal pattern; you don't set fixed thresholds.

## Estimating

### Pricing Calculator
- **What:** Estimates the cost of an architecture before you build it.
- **Use when:** "Estimate cost before deploying."
- **Cost:** Free.
- **Gotchas:** Estimates only. Real usage can differ.

### Price List API
- **What:** Programmatic access to current AWS prices.
- **Use when:** Build your own pricing tools or alerts on price changes.
- **Cost:** Free.
- **Gotchas:** Gives list prices, not your discounted rates.

## Optimization

### Compute Optimizer
*Scope: Region (org-wide opt-in)*
- **What:** Uses ML to recommend right-sizing for EC2, Auto Scaling groups, EBS, Lambda, ECS on Fargate and RDS.
- **Use when:** "Instances are over-provisioned", "right-size resources."
- **Cost:** Free basic recommendations.
- **Gotchas:** Needs some CloudWatch history before recommendations appear.

### Cost Optimization Hub
*Scope: Organization (all regions)*
- **What:** One place for savings recommendations across accounts and regions.
- **Use when:** "Centralize cost-saving recommendations."
- **Cost:** Free.
- **Gotchas:** Pulls together Compute Optimizer, Savings Plan and idle-resource recommendations.

### Trusted Advisor (cost checks)
*Scope: Account*
- **What:** Flags idle load balancers, unattached EBS volumes, underused instances and more.
- **Use when:** "Find idle or unused resources."
- **Cost:** Full checks need Business support or higher.
- **Gotchas:** Recommendations only; it doesn't change anything.

## Pricing models

### On-Demand
*Scope: per instance*
- **What:** Pay by the second or hour with no commitment.
- **Use when:** Short-term, unpredictable or new workloads.
- **Cost:** Full price.
- **Gotchas:** The baseline every discount is measured against.

### Savings Plans
*Scope: Organization (shared); Compute SP any region, EC2 Instance SP one region*
- **What:** Commit to a $/hour spend for 1 or 3 years in exchange for a discount.
- **Use when:** "Steady usage, flexibility across instance types" = Compute Savings Plan.
- **Cost:** Large discount vs On-Demand.
- **Gotchas:** Compute SP covers EC2 (any family or region), Fargate and Lambda. EC2 Instance SP locks family + region for a bigger discount.

### Reserved Instances
*Scope: Region or AZ (zonal RIs reserve capacity)*
- **What:** Commit to a specific instance configuration for 1 or 3 years.
- **Use when:** Steady workloads; RDS, ElastiCache, Redshift and OpenSearch reservations.
- **Cost:** Large discount vs On-Demand.
- **Gotchas:** Standard RIs give the biggest discount; Convertible RIs can change instance type. Unused RIs can be sold on the RI Marketplace (Standard only).

### Spot Instances
*Scope: AZ (capacity pool per instance type)*
- **What:** Spare EC2 capacity at up to 90% off.
- **Use when:** "Fault-tolerant", "can be interrupted", batch jobs, CI builds.
- **Cost:** Up to 90% off.
- **Gotchas:** Interrupted with a 2-minute warning. Never for databases or anything that can't restart. Spot request types are covered in 12-missed-topics.md.

### Dedicated Hosts
*Scope: AZ*
- **What:** A physical server dedicated to you, with visibility into sockets and cores.
- **Use when:** "Bring your own per-socket or per-core license" (BYOL); compliance.
- **Cost:** Highest cost.
- **Gotchas:** Dedicated Instances are single-tenant too, but without host-level visibility or control.

### On-Demand Capacity Reservations
*Scope: AZ*
- **What:** Reserves EC2 capacity in a specific AZ, with no term.
- **Use when:** "Guarantee capacity for a launch event" or DR.
- **Cost:** On-Demand price whether used or not.
- **Gotchas:** No discount on its own. Combine with Savings Plans for both capacity and discount.

## Account & billing

### Organizations consolidated billing
*Scope: Organization*
- **What:** One bill for all accounts in an organization.
- **Use when:** "Combine usage for volume discounts"; share RIs and Savings Plans.
- **Cost:** Free.
- **Gotchas:** Discounts and RIs are shared across accounts by default; you can turn sharing off.

### AWS Free Tier
*Scope: Account (one Free Tier per organization)*
- **What:** Always-free usage limits, plus credits for new accounts.
- **Use when:** Learning and experimenting at no cost.
- **Cost:** Free within limits.
- **Gotchas:** Terms changed for new accounts in 2025. Check current terms, and set a budget alert anyway.

### AWS Support plans
*Scope: Account (Enterprise can cover an org)*
- **What:** Paid tiers of technical support, from basic to enterprise.
- **Use when:** "24/7 phone support", "technical account manager", response-time requirements.
- **Cost:** Monthly, often a % of spend.
- **Gotchas:** Lineup changed Dec 2025: Basic, Business Support+, Enterprise, Unified Operations. Developer, Business (classic) and Enterprise On-Ramp end Jan 1, 2027 (they stay in GovCloud). Exam questions may still use the old five tiers: designated TAM and Concierge billing team = Enterprise; pooled TAM = Enterprise On-Ramp; full Trusted Advisor + 24/7 phone/chat = Business and up; Basic = billing/account help only.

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

## Deeper notes (merged from the earlier domain notes)

Prices below are rough us-east-1 list prices from when the notes were written. Use them to compare options, not as exact figures, and check the AWS pricing pages before relying on them.

### Purchasing option details
- **Reserved Instances**: up to ~72-75% off. Standard (biggest discount, fixed family), Convertible (~54-66%, can change family/OS). Payment: All Upfront > Partial Upfront > No Upfront (bigger upfront, bigger discount). Scheduled RIs are discontinued.
- **Savings Plans**: up to ~72% off. Recommendations are in Cost Explorer.
- **Spot**: diversify across instance types and AZs; use EC2 Fleet / Spot Fleet or an ASG mixed-instances policy with `price-capacity-optimized`. Spot blocks (fixed 1-6 hour Spot) are discontinued.
- **Fargate Spot**: up to ~70% off for interruptible container tasks.
- **Lambda**: about $0.20 per million requests + about $0.0000167 per GB-second. Running on Graviton (arm64) is about 20% cheaper. More memory also means more CPU, so a function can finish faster and cost less overall; AWS Lambda Power Tuning finds the sweet spot.

### Rightsizing habits
- Start with a reasonable size, watch CloudWatch utilization, then adjust. Review Compute Optimizer monthly.
- Use burstable T3/T4g instances for spiky, mostly idle workloads.
- Don't over-provision ASG min/desired capacity.

### Storage cost habits
- Approximate S3 storage per GB-month: Standard ~$0.023, Standard-IA ~$0.0125, One Zone-IA ~$0.01, Glacier Instant Retrieval ~$0.004, Glacier Flexible Retrieval ~$0.0036, Deep Archive ~$0.00099.
- **S3 Storage Lens** gives org-wide usage insights; **Storage Class Analysis** recommends when to move data to IA.
- Lifecycle rules: transition, expire, separate rules for noncurrent versions, and **abort incomplete multipart uploads**.
- **Requester Pays** buckets make the downloader pay for transfer.
- EBS: delete unattached volumes and old snapshots; move gp2 to gp3; use Data Lifecycle Manager and the snapshot archive tier.
- EFS: lifecycle to IA/Archive; Elastic throughput instead of over-provisioned throughput.
- Backups: set retention (don't keep forever), tier old backups to cold storage, and test restores.

### Database cost habits
- Multi-AZ doubles instance cost: use it for production, not dev/test.
- RDS backup storage is free up to the size of the database; extra snapshots cost money.
- Graviton DB instances (db.t4g, db.m7g, db.r7g) give better price-performance.
- **Aurora I/O-Optimized** pays off when I/O is more than about 25% of Aurora spend.
- Aurora costs more per hour than RDS but can need fewer or smaller instances: compare total cost, not hourly rate.
- **DynamoDB**: provisioned + auto scaling (plus reserved capacity) is cheapest for steady traffic; on-demand for spiky or new tables (AWS cut on-demand prices in half in late 2024, so the gap is smaller than older notes say). Use TTL (free deletes), keep items small, use sparse indexes, and consider the **Standard-IA table class** for rarely read tables.
- DAX or ElastiCache only pay off when the cache costs less than the database capacity it saves (high read-to-write ratio, repeated queries).
- Open-source engines have no license fee; Oracle/SQL Server are License Included (higher hourly) or BYOL.
- Archive old rows to S3 instead of keeping them in database storage.

### Network cost numbers (approximate)
| Path | Rough cost |
|---|---|
| Inbound from internet | Free |
| Same AZ, private IP | Free |
| S3 or EC2 → CloudFront | Free |
| Cross-AZ in a region | ~$0.01/GB each way |
| Cross-region | ~$0.02/GB |
| Out to internet | ~$0.09/GB (drops with volume); CloudFront slightly cheaper |
| NAT Gateway | ~$0.045/hour (~$32/month) + ~$0.045/GB processed, per AZ |
| Gateway endpoint (S3/DynamoDB) | Free |
| Interface endpoint | ~$0.01/hour per AZ + ~$0.01/GB |
| Transit Gateway | ~$0.05/hour per attachment + ~$0.02/GB |
| Site-to-Site VPN | ~$0.05/hour per connection + normal transfer |
| Direct Connect (1 Gbps dedicated) | ~$0.30/port-hour + ~$0.02/GB out |
| Global Accelerator | ~$0.025/hour + a per-GB premium |
| ALB / NLB | ~$0.0225/hour (~$16/month) + LCU/NLCU usage |

- Example: S3 traffic from a private subnet through a NAT Gateway costs NAT processing on every GB; a gateway endpoint costs nothing.
- Direct Connect usually breaks even against internet transfer somewhere around 5-15 TB/month.
- Consolidate apps behind one ALB with host/path rules instead of one load balancer per app.
- One NAT Gateway (or a small NAT instance) is fine for dev/test if you accept less AZ resilience.
- CloudFront **price classes** limit which edge locations you pay for; longer TTLs and compression cut origin and transfer cost.
