# Security, Identity & Compliance: Service Reference

From the cheat sheet's "Security services" tab. Network security (security groups, NACLs, WAF, Shield, Firewall Manager) is in 03-networking-reference.md. Active Directory options and SCP edge cases are in 12-missed-topics.md.

## Identity & access

### IAM
*Scope: Global*
- **What:** Users, groups, roles and policies that control who can do what in an account.
- **Use when:** Least privilege; "give EC2 access to S3" = IAM role.
- **Cost:** Free.
- **Gotchas:** Global. An explicit deny always wins. Prefer roles with temporary credentials over long-term access keys.

### IAM Identity Center
*Scope: Organization (one home region)*
- **What:** Single sign-on for your workforce across many AWS accounts and business apps.
- **Use when:** "Employees sign in once to access multiple accounts"; connect Okta or Entra ID.
- **Cost:** Free.
- **Gotchas:** Works with AWS Organizations. Permission sets become roles in each account.

### Cognito
*Scope: Region*
- **What:** Sign-up and sign-in for your app's customers.
- **Use when:** "Add user sign-in to a web or mobile app"; social login.
- **Cost:** Per monthly active user (free tier).
- **Gotchas:** User pools = sign-in and JWT tokens. Identity pools = temporary AWS credentials for those users.

### Organizations (SCPs)
*Scope: Organization (global)*
- **What:** Groups accounts into OUs; service control policies cap what accounts can do.
- **Use when:** "Prevent every account from using region X or disabling CloudTrail."
- **Cost:** Free.
- **Gotchas:** SCPs limit maximum permissions but never grant any. They don't apply to the management account.

### STS
*Scope: Global (regional endpoints recommended)*
- **What:** Issues temporary credentials through AssumeRole and federation.
- **Use when:** Cross-account access; federated users.
- **Cost:** Free.
- **Gotchas:** Credentials expire automatically. Roles in other accounts need a trust policy allowing you.

### Directory Service
*Scope: Region (in a VPC)*
- **What:** Managed Microsoft Active Directory, or a connector to your existing AD.
- **Use when:** "Use corporate AD credentials in AWS."
- **Cost:** Hourly per directory.
- **Gotchas:** AD Connector proxies to on-premises AD. Managed Microsoft AD is a real AD running in AWS.

### IAM Access Analyzer
*Scope: Region (account or organization as the zone of trust)*
- **What:** Finds resources shared outside your account or organization (S3 buckets, KMS keys, IAM roles, Lambda, SQS), finds unused access, validates policies, and can generate least-privilege policies from CloudTrail activity.
- **Use when:** "Identify resources shared with an external entity", "generate a least-privilege policy from actual usage", "find unused permissions".
- **Cost:** External access findings free; unused access analysis paid.
- **Gotchas:** Different from the IAM credential report (lists users and credential status) and Access Advisor (when services were last accessed).

## Data protection

### KMS
*Scope: Region (multi-region keys available)*
- **What:** Managed encryption keys used by S3, EBS, RDS, SQS and more.
- **Use when:** "Control and audit encryption keys"; encryption at rest.
- **Cost:** About $1/month per customer managed key + per request.
- **Gotchas:** Regional. Uses envelope encryption, 4 KB limit for direct encryption. Automatic rotation keeps old key material.

### CloudHSM
*Scope: Region (cluster across AZs in a VPC)*
- **What:** Dedicated single-tenant hardware security modules that you control.
- **Use when:** "FIPS 140 Level 3", "single-tenant HSM", "we must own the keys."
- **Cost:** Per HSM per hour (expensive).
- **Gotchas:** AWS can't access or recover your keys. You manage HSM users and high availability.

### ACM
*Scope: Region (CloudFront certs from us-east-1)*
- **What:** Issues and auto-renews TLS certificates for AWS services.
- **Use when:** HTTPS on ALB, CloudFront or API Gateway; "auto-renewing certificates."
- **Cost:** Public certificates free.
- **Gotchas:** CloudFront certificates must be in us-east-1. ALB certificates must be in the ALB's region.

