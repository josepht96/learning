# Cloud Concepts

From the cheat sheet's "Cloud concepts" tab. This is mostly Cloud Practitioner material, but the Well-Architected pillars, shared responsibility and the 7 Rs show up in SAA scenarios too.

Format: **Concept**: plain-English meaning. *Exam cue.* Example.

## Benefits of the cloud

- **Trade fixed expense for variable expense**: Pay for what you use instead of buying servers up front (CapEx becomes OpEx). *Cue: "No upfront investment", "pay as you go".* Spin up 10 servers for a week-long project and pay only for that week.
- **Benefit from massive economies of scale**: AWS buys at huge volume, so its prices are lower than you could get alone. *Cue: "Lower variable cost than you could achieve yourself".* AWS has cut prices many times as it grew.
- **Stop guessing capacity**: Scale up or down to match demand instead of buying for the peak. *Cue: "Avoid over-provisioning or running out of capacity".* Auto Scaling adds servers on Black Friday and removes them after.
- **Increase speed and agility**: New resources in minutes, so teams experiment faster. *Cue: "Reduce time to deliver resources from weeks to minutes".* Launch a test environment in 5 minutes instead of waiting on hardware.
- **Stop spending money on data centers**: Focus on your product, not racking, powering and cooling servers. *Cue: "Focus on customers, not infrastructure".* No hardware refresh cycles.
- **Go global in minutes**: Deploy in regions around the world with a few clicks. *Cue: "Lower latency for global users at low cost".* Add an EU region for European customers.
- **Elasticity**: Automatically grow and shrink resources as demand changes. *Cue: "Automatically match capacity to demand".* Lambda or Auto Scaling scaling with traffic.
- **Scalability**: Ability to handle more load. Vertical = bigger instance, horizontal = more instances. *Cue: "Scale out" (horizontal) vs "scale up" (vertical).* Going from 2 to 20 web servers behind an ALB.
- **High availability**: Stays up with minimal downtime, usually by running in multiple AZs. *Cue: "Minimize downtime", "Multi-AZ".* RDS Multi-AZ standby.
- **Fault tolerance**: Keeps working with no interruption even when a component fails. *Cue: "No service interruption when a component fails".* S3 storing data across multiple AZs.

## Service & deployment models

- **Deployment models**: Cloud (all in AWS), hybrid (part cloud, part on-premises), on-premises/private cloud. *Cue: "Connect on-premises to AWS" = hybrid.* Data center linked to a VPC over Direct Connect = hybrid.
- **Service models (IaaS, PaaS, SaaS)**: IaaS: you manage OS and up (EC2). PaaS: you manage just your app (Elastic Beanstalk). SaaS: you just use the software. *Cue: less management as you move from IaaS to SaaS.* EC2 = IaaS, Elastic Beanstalk = PaaS, WorkMail = SaaS.

## Shared responsibility

- **AWS: security OF the cloud**: AWS secures the hardware, facilities, network and virtualization layer. *Cue: physical security, hypervisor, global infrastructure = AWS.* Data center guards, disk destruction, host patching.
- **Customer: security IN the cloud**: You secure what you put in the cloud: data, IAM, configuration, encryption choices. *Cue: IAM, security groups, data encryption, guest OS patching = customer.* Patching your EC2 operating system, writing least-privilege policies.
- **Responsibility varies by service**: The more managed the service, the more AWS handles. *Cue: EC2: you patch the OS. RDS: AWS patches the database engine. Lambda: AWS runs the runtime.* You still own data and access control on every service.
- **Shared controls**: Areas where both have a part: patch management, configuration management, awareness and training. *Cue: "Which control is shared?"* AWS patches infrastructure; you patch your OS and apps.

## Well-Architected pillars

- **Operational excellence**: How do we change and run this safely? *Cue: infrastructure as code, small reversible changes, runbooks, observability.* Deploying with CloudFormation instead of console clicks.
- **Security**: Who can do what, and how would we know? *Cue: least privilege, encryption, traceability (CloudTrail), protect at every layer.* IAM roles instead of access keys.
- **Reliability**: What happens when a piece dies, and how do we recover? *Cue: Multi-AZ, automatic recovery, backups, DR, scaling.* Restoring from backups after an AZ failure.
- **Performance efficiency**: Are we using the right resources for the load? *Cue: right instance types, caching, serverless, go global with edge.* Adding CloudFront in front of a slow origin.
- **Cost optimization**: Are we paying only for value? *Cue: right-sizing, Savings Plans, Spot, turning off idle resources.* Shutting down dev environments at night.
- **Sustainability**: Can we do the same work with less energy and waste? *Cue: Graviton, maximizing utilization, managed services, deleting unused data.* Moving to Graviton instances.

## Cloud Adoption Framework

- **CAF perspectives**: Six perspectives for a cloud move. Business: Business, People, Governance. Technical: Platform, Security, Operations. *Cue: "Which CAF perspective covers training staff?" = People.* Governance = managing risk and cost; Platform = architecture.
- **CAF transformation phases**: Envision, Align, Launch, Scale. *Cue: order of a cloud transformation journey.* Launch = deliver pilot projects to production.

## Migration strategies (7 Rs)

- **Retire**: Turn off apps nobody needs. *Cue: "Decommission".* An unused legacy reporting tool.
- **Retain**: Keep it on-premises for now. *Cue: "Not ready to migrate", recent upgrade, compliance.* A mainframe app with years of life left.
- **Rehost**: Lift and shift: move as-is to EC2. *Cue: "Migrate quickly with no changes".* Using Application Migration Service (MGN).
- **Relocate**: Move a whole virtualized environment without changes. *Cue: "Move VMware workloads" as-is.* VMware Cloud on AWS.
- **Repurchase**: Drop and shop: switch to a SaaS or different product. *Cue: "Replace with SaaS".* Moving from a self-hosted CRM to Salesforce.
- **Replatform**: Lift, tinker and shift: small optimizations, no code rewrite. *Cue: "Some optimization without changing core architecture".* Moving a self-managed database to RDS.
- **Refactor / re-architect**: Rewrite to be cloud-native. *Cue: "Improve scalability with serverless or microservices".* Monolith to Lambda + DynamoDB.

## Cloud economics

- **Total cost of ownership (TCO)**: Full cost of running IT, including hardware, power, space, staff and maintenance. *Cue: compare on-premises vs AWS honestly, including indirect costs.* Staff time to patch servers counts toward TCO.
- **Licensing: BYOL vs license-included**: Bring your own license, or pay for it within the AWS price. *Cue: "Reuse existing licenses" = BYOL, often with Dedicated Hosts.* Windows Server or SQL Server licenses.
