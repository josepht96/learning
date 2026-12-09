# Networking: Service Reference

Companion to **03-networking.md**. That guide teaches the concepts and has practice questions. This doc is the service-by-service lookup, from the cheat sheet's "Networking" tab.

## Core VPC

### VPC
*Scope: Region (spans all AZs)*
- **What:** Your private network in a region, defined by a CIDR block (e.g. 10.0.0.0/16).
- **Use when:** Isolate resources, typically one per environment or app.
- **Cost:** Free.
- **Gotchas:** Regional, spans all AZs. Pick a CIDR that won't overlap with networks you'll peer or VPN to.

### Subnet
*Scope: AZ (within a VPC)*
- **What:** A slice of the VPC's CIDR in one AZ.
- **Use when:** Spread subnets across AZs for high availability.
- **Cost:** Free.
- **Gotchas:** One AZ only. AWS reserves 5 IPs in every subnet.

### Route table
*Scope: VPC (associated with subnets)*
- **What:** Rules for where a subnet's traffic goes. Every table has a local route for the whole VPC.
- **Use when:** A "public" subnet is just one whose route table sends 0.0.0.0/0 to the IGW.
- **Cost:** Free.
- **Gotchas:** Most specific route wins. Each subnet uses exactly one route table.

### Elastic IP
*Scope: Region*
- **What:** A static public IPv4 address you keep until you release it.
- **Use when:** You need a fixed public IP that survives instance stop/start.
- **Cost:** Hourly, like every public IPv4 address.
- **Gotchas:** Charged even when not attached to anything.

### ENI (network interface)
*Scope: AZ (lives in a subnet)*
- **What:** Virtual network card with private IP(s), security groups and a MAC address.
- **Use when:** Move an IP between instances for failover; instances on two networks.
- **Cost:** Free.
- **Gotchas:** Bound to one AZ.

## Gateways

### Internet gateway
*Scope: VPC (one per VPC)*
- **What:** Connects a VPC to the internet and translates public IPs to private IPs one-to-one.
- **Use when:** Any subnet that must be reachable from the internet needs a route to it.
- **Cost:** Free (pay for data transfer).
- **Gotchas:** One per VPC. Holds no IPs itself. Horizontally scaled, no bandwidth limit.

### Egress-only internet gateway
*Scope: VPC*
- **What:** Outbound-only internet access for IPv6.
- **Use when:** "IPv6 instances need outbound access but no inbound."
- **Cost:** Free (data transfer).
- **Gotchas:** IPv6 has no NAT because all IPv6 addresses are public, so this plays NAT's role.

### NAT gateway
*Scope: AZ (in a public subnet)*
- **What:** Lets private-subnet instances start outbound internet connections.
- **Use when:** "Private instances need to download patches or call external APIs."
- **Cost:** Per hour + per GB processed.
- **Gotchas:** Lives in a public subnet. One per AZ for high availability. No security group. Drops unsolicited inbound traffic.

### NAT instance
*Scope: AZ (EC2 in a public subnet)*
- **What:** A self-managed EC2 instance doing NAT.
- **Use when:** Legacy setups, or cheapest possible option.
- **Cost:** EC2 cost.
- **Gotchas:** Disable the source/destination check. You handle HA, scaling and patching.

### Virtual private gateway
*Scope: VPC (attaches to one VPC)*
- **What:** AWS's end of a Site-to-Site VPN or Direct Connect, attached to one VPC.
- **Use when:** VPN or Direct Connect to a single VPC.
- **Cost:** Free (VPN billed separately).
- **Gotchas:** One VPC only. Use a Transit Gateway to reach many VPCs.

### Customer gateway
*Scope: Region*
- **What:** An AWS resource describing your on-premises VPN device.
- **Use when:** Required for every Site-to-Site VPN.
- **Cost:** Free.
- **Gotchas:** Just configuration: your device's public IP and BGP ASN.

## Private access

