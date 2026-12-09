# Networking: VPC, Hybrid, Load Balancing, DNS & Edge

## 1. VPC fundamentals

- A VPC is **Regional**; subnets are **AZ-scoped**. CIDR size between **/16 and /28**. You can add secondary CIDRs.
- **5 IPs reserved** per subnet: network (.0), VPC router (.1), DNS (.2), future (.3), broadcast (last). A /28 = 16 − 5 = **11 usable**. A /24 = 251.
- **Public subnet** = route table has `0.0.0.0/0 → Internet Gateway`. Instances also need a public IP/EIP.
- **Private subnet** = no route to IGW. Outbound internet via **NAT Gateway** in a public subnet.
- **Isolated subnet** = no route to the internet at all (not even NAT): for the most sensitive tiers, reaching AWS services only through VPC endpoints.
- **Internet Gateway (IGW)**: one per VPC, horizontally scaled, HA, free.
- **Egress-only Internet Gateway**: **IPv6 outbound only** (the IPv6 equivalent of NAT).
- **CIDR planning**: a /16 VPC with /24 subnets is a common default. Leave room to grow and avoid ranges that overlap with on-prem or other VPCs you might connect.

### NAT Gateway vs NAT Instance

| | NAT Gateway | NAT Instance |
|---|---|---|
| Managed | Yes, AWS | You (EC2) |
| HA | Within **one AZ** → deploy **one per AZ** for resilience | Script it yourself |
| Bandwidth | 5 Gbps, auto scales to 100 Gbps | Instance-size dependent |
| Security groups | **No SGs** (use NACLs) | Yes |
| Special config | None | **Disable source/destination check** |
| Bastion use | No | Yes |

**Exam trap:** "Instances in private subnets in AZ-b lost internet when AZ-a failed" → NAT Gateway was only in AZ-a; create one per AZ and route each AZ's private subnets to its local NAT.

### Security Groups vs NACLs (always tested)

| | Security Group | Network ACL |
|---|---|---|
| Level | **Instance / ENI** | **Subnet** |
| State | **Stateful** (return traffic auto-allowed) | **Stateless** (must allow return traffic, i.e., **ephemeral ports 1024–65535**) |
| Rules | **Allow only** | **Allow and Deny** |
| Evaluation | All rules evaluated | **In number order, first match wins** |
| Default | Deny all inbound, allow all outbound | Default NACL allows all; custom NACL denies all |
| Reference other groups | **Yes** (e.g., allow DB SG from App SG) | No, CIDRs only |

