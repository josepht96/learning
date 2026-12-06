# Management, Monitoring & Infrastructure as Code: Service Reference

From the cheat sheet's "Management & monitoring" tab. Deeper notes on CloudFormation stacks/StackSets and the Systems Manager toolbox are in 12-missed-topics.md. Session Manager is in 03-networking-reference.md and Parameter Store in 06-security.md.

## Monitoring

### CloudWatch metrics
*Scope: Region*
- **What:** Collects performance metrics from AWS services and your own apps.
- **Use when:** "Monitor CPU utilization", "scale on a metric".
- **Cost:** Basic metrics free; detailed and custom metrics per metric.
- **Gotchas:** EC2 sends metrics every 5 minutes by default (1 minute with detailed monitoring). Memory and disk-space usage aren't default EC2 metrics: install the CloudWatch agent.

### CloudWatch alarms
*Scope: Region*
- **What:** Watches a metric and acts when it crosses a threshold: notify via SNS, trigger Auto Scaling, or stop, reboot or recover an EC2 instance.
- **Use when:** "Alert when CPU is above 80%", "automatically recover an impaired instance".
- **Cost:** Per alarm per month.
- **Gotchas:** Composite alarms combine several alarms to cut noise.

### CloudWatch Logs
*Scope: Region*
- **What:** Central log storage for apps, Lambda, VPC Flow Logs, CloudTrail and more, with Logs Insights queries and metric filters.
- **Use when:** "Centralize application logs", "search logs", "alarm on errors in logs".
- **Cost:** Per GB ingested + per GB stored.
- **Gotchas:** Logs never expire by default, so set retention. Export to S3 for cheap long-term storage. Subscription filters stream logs to Firehose, Lambda or OpenSearch.

### X-Ray
*Scope: Region*
- **What:** Distributed tracing that follows requests across microservices to find latency and errors.
- **Use when:** "Trace requests through microservices", "find the bottleneck".
- **Cost:** Per trace recorded and retrieved.
- **Gotchas:** Apps must be instrumented with the X-Ray SDK or OpenTelemetry.

### AWS Health Dashboard
*Scope: Global (per account)*
- **What:** Shows AWS service issues and scheduled maintenance that affect your resources.
- **Use when:** "Know when an AWS issue or maintenance event affects your resources".
- **Cost:** Free.
- **Gotchas:** Health events can trigger EventBridge rules for automated responses.

## Infrastructure as code

### CloudFormation
*Scope: Region (StackSets span accounts and regions)*
- **What:** Declarative YAML or JSON templates that create, update and delete stacks of resources.
- **Use when:** "Infrastructure as code", "repeatable environments", "deploy the same stack to many accounts".
- **Cost:** Free (pay for the resources).
- **Gotchas:** Change sets preview updates. Drift detection finds manual changes. Failed updates roll back. StackSets deploy across accounts and regions. DeletionPolicy can retain or snapshot resources.

### CDK
*Scope: generates CloudFormation (regional)*
- **What:** Define infrastructure in TypeScript, Python, Java and other languages; it generates CloudFormation.
- **Use when:** "Infrastructure as code using a programming language".
- **Cost:** Free.
- **Gotchas:** Still deploys through CloudFormation under the hood.

## Operations

### Systems Manager
*Scope: Region*
- **What:** Manages fleets of EC2 and on-premises servers: Run Command, Patch Manager, Automation runbooks, State Manager, Inventory.
- **Use when:** "Patch thousands of instances", "run a script across a fleet without SSH", "automate operational tasks".
- **Cost:** Mostly free; some advanced features paid.
- **Gotchas:** Needs the SSM agent and an IAM instance role. On-premises servers join through hybrid activations.

## Governance

### Resource Access Manager (RAM)
*Scope: Region*
- **What:** Shares resources like subnets, Transit Gateways and Route 53 Resolver rules with other accounts.
- **Use when:** "Share a VPC subnet or Transit Gateway with other accounts".
- **Cost:** Free.
- **Gotchas:** VPC sharing lets other accounts launch resources into subnets your account owns.

### Service Catalog
*Scope: Region*
- **What:** A curated portfolio of approved products (CloudFormation templates) that users can launch themselves.
- **Use when:** "Let users launch only approved, compliant resources".
- **Cost:** Small per-API-call fee.
- **Gotchas:** Users don't need broad IAM permissions; launch constraints use a dedicated role.

### License Manager
*Scope: Region*
- **What:** Tracks and enforces software license usage, including bring-your-own licenses.
- **Use when:** "Track license usage and stay compliant".
- **Cost:** Free.
- **Gotchas:** Works with Dedicated Hosts for per-socket or per-core licenses.