### AWS Private CA
*Scope: Region*
- **What:** Managed private certificate authority for internal certificates.
- **Use when:** Internal TLS and mutual TLS between services.
- **Cost:** Monthly per CA + per certificate.
- **Gotchas:** For private trust only; browsers won't trust these certificates publicly.

### Secrets Manager
*Scope: Region (optional cross-region replication)*
- **What:** Stores secrets and rotates them automatically.
- **Use when:** "Rotate database credentials automatically."
- **Cost:** Per secret per month + per API call.
- **Gotchas:** Built-in rotation for RDS, Aurora, Redshift and DocumentDB.

### SSM Parameter Store
*Scope: Region*
- **What:** Stores config values and secrets, optionally encrypted with KMS.
- **Use when:** Cheap config storage; "no rotation needed."
- **Cost:** Standard tier free; advanced tier per parameter.
- **Gotchas:** No built-in rotation. That's the main difference from Secrets Manager.

### Macie
*Scope: Region*
- **What:** Uses ML to find sensitive data like PII and credit card numbers in S3.
- **Use when:** "Discover PII in S3 buckets."
- **Cost:** Per bucket evaluated + per GB inspected.
- **Gotchas:** S3 only.

## Threat detection

### GuardDuty
*Scope: Region (enable in every region)*
- **What:** Detects threats by analyzing CloudTrail, VPC Flow Logs and DNS logs with ML.
- **Use when:** "Detect malicious activity", crypto-mining, compromised credentials.
- **Cost:** By volume of logs analyzed (30-day free trial).
- **Gotchas:** No agents needed for core features. Send findings to EventBridge for automated response.

### Inspector
*Scope: Region*
- **What:** Scans EC2, container images in ECR and Lambda for vulnerabilities and network exposure.
- **Use when:** "Find unpatched software or CVEs."
- **Cost:** Per instance, image or function scanned.
- **Gotchas:** EC2 scanning uses the SSM agent. Scans run continuously.

### Detective
*Scope: Region*
- **What:** Investigates findings by building graphs of activity to find root cause.
- **Use when:** "Investigate a security finding", "root cause."
- **Cost:** Per GB ingested.
- **Gotchas:** For investigation after detection, not detection itself.

### Security Hub
*Scope: Region (can aggregate across regions)*
- **What:** One dashboard aggregating findings from GuardDuty, Inspector, Macie and others, plus best-practice checks.
- **Use when:** "Single view of security findings across accounts"; CIS benchmark checks.
- **Cost:** Per check + per finding ingested.
- **Gotchas:** Needs AWS Config enabled for its checks.

## Logging & audit