- "**Block a specific IP address**" → **NACL deny rule** (SGs can't deny). For HTTP apps, AWS **WAF** IP set on ALB/CloudFront is also valid.
- Best practice tiering: ALB SG allows 443 from 0.0.0.0/0 → App SG allows from ALB SG → DB SG allows 3306 from App SG.

## 2. Connecting VPCs and services

### VPC Endpoints (private access to AWS services, no IGW/NAT)

| | Gateway Endpoint | Interface Endpoint (PrivateLink) |
|---|---|---|
| Services | **Only S3 and DynamoDB** | Most AWS services (and S3 too), SaaS, your own services |
| How | Entry in **route table** (prefix list) | **ENI with private IP** in your subnet; DNS name |
| Cost | **Free** | Hourly + per GB |
| Access from on-prem/peered VPC | No | **Yes** (via VPN/DX) |
| Security | Endpoint policy | Endpoint policy + **security groups** |

- "Instances in a private subnet must access S3 **without traversing the internet**, lowest cost" → **Gateway endpoint**.
- "On-premises servers over Direct Connect need private access to S3" → **Interface endpoint** for S3.
- Bucket policies can restrict with `aws:SourceVpce` / `aws:SourceVpc`.

### VPC Peering

- 1:1 private connection; cross-account and **cross-Region** OK.
- **Not transitive** (A↔B and B↔C does NOT give A↔C). **No overlapping CIDRs.**
- Must update **route tables on both sides**. No edge-to-edge routing (can't use peer's IGW/NAT/VPN).
- Good for a **few** VPCs.

### Transit Gateway (TGW)

- **Hub-and-spoke**, **transitive** routing for thousands of VPCs + VPN + Direct Connect Gateway.
- Regional; **inter-Region peering** between TGWs. Share across accounts with **RAM**.
- TGW route tables allow segmentation (e.g., dev can't reach prod).
- **ECMP** over multiple Site-to-Site VPN tunnels → increase VPN bandwidth beyond 1.25 Gbps.
- Supports **multicast**.
- Keywords: "many VPCs", "simplify mesh of peering", "transitive" → TGW.

### PrivateLink (endpoint services)

- Expose **your service** in one VPC to many consumer VPCs/accounts **privately**, without peering or overlapping-CIDR worries.
- Provider side: **Network Load Balancer** (or GWLB). Consumer side: interface endpoint.
- Keywords: "SaaS provider", "expose an application to hundreds of customer VPCs", "overlapping CIDRs" → PrivateLink.

## 3. Hybrid connectivity

| | Site-to-Site VPN | Direct Connect (DX) |
|---|---|---|
| Path | Over **public internet**, IPsec encrypted | **Private dedicated** fiber via DX location |
| Setup time | Minutes | **Weeks to months** |
| Bandwidth | **1.25 Gbps per tunnel**, 2 tunnels per connection (ECMP via TGW for more) | Dedicated: **1, 10, 100, 400 Gbps**. Hosted (partner): 50 Mbps–25 Gbps |
| Encryption | Yes | **Not by default**: use **MACsec** (L2) or **VPN over DX** |
| Latency | Variable | Consistent |

- VPN parts: **Virtual Private Gateway (VGW)** or **TGW** on AWS side; **Customer Gateway (CGW)** on your side. Static or **BGP** routing.
- **Accelerated VPN**: VPN via Global Accelerator edge for better performance.
- **VPN CloudHub**: multiple branch offices communicate via a VGW (hub-and-spoke over VPN).
- **Client VPN**: OpenVPN-based, for individual users' laptops.
- DX **Virtual Interfaces (VIFs)**: **Private VIF** (to VPC), **Public VIF** (to public AWS services like S3), **Transit VIF** (to TGW via DX Gateway).
- **Direct Connect Gateway**: one DX connection to VPCs in **multiple Regions**/accounts.
- **Link Aggregation Group (LAG)**: bundles several DX connections at one location into one logical link for more bandwidth.
- **DX resiliency**: maximum = 2 DX locations × 2 connections each. **Cost-effective backup = Site-to-Site VPN**.
- **Exam combos:** "need connection quickly AND long-term dedicated" → VPN now, DX later. "DX must be encrypted" → VPN over DX (or MACsec on dedicated). "Cheapest backup for DX" → VPN.

## 4. Elastic Load Balancing

| | ALB | NLB | GWLB | CLB |
|---|---|---|---|---|
| Layer | **7** (HTTP/HTTPS/gRPC/WebSocket) | **4** (TCP/UDP/TLS) | **3** (IP packets, **GENEVE port 6081**) | Legacy |
| Routing | **Path, host, header, query string, method, source IP** | Port | Transparent | — |
| Static IP | No (DNS name only). Put **Global Accelerator** in front for static IPs | **Yes, one static/Elastic IP per AZ** | — | — |
| Performance | Good | **Millions of req/s, ultra-low latency** | — | — |
| Targets | Instances, IPs, **Lambda**, containers | Instances, IPs, **ALB** | Appliances | Instances |
| Client IP | `X-Forwarded-For` header | **Preserved** | Preserved | — |
| Special | Auth (**Cognito / OIDC**), redirects, fixed responses, SNI multi-cert | **PrivateLink** provider, TLS termination, SNI | Insert **third-party firewalls / IDS/IPS** | — |

- **Cross-zone load balancing**: ALB **on** by default (no charge). NLB/GWLB **off** by default (inter-AZ data charges if on).
- **Sticky sessions**: cookies (ALB: duration-based or app cookie). Can cause imbalance.
- **Deregistration delay** (connection draining): default 300 s, let in-flight requests finish.
- **SNI**: multiple TLS certs (multiple domains) on one ALB/NLB listener. Certificates from **ACM**.
- **Slow start mode** (ALB): ramp up traffic to new targets.
- Keywords: "**microservices routing by URL path**" → ALB. "**Static IP / whitelisting by firewall**" → NLB (or ALB + Global Accelerator). "**UDP / gaming / IoT TCP**" → NLB. "**Third-party virtual appliances**" → GWLB.

## 5. Route 53

**Record basics:** A, AAAA, CNAME, MX, TXT, NS, SOA... **CNAME can't be at zone apex** (example.com). **Alias record** can: points to ELB, CloudFront, S3 website, API Gateway, another record; **free queries**; native health awareness. Alias records don't take a TTL you set: they use the target's TTL.

**Routing policies (memorize):**

| Policy | Behavior | Use |
|---|---|---|
| **Simple** | One record, may return multiple values (random), no health checks | Single resource |
| **Weighted** | % split by weight | **Canary / blue-green**, A/B testing |
| **Latency** | Route to the Region with lowest latency for the user | Global app, performance |
| **Failover** | Primary/secondary with **health check** | **Active-passive DR** |
| **Geolocation** | By user's **continent/country/state** | **Compliance, localization, licensing restrictions**. Needs a default record |
| **Geoproximity** | By distance with a **bias** to grow/shrink a region (Traffic Flow) | Shift traffic between Regions gradually |
| **Multivalue answer** | Up to 8 healthy records returned | **Client-side load balancing with health checks** (not a replacement for ELB) |
| **IP-based** | Based on client **CIDR** | Route specific ISPs/networks |

- **Health checks**: endpoint (HTTP/HTTPS/TCP), **calculated** (combine children), **CloudWatch alarm** based (for **private** resources, because health checkers are on the internet).
- **Route 53 Resolver**: **Inbound endpoint** = on-prem resolves AWS private hosted zone names. **Outbound endpoint** + forwarding rules = AWS resolves on-prem domain names.
- **Private hosted zones**: DNS within associated VPCs (needs `enableDnsHostnames` and `enableDnsSupport`).
- Domain registrar ≠ DNS host; you can register elsewhere and host in Route 53 (update NS records).

## 6. Edge services

### CloudFront (CDN)

- Caches at **edge locations** (hundreds). Origins: S3, ALB, EC2, API Gateway, any HTTP server, MediaStore.
- **Regional edge caches** sit between edge locations and the origin (bigger, fewer); **Origin Shield** adds one more central caching layer to cut origin load further.
- **Origin Access Control (OAC)** (replaces OAI): make S3 bucket private, only CloudFront can read.
- **Signed URLs** (one file) vs **Signed Cookies** (many files, e.g., premium subscriber area).
- **Geo restriction** (allow/block countries).
- **Origin groups / origin failover**: primary + secondary origin for HA.
- **Field-level encryption**: encrypt specific form fields at the edge.
- **Cache behaviors** per path pattern; TTLs; cache invalidations (cost). Cache key can include headers, cookies and query strings: include fewer to raise the cache hit ratio.
- **CloudFront Functions** (lightweight JS, sub-ms, viewer request/response, header manipulation, URL rewrites; cheaper) vs **Lambda@Edge** (Node/Python, longer, network access, origin request/response too).
- Supports HTTP/2, HTTP/3 and WebSockets; compression cuts transfer.
- **Price classes** limit which edge locations serve (and bill) your distribution.
- Integrates with **WAF** and **Shield** (Standard is free; **Shield Advanced** = DDoS response team + cost protection).
- For **dynamic content**, CloudFront still helps (TLS termination at the edge, AWS backbone).

### Global Accelerator

- Gives **2 static anycast IPs** worldwide; routes over the **AWS backbone** to ALB/NLB/EC2/EIP endpoints in one or more Regions.
- **TCP and UDP**, **non-HTTP** use cases (gaming, IoT, VoIP), **fast regional failover** (no DNS caching issues), traffic dials and endpoint weights.
- **Doesn't cache.** Shield Standard protection is included.

**CloudFront vs Global Accelerator:** cacheable HTTP content → CloudFront. Static IPs, UDP/TCP, deterministic fast failover, non-HTTP → Global Accelerator.

## 7. API Gateway (often grouped with networking)

- Types: **REST API** (most features: API keys, usage plans, caching, request validation, WAF), **HTTP API** (cheaper, faster, JWT/OIDC auth, fewer features), **WebSocket API** (real-time two-way: chat).
- Endpoint types: **Edge-optimized** (via CloudFront, global clients), **Regional**, **Private** (only from VPC via interface endpoint).
- **Throttling**: account default 10,000 rps / 5,000 burst; per-stage/method limits; **usage plans + API keys** for per-customer quotas (→ **429 Too Many Requests**).
- **Caching** at stage level (REST), TTL default 300 s.
- Auth: **IAM**, **Cognito user pools**, **Lambda authorizers**.
- Integrations: Lambda, HTTP, **AWS service** (e.g., put directly to SQS/Kinesis/DynamoDB), VPC Link (private NLB/ALB).

## 8. Monitoring and troubleshooting network

- **VPC Flow Logs**: IP traffic metadata (ACCEPT/REJECT) for VPC/subnet/ENI → CloudWatch Logs, S3, or Firehose. Doesn't capture packet contents.
- **Traffic Mirroring**: copy actual packets for inspection.
- **Reachability Analyzer**: tests path config between two endpoints without sending packets.
- **Network Firewall**: managed stateful firewall at VPC level (domain filtering, IPS). Centralize in inspection VPC with TGW.
- **Network Access Analyzer**: identify unintended network access.
- **CloudWatch metrics**: NetworkIn/Out, NetworkPacketsIn/Out per instance; ELB, NAT Gateway and VPN have their own metrics.

## 9. Data transfer cost hints

- Inbound to AWS: free. Within same AZ via private IP: free. **Cross-AZ**: charged both ways. Cross-Region: charged. Out to internet: charged (CloudFront often cheaper than direct).
- Use private IPs and **gateway endpoints** to cut NAT Gateway processing charges (NAT GW charges per GB; S3 traffic through NAT is a common hidden cost).
- Consolidate several apps behind **one ALB** with host/path rules instead of one load balancer each.
- Peering has no hourly fee; Transit Gateway charges per attachment-hour and per GB, so it costs more for a handful of VPCs and pays off as the mesh grows.
- Rough prices for all of these are in 09-cost-billing.md.

**Small-business lens:** For a startup VPC: 2 AZs, public subnets for ALB, private subnets for apps, **S3/DynamoDB gateway endpoints** (free, and they cut NAT costs), and consider one NAT GW to save money in dev while accepting less AZ resilience. CloudFront in front of everything.

---

# Practice Questions — Networking

**Q1.** EC2 instances in a private subnet must download patches from the internet but not be reachable from the internet. With the least operational overhead, what do you use?
A) Internet gateway + public IPs  B) NAT Gateway in a public subnet  C) NAT instance  D) Egress-only IGW

