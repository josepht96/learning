# Migration & Disaster Recovery: Service Reference

From the cheat sheet's "Migration & DR" tab. Data-transfer tools (DataSync, Snowball Edge, Storage Gateway, Transfer Family) are in 02-compute-reference.md, with a quick picker in 12-missed-topics.md. Database migration (DMS, SCT) is in 04-databases-reference.md. The 7 Rs migration strategies are in 10-cloud-concepts.md.

## DR concept

### RTO and RPO
- **What:** RTO (recovery time objective): how long recovery may take. RPO (recovery point objective): how much data you can afford to lose, measured in time.
- **Use when:** "RPO of 1 hour" = back up or replicate at least hourly. "RTO of 15 minutes" = must be running again within 15 minutes.
- **Cost:** Lower RTO and RPO cost more.
- **Gotchas:** Read the numbers in the question first; they decide which DR strategy fits.

## DR strategies (cheapest to most expensive)

### Backup and restore
*Scope: cross-region backup copies*
- **What:** Back up data and restore into a new environment after a disaster.
- **Use when:** "Lowest-cost DR", RTO and RPO of hours.
- **Cost:** Lowest.
- **Gotchas:** Keep infrastructure as code (CloudFormation) to rebuild quickly. Copy backups to another region with AWS Backup or snapshot copies.

### Pilot light
*Scope: multi-region*
- **What:** Core pieces like replicated databases always run in the DR region; app servers stay off until a disaster.
- **Use when:** "Keep data replicated, start everything else on disaster", RTO tens of minutes.
- **Cost:** Low.
- **Gotchas:** Unlike warm standby, nothing can serve traffic until you start and scale it.

### Warm standby
*Scope: multi-region*
- **What:** A scaled-down but fully working copy always runs in the DR region; scale it up on failover.
- **Use when:** "Scaled-down fully functional copy", RTO of minutes.
- **Cost:** Medium.
- **Gotchas:** Can take some traffic immediately while it scales up.

### Multi-site active-active
*Scope: multi-region*
- **What:** Full production capacity in two or more regions, all serving traffic.
- **Use when:** "Near-zero downtime and data loss".
- **Cost:** Highest.
- **Gotchas:** Built with Route 53 latency or weighted routing plus DynamoDB global tables or Aurora Global Database.

## Disaster recovery service

### Elastic Disaster Recovery (DRS)
*Scope: Region (replicate to another region)*
- **What:** Continuously replicates servers into a low-cost staging area in AWS and launches them on failover.
- **Use when:** "DR for on-premises or EC2 servers with RPO in seconds and RTO in minutes".
- **Cost:** Per replicated server-hour + staging resources.
- **Gotchas:** Non-disruptive DR drills. Successor to CloudEndure Disaster Recovery.

## Migration services

### Application Migration Service (MGN)
*Scope: Region*
- **What:** Lift-and-shift: continuously replicates on-premises or other-cloud servers and launches them as EC2 instances.
- **Use when:** "Rehost servers with minimal downtime".
- **Cost:** Free for an initial period per server; pay for replication resources.
- **Gotchas:** Block-level continuous replication. Run test launches before the final cutover.

### Application Discovery Service
*Scope: Region*
- **What:** Collects on-premises server inventory, utilization and dependencies to plan a migration.
- **Use when:** "Discover on-premises servers and their dependencies before migrating".
- **Cost:** Free.
- **Gotchas:** Agentless (through VMware vCenter) or agent-based for more detail, including network connections.

### Migration Hub
*Scope: Region (home region)*
- **What:** One place to plan and track migrations across tools like MGN and DMS.
- **Use when:** "Track migration progress across multiple tools".
- **Cost:** Free.
- **Gotchas:** Pulls status from the migration tools you use.

### Migration Evaluator
- **What:** Builds a business case and cost estimate for moving to AWS.
- **Use when:** "Build a business case or TCO estimate for migration".
- **Cost:** Free.
- **Gotchas:** Uses your actual on-premises utilization data.