### Gateway endpoint
*Scope: VPC (route table entries, same region)*
- **What:** Route table target that gives private access to S3 and DynamoDB.
- **Use when:** "Private S3 access at no cost"; cutting NAT costs for S3 traffic.
- **Cost:** Free.
- **Gotchas:** S3 and DynamoDB only. Not usable from on-premises or peered VPCs. Same region only.

### Interface endpoint (PrivateLink)
*Scope: VPC (an ENI in each chosen AZ)*
- **What:** A network interface with a private IP that leads to an AWS service (SQS, KMS, Secrets Manager...).
- **Use when:** "Private access to AWS services without a NAT gateway."
- **Cost:** Per endpoint per AZ per hour + per GB.
- **Gotchas:** Has a security group. Private DNS makes the normal hostname resolve to it. Reachable from on-premises.

### Endpoint service (PrivateLink)
*Scope: Region (behind an NLB)*
- **What:** Exposes your own service, behind an NLB or GWLB, to other VPCs or accounts.
- **Use when:** "SaaS provider needs private connectivity to customers"; overlapping CIDRs.
- **Cost:** Per hour + per GB (paid by consumer).
- **Gotchas:** One-way: consumers call you, you can't reach them. You approve which accounts connect.

## Security

### Security group
*Scope: VPC (applied to ENIs)*
- **What:** Stateful allow-list attached to a resource's network interface.
- **Use when:** Instance-level access control; "allow only from the ALB's security group."
- **Cost:** Free.
- **Gotchas:** Allow rules only, no deny. Replies are auto-allowed. Several groups on one resource combine their rules.

### NACL
*Scope: VPC (applied to subnets)*
- **What:** Stateless allow/deny rules at the subnet boundary.
- **Use when:** "Block a specific IP range."
- **Cost:** Free.
- **Gotchas:** Rules checked in number order, first match wins. Allow ephemeral ports 1024-65535 for replies. A new custom NACL denies everything.

### Network Firewall
*Scope: VPC (endpoint in each AZ)*
- **What:** Managed stateful firewall with deep packet inspection, intrusion prevention and domain filtering.
- **Use when:** "Outbound traffic only to approved domains"; centralized inspection across VPCs.
- **Cost:** Per endpoint-hour + per GB (hundreds per month per AZ).
- **Gotchas:** Needs its own subnet and route table changes to steer traffic through it.

### WAF
*Scope: Region (ALB, API Gateway); Global (CloudFront)*
- **What:** Layer 7 filtering in front of CloudFront, ALB, API Gateway or AppSync.
- **Use when:** SQL injection, XSS, bad bots, rate limiting, blocking countries or IPs.
- **Cost:** Per web ACL + rule + request (bundled in CloudFront flat-rate plans).
- **Gotchas:** Can't attach directly to EC2. Put an ALB or CloudFront in front.

### Shield
*Scope: Global*
- **What:** DDoS protection. Standard is free and automatic. Advanced adds a response team and cost protection.
- **Use when:** "DDoS attack", "DDoS response team", "cost protection".
- **Cost:** Standard free; Advanced is a paid subscription.
- **Gotchas:** Advanced covers CloudFront, Route 53, ALB, Global Accelerator and Elastic IPs.

### Firewall Manager
*Scope: Organization (policies per region)*
- **What:** Central management of WAF rules, Shield Advanced, security groups, Network Firewall and DNS Firewall across every account in AWS Organizations.
- **Use when:** "Enforce the same firewall rules across many accounts"; auto-protect new resources as they're created.
- **Cost:** Per policy per region (plus the underlying WAF, Shield, etc.).
- **Gotchas:** Requires AWS Organizations and AWS Config enabled. It manages other services' rules; it isn't a firewall itself.

### Session Manager
*Scope: Region*
- **What:** Shell access to instances without SSH keys, a bastion host or open ports.
- **Use when:** "Secure admin access without a bastion."
- **Cost:** Free.
- **Gotchas:** Needs the SSM agent and an IAM role. Private instances need VPC endpoints or NAT to reach SSM.

## Connectivity