**Q2.** A security team needs to block traffic from one malicious IP address to all instances in a subnet. What's the solution?
A) Security group deny rule  B) NACL deny rule  C) Route table blackhole  D) IAM policy

**Q3.** An app in a private subnet uploads terabytes to S3, and NAT Gateway charges are high. What's the most cost-effective fix?
A) Interface endpoint for S3  B) Gateway endpoint for S3  C) NAT instance  D) Direct Connect

**Q4.** A company has 50 VPCs across accounts and needs full connectivity plus a shared on-prem VPN. What's the simplest option?
A) VPC peering mesh  B) Transit Gateway  C) PrivateLink  D) VPN CloudHub

**Q5.** A SaaS company must expose its API privately to hundreds of customer VPCs, many of which have overlapping CIDRs. What should it use?
A) VPC peering  B) Transit Gateway  C) PrivateLink with an NLB  D) Public ALB

**Q6.** A company needs a consistent, high-bandwidth private connection to AWS, and its data must be encrypted in transit. What's the solution?
A) Direct Connect alone  B) Site-to-Site VPN over Direct Connect (or MACsec)  C) Client VPN  D) CloudFront

**Q7.** A company needs connectivity to AWS this week and plans a long-term dedicated link. What should it do?
A) Order Direct Connect only  B) Site-to-Site VPN now, Direct Connect later  C) VPC peering  D) Snowball