### CloudTrail
*Scope: Region (trails can be multi-region and org-wide)*
- **What:** Records API calls in your account: who did what, when, from where.
- **Use when:** "Audit who deleted the bucket"; account activity history.
- **Cost:** 90-day event history free; trails and data events cost extra.
- **Gotchas:** Use an organization trail to cover all accounts. Enable log file integrity validation. Not for performance metrics (that's CloudWatch).

### AWS Config
*Scope: Region (aggregators span accounts and regions)*
- **What:** Records resource configuration history and checks it against compliance rules.
- **Use when:** "Track configuration changes"; "all buckets must be encrypted."
- **Cost:** Per configuration item + per rule evaluation.
- **Gotchas:** Answers "what did it look like" (CloudTrail answers "who changed it"). Can auto-remediate with SSM.

### Amazon Security Lake
*Scope: Organization, multi-Region*
- **What:** Centralizes security logs (CloudTrail, VPC Flow Logs, Route 53, Security Hub findings, third-party sources) into a data lake in your account using the open OCSF format.
- **Use when:** "Centralize security data from AWS and third-party sources in a standard format for analysis".
- **Cost:** Per GB ingested and normalized + S3 storage.
- **Gotchas:** Security Hub = findings and posture checks; Security Lake = raw log storage.

## Compliance & governance

### Artifact
*Scope: Global*
- **What:** Self-service portal for AWS's compliance reports and agreements.
- **Use when:** "Download AWS's SOC or PCI report"; sign a BAA.
- **Cost:** Free.
- **Gotchas:** Covers AWS's own compliance, not yours.

### Audit Manager
*Scope: Region*
- **What:** Continuously collects evidence from your accounts for audits.
- **Use when:** "Prepare evidence for an audit" (HIPAA, SOC 2, PCI).
- **Cost:** Per resource assessment.
- **Gotchas:** Automates evidence collection; doesn't make you compliant by itself.

### Trusted Advisor
*Scope: Account (global)*
- **What:** Best-practice checks for cost, security, performance, fault tolerance and service limits.
- **Use when:** "Find open security groups, idle resources, approaching limits."
- **Cost:** Core checks free; full checks with Business support or higher.
- **Gotchas:** Recommendations only; it doesn't fix anything.

### Control Tower
*Scope: Organization (home region)*
- **What:** Sets up and governs a multi-account landing zone with guardrails.
- **Use when:** "Set up a secure multi-account environment quickly."
- **Cost:** Free (pay for the underlying services).
- **Gotchas:** Builds on Organizations, SCPs, Config and CloudTrail.

---

## Deeper notes (merged from the earlier domain notes)

### IAM best practices
- Enable MFA on the root user and any privileged users; don't use root for daily work.
- Use IAM roles (temporary credentials) instead of long-term access keys; rotate any keys that must exist.
- Least privilege, refined with **policy conditions** (source IP, MFA present, requested region, tags).
- **IAM Access Analyzer** finds policies that grant access to outside accounts or the public, and can generate least-privilege policies from CloudTrail activity.

### Federation options
- **SAML 2.0**: enterprise IdP (AD FS, Okta, Entra ID) → AWS console or API access.
- **Web identity / OIDC**: app users signing in with Google, Facebook, Apple, etc. On the exam, prefer **Cognito** over calling STS web identity directly.
- **IAM Identity Center**: the default answer for workforce SSO across many accounts.
- **STS**: issues the temporary credentials behind all of the above (AssumeRole, AssumeRoleWithSAML, AssumeRoleWithWebIdentity).

### Identity-based vs resource-based policies
- Identity-based policies attach to users, groups and roles; they have **no Principal** element.
- Resource-based policies attach to the resource and **name a Principal**: S3 bucket policies, KMS key policies, SQS queue policies, SNS topic policies, Lambda resource policies.
- Cross-account access works either by assuming a role in the other account or through a resource policy that names your account. With a resource policy you keep your own permissions; with a role you give them up for the role's.

### KMS details
- **AWS owned keys** (invisible, free), **AWS managed keys** (aws/s3, aws/ebs; rotated automatically every year), **customer managed keys** (you control the key policy and rotation; optional automatic rotation, yearly by default).
- Every KMS key has a **key policy**; IAM policies only work if the key policy allows them.
- **Grants** give temporary, narrow permissions (used by services such as EBS on your behalf).
- Every key use is logged in CloudTrail.
- Use separate keys for different data classifications so access can be cut per class.

### Encryption by service
- **S3**: SSE-S3 (default for all new objects since 2023), SSE-KMS (audit trail, key policy control), DSSE-KMS (two layers), SSE-C (you send the key with each request), or client-side encryption. Enforce HTTPS with the `aws:SecureTransport` condition.
- **EBS**: choose at creation; snapshots of encrypted volumes are encrypted. Account-level "encrypt by default" per region.
- **RDS/Aurora**: choose at creation; covers storage, backups, snapshots and replicas. To encrypt an existing DB: snapshot → encrypted copy → restore.
- **DynamoDB**: always encrypted at rest (AWS owned key by default, or KMS).
- **In transit**: TLS 1.2+ on load balancer listeners, CloudFront and API Gateway; certificates from ACM.
- **ACM**: public certificates can't be exported (they only live on integrated services); Private CA certificates can be exported.

### Data classification
- Tag data by sensitivity (public, internal, confidential, restricted) and write access policies against the tags.
- Use Macie to discover and classify sensitive data in S3 automatically.