### VPC peering
*Scope: between two VPCs (any region or account)*
- **What:** Private one-to-one link between two VPCs, any account or region.
- **Use when:** Connect a few VPCs simply and cheaply.
- **Cost:** No hourly fee, data transfer only.
- **Gotchas:** Not transitive. CIDRs can't overlap. Add routes in both VPCs.

### Transit Gateway
*Scope: Region (peer TGWs across regions)*
- **What:** Regional hub connecting VPCs, VPNs and Direct Connect with transitive routing.
- **Use when:** "Hundreds of VPCs", "hub-and-spoke", "one VPN for many VPCs".
- **Cost:** Per attachment-hour + per GB.
- **Gotchas:** Share across accounts with RAM. Separate route tables segment traffic. Peer TGWs across regions.

### Site-to-Site VPN
*Scope: Region (on a VGW or TGW)*
- **What:** Encrypted IPsec tunnels over the internet between on-premises and AWS.
- **Use when:** "Set up quickly", "encrypted over the internet", backup for Direct Connect.
- **Cost:** Per connection-hour + data transfer.
- **Gotchas:** Two tunnels per connection, so configure both. About 1.25 Gbps per tunnel.

### Client VPN
*Scope: Region (associated with VPC subnets)*
- **What:** Managed OpenVPN-based access for individual users.
- **Use when:** "Remote employees need access to resources in a VPC."
- **Cost:** Per subnet association-hour + per connection-hour.
- **Gotchas:** Authenticates with AD, SAML SSO or certificates. Split tunnel is optional.

### Direct Connect
*Scope: Direct Connect location (tied to a region)*
- **What:** Dedicated private physical link from on-premises to AWS, 1-100 Gbps.
- **Use when:** "Consistent performance", "dedicated connection", large ongoing transfers.
- **Cost:** Port-hour + data transfer out (lower rates than internet).
- **Gotchas:** Weeks to provision. Not encrypted by default (add VPN or MACsec). HA means 2 connections at 2 locations.

### Direct Connect Gateway
*Scope: Global*
- **What:** Lets one Direct Connect connection reach VPCs in multiple regions.
- **Use when:** Multi-region VPC access over Direct Connect.
- **Cost:** Free.
- **Gotchas:** Works with virtual private gateways or Transit Gateways.

## Edge & DNS

### CloudFront
*Scope: Global (edge locations)*
- **What:** Global CDN with caching, TLS and edge functions.
- **Use when:** Speed up content worldwide; S3 static site with OAC.
- **Cost:** 1 TB/month free on pay-as-you-go, or flat-rate plans.
- **Gotchas:** ACM certificate must be in us-east-1. Use OAC to keep the S3 bucket private.

### Global Accelerator
*Scope: Global*
- **What:** Two static anycast IPs that route over AWS's network to regional endpoints.
- **Use when:** Non-HTTP traffic (TCP/UDP), static IPs, fast regional failover.
- **Cost:** Hourly fee + per GB.
- **Gotchas:** No caching. That's CloudFront's job.

### Route 53
*Scope: Global*
- **What:** Managed DNS, domain registration, health checks and routing policies.
- **Use when:** DNS for your domains, plus domain registration and health checks.
- **Cost:** Per hosted zone + per query (alias queries to AWS resources are free).
- **Gotchas:** Global. Alias records work at the zone apex; CNAMEs can't.

### Route 53 record types
*Scope: hosted zone (public, or private for associated VPCs)*
- **A**: name to IPv4 address
- **AAAA**: name to IPv6 address
- **CNAME**: name to another name (not at the zone apex)
- **Alias**: Route 53 extension pointing to an AWS resource (ALB/NLB, CloudFront, API Gateway, S3 website, Global Accelerator, VPC endpoint, another record); works at the apex
- **MX**: mail servers
- **TXT**: text, e.g. domain verification, SPF/DKIM
- **NS**: the zone's name servers
- **SOA**: zone authority info
- **CAA**: which certificate authorities may issue certificates
- **SRV / PTR**: service locations / reverse DNS
- **Use when:** "Point example.com (no www) to an ALB" = alias A record. "Verify domain ownership" = TXT. "Route email" = MX.
- **Cost:** Per hosted zone + per query; alias queries to AWS resources are free.
- **Gotchas:** CNAMEs can't be used at the zone apex or alongside other records for the same name; alias records can. Alias can't point to an EC2 instance's DNS name. TTL controls how long resolvers cache an answer (alias records use the target's TTL). Private hosted zones only resolve inside the VPCs you associate.