**Q8.** Customers must whitelist the application's IP addresses in their firewalls, and the app uses TCP on a custom port. Which load balancer?
A) ALB  B) NLB with Elastic IPs  C) CLB  D) GWLB

**Q9.** Microservices need routing so that /orders goes to one target group and /users goes to another. Which load balancer?
A) NLB  B) ALB with path-based routing  C) GWLB  D) Route 53 weighted

**Q10.** All VPC traffic must pass through a fleet of third-party firewall appliances. Which load balancer?
A) ALB  B) NLB  C) Gateway Load Balancer  D) CLB

**Q11.** A company wants to send 10% of traffic to a new version of the app in another stack. Which Route 53 policy?
A) Failover  B) Weighted  C) Latency  D) Geolocation

**Q12.** Content must only be served to users in Germany because of licensing. Which Route 53 policy (or feature)?
A) Latency  B) Geolocation (or CloudFront geo restriction)  C) Weighted  D) Multivalue

**Q13.** Users on-prem must resolve names in a Route 53 private hosted zone. What enables this?
A) Outbound Resolver endpoint  B) Inbound Resolver endpoint  C) Public hosted zone  D) DHCP options set

**Q14.** A multiplayer game uses UDP and needs static IPs plus fast failover between Regions. Which service?
A) CloudFront  B) Global Accelerator  C) Route 53 latency  D) ALB

