# AWS Solutions Architect Associate (SAA-C03) Notes

Study notes for SAA-C03, organized by topic. This folder merges the original domain-by-domain notes with a newer set of study guides and the service cheat sheet. Nothing from the old notes was dropped: the official task statements are in [exam-domains.md](exam-domains.md), and the rest was folded into the topic docs below.

**How the pieces fit:** *guides* teach concepts and end with practice questions. *References* are service-by-service lookups (what it does, scope, exam cue, cost, gotchas). Topics with both share a number.

## Start and finish here

- [exam-outline.md](exam-outline.md): exam format, domain weights, study tips.
- [00-keyword-cheatsheet.md](00-keyword-cheatsheet.md): trigger word → service, how to attack a question, numbers to memorize. Read it first and last.
- [12-missed-topics.md](12-missed-topics.md): things missed or guessed on in practice exams. Re-read before every practice test.
- [exam-domains.md](exam-domains.md): each official task statement, mapped to the docs that cover it. Use it to study by exam weight.

## By topic

| # | Topic | Guide (concepts + practice Qs) | Reference (service lookup) |
|---|---|---|---|
| 01 | Auto Scaling | [01-auto-scaling.md](01-auto-scaling.md) | (in 02 reference) |
| 02 | Compute, storage, global infrastructure | [02-compute.md](02-compute.md) | [02-compute-reference.md](02-compute-reference.md) |
| 03 | Networking, DNS, edge, load balancing | [03-networking.md](03-networking.md) | [03-networking-reference.md](03-networking-reference.md) |
| 04 | Databases & analytics | [04-databases.md](04-databases.md) | [04-databases-reference.md](04-databases-reference.md) |
| 05 | Integration, streaming, analytics | [05-integration-streaming.md](05-integration-streaming.md) | [05-integration-analytics-reference.md](05-integration-analytics-reference.md) |
| 06 | Security, identity, compliance | (no guide yet) | [06-security.md](06-security.md) |
| 07 | Management, monitoring, IaC | (no guide yet) | [07-management-monitoring.md](07-management-monitoring.md) |
| 08 | Migration & disaster recovery | DR ladder in 02-compute.md §9 | [08-migration-dr.md](08-migration-dr.md) |
| 09 | Cost & billing | Purchasing options in 02-compute.md §1 | [09-cost-billing.md](09-cost-billing.md) |
| 10 | Cloud concepts (mostly CCP) | n/a | [10-cloud-concepts.md](10-cloud-concepts.md) |
| 11 | ML, dev tools, end-user computing, IoT | n/a | [11-ml-other-services.md](11-ml-other-services.md) |

## Where the old domain notes went

| Old file | Now |
|---|---|
| domain_1.md (Secure) | Task statements → exam-domains.md. IAM, federation, resource policies, KMS, encryption, ACM, classification → 06-security.md. Object Lock, MFA Delete → 02-compute.md §10. Isolated subnets → 03-networking.md. |
| domain_2.md (Resilient) | Task statements → exam-domains.md. Stateless design, immutable infrastructure, quotas/backoff, scaling up vs out, EBS durability → 02-compute.md §10. DR → 08-migration-dr.md. |
| domain_3.md (High-performing) | Task statements → exam-domains.md. S3/EBS performance numbers, ENA/EFA, Snow family → 02-compute.md §10. Origin Shield, regional edge caches, DX LAG → 03-networking.md. Parallel Query, DynamoDB design, MWAA, QuickSight SPICE → 04-databases.md. |
| domain_4.md (Cost) | Task statements → exam-domains.md. Prices, purchasing details, storage/database/network cost habits → 09-cost-billing.md. |

A few old facts were corrected while merging: Snowcone and Snowmobile are discontinued, Firehose no longer has a 60-second minimum buffer, alias records use the target's TTL, DynamoDB on-demand got a 50% price cut in late 2024, and Aurora Serverless v2 can now scale to zero.

## Gaps

- No concept guide or practice questions yet for security (06) or management/monitoring (07).
- Prices in 09-cost-billing.md are approximate; check AWS pricing pages before relying on them.