### Route 53 routing policies & health checks
*Scope: Global (set per record)*
- **Simple**: one record (multiple values returned randomly); no health checks
- **Weighted**: split by weights you set, e.g. 90/10
- **Latency**: region with the lowest latency for the user
- **Failover**: primary while healthy, secondary when its health check fails
- **Geolocation**: by user's continent, country or US state
- **Geoproximity**: by distance, with a bias to grow or shrink a region's share
- **Multivalue answer**: up to 8 healthy records at random
- **IP-based**: by the user's IP range (CIDR blocks you define)
- **Use when:** "Canary or gradual shift" = weighted. "Fastest response" = latency. "Backup site" = failover. "Users in country X must go to Y" = geolocation. "Shift traffic toward a region" = geoproximity. "Return several healthy IPs" = multivalue.
- **Cost:** Health checks per check per month (more for fast interval or string matching); traffic flow per policy record.
- **Gotchas:** Health checks: endpoint checks (HTTP/HTTPS/TCP from global checkers, healthy if over 18% report healthy, optional string matching), calculated checks (combine others), and CloudWatch alarm checks (for private resources). Alias records can use "evaluate target health" instead. If every record is unhealthy, Route 53 returns them all (fail-open). Geolocation needs a default record. Geoproximity uses traffic flow. Low TTLs mean faster failover. Policies can be nested, e.g. latency between regions with failover inside each.

## Load balancing & APIs

### ALB
*Scope: Region (in a VPC, 2+ AZs)*
- **What:** Layer 7 load balancer with path, host and header routing.
- **Use when:** HTTP(S) apps, microservices, containers.
- **Cost:** Hourly + usage (LCUs).
- **Gotchas:** Targets EC2, IPs, Lambda, containers. Supports Cognito/OIDC login. No static IP.

### NLB
*Scope: Region (in a VPC, static IP per AZ)*
- **What:** Layer 4 TCP/UDP/TLS load balancer with very low latency.
- **Use when:** Static IP per AZ, millions of requests/sec, PrivateLink provider.
- **Cost:** Hourly + usage (NLCUs).
- **Gotchas:** Preserves client IP. Can use Elastic IPs.

### Gateway Load Balancer
*Scope: Region (in a VPC)*
- **What:** Sends traffic through fleets of third-party appliances (firewalls, IDS).
- **Use when:** "Deploy third-party security appliances transparently."
- **Cost:** Hourly + usage (GLCUs).
- **Gotchas:** Uses the GENEVE protocol on port 6081.

### API Gateway
*Scope: Region (edge-optimized uses CloudFront)*
- **What:** Managed API front door: auth, throttling, API keys, caching.
- **Use when:** Serverless REST APIs, per-client throttling, usage plans.
- **Cost:** Per request (+ cache).
- **Gotchas:** About 29-30 second integration timeout, 10 MB payload limit.

## Monitoring

### VPC Flow Logs
*Scope: VPC, subnet or ENI*
- **What:** Records metadata about IP traffic for a VPC, subnet or network interface.
- **Use when:** Troubleshoot connectivity; security analysis.
- **Cost:** CloudWatch Logs or S3 storage costs.
- **Gotchas:** Metadata only, no packet contents. Shows ACCEPT or REJECT.

### Reachability Analyzer
*Scope: Region*
- **What:** Checks whether a network path exists between two resources and what blocks it.
- **Use when:** "Why can't A reach B?"
- **Cost:** Per analysis.
- **Gotchas:** Analyzes configuration; it doesn't send real packets.