**Q15.** An S3 bucket serving static content should only be readable through CloudFront. What should you configure?
A) Bucket public read  B) Origin Access Control + bucket policy  C) Signed URLs only  D) VPC endpoint

**Q16.** Premium users need access to many protected video files via CloudFront. What should you use?
A) Signed URLs  B) Signed cookies  C) OAC  D) Geo restriction

**Q17.** A Route 53 health check must monitor an application that only has a private IP. How?
A) HTTP health check to the private IP  B) Health check based on a CloudWatch alarm  C) Multivalue routing  D) Not possible

**Q18.** You need to analyze which connections to an instance are being rejected. What should you use?
A) CloudTrail  B) VPC Flow Logs  C) AWS Config  D) X-Ray

## Answers

1. **B.** A managed NAT Gateway allows outbound-only internet access.
2. **B.** Security groups can't deny; NACLs can.
3. **B.** A gateway endpoint is free and removes NAT data processing charges.
4. **B.** Transit Gateway gives transitive hub-and-spoke routing.
5. **C.** PrivateLink handles overlapping CIDRs and is one-way and private.
6. **B.** Direct Connect isn't encrypted by default.
7. **B.** Direct Connect takes weeks to provision.
8. **B.** An NLB gives you static IPs per AZ.
9. **B.** ALB supports path-based rules.
10. **C.** GWLB is built for third-party appliances.
11. **B.** Weighted routing splits traffic by percentage.
12. **B.** Geolocation routes by the user's location.
13. **B.** Inbound endpoints let on-prem resolvers query Route 53.
14. **B.** Global Accelerator handles UDP, static anycast IPs, and fast failover.
15. **B.** OAC plus a bucket policy restricts reads to CloudFront.
16. **B.** Signed cookies cover many files. Signed URLs are per file.
17. **B.** Route 53 health checkers run on the internet, so use a CloudWatch alarm-based health check.
18. **B.** VPC Flow Logs show ACCEPT/REJECT records.
