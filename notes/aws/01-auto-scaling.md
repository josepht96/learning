# EC2 Auto Scaling Deep Dive

This guide goes deep on the question types you missed: how an Auto Scaling group (ASG) gets triggered, what metrics drive it, and which kind of scaling fits which scenario.

## 1. The mental model

An ASG has three numbers: **Min ≤ Desired ≤ Max**. Every scaling mechanism does the same thing: it **changes Desired capacity**, or for scheduled actions it can also change Min and Max. The ASG then launches or terminates instances until the running count matches Desired.

> **Exam trick:** if a question says "the ASG isn't scaling out even though CPU is at 95%", check whether **Desired is already at Max**. Scaling can never go past Max.

What an ASG needs:

- A **launch template** (preferred) or a launch configuration (legacy; deprecated, and new accounts can't create them). Only launch templates support mixed instance types, Spot + On-Demand mixes, multiple versions, and newer features.
- **Subnets / AZs.** The ASG spreads instances evenly across AZs.
- Optional: a **load balancer target group**, health check settings, and scaling policies.

## 2. The scaling types (memorize this table)

| Type | Trigger | When the exam wants it |
|---|---|---|
| **Maintain fixed count** | Health checks | "Always keep 4 instances running; replace any that fail" → Min = Desired = Max |
| **Manual** | You change Desired | One-off changes |
| **Scheduled** | Date/time (one-time or cron) | **Known, predictable** load: "every weekday at 8 AM traffic spikes", "Black Friday on Nov 27" |
| **Dynamic: Target tracking** | Keep a metric at a target value | **Default best answer.** "Keep average CPU at 50%", "keep requests per target at 1,000" |
| **Dynamic: Step scaling** | CloudWatch alarm + step sizes | Different responses for **different breach sizes**: +1 at 60% CPU, +3 at 80% |
| **Dynamic: Simple scaling** | CloudWatch alarm, one adjustment, then **cooldown** | Legacy. Rarely the right answer, but know that it waits for the cooldown |
| **Predictive** | ML forecast from history | **Recurring/cyclical** patterns, and when you need capacity **before** the load arrives because instances take a long time to boot |

### Target tracking scaling (the most important one)

- It works like a **thermostat**: you pick a metric and a target value, and AWS creates and manages the CloudWatch alarms for you. **Don't edit those alarms.**
- **Predefined metrics** (memorize all four):
    - `ASGAverageCPUUtilization`
    - `ASGAverageNetworkIn`
    - `ASGAverageNetworkOut`
    - `ALBRequestCountPerTarget` (requests per target in the ALB target group)
- **Custom metrics** work too, as long as they move **proportionally** with capacity (adding instances lowers the metric). Metric math is supported.
- It scales out **aggressively** and scales in **gradually**.
- You can **disable scale-in** on the policy, for example to let another policy or a person handle scale-in.
- You can have **multiple target tracking policies** (say, one on CPU and one on requests). The ASG scales **out if any policy says to** and scales **in only if all policies agree**.

### Step scaling

- You create the **CloudWatch alarm** yourself (for example CPU > 60%).
- **Step adjustments** set the response for each breach size:
    - 60–70% → add 1
    - 70–85% → add 2
    - \>85% → add 4
- It **keeps responding to alarms while a scaling activity is in progress** (unlike simple scaling) and uses **instance warmup**, not cooldowns.
- Exam phrase: *"scale in proportion to the size of the breach"* or *"different amounts depending on how high CPU goes"* → **step scaling**.

### Simple scaling

- One alarm, one adjustment, and then it **waits for the cooldown period (default 300 seconds)** before reacting again.
- It ignores alarms during the cooldown, which makes it slow when load is spiking.
- If a question describes "**the ASG waits for the cooldown before scaling again**", it's describing simple scaling.

### Adjustment types (used by step and simple scaling)

- `ChangeInCapacity`: add or remove N instances.
- `ExactCapacity`: set Desired to exactly N.
- `PercentChangeInCapacity`: change by a percentage, with `MinAdjustmentMagnitude` to guarantee at least N instances.

### Scheduled scaling

- **One-time** or **recurring** (cron expression), with an optional time zone.
- Can set **Min, Max, and/or Desired**.
- Typical use: raise Min to 10 at 7:45 AM on weekdays and drop it back to 2 at 7 PM.
- Exam phrase: *"predictable"*, *"known in advance"*, *"every Monday morning"* → scheduled. (Predictive is also correct for recurring patterns; see below.)

### Predictive scaling

- Uses machine learning on **historical** CloudWatch data. It needs at least **24 hours** of history and uses up to 14 days.
- **Forecasts 48 hours ahead** and launches capacity **in advance** of the forecast.
- Modes: **Forecast only** (try it safely and evaluate) vs **Forecast and scale**.
- Metric pairs: CPU, Network In/Out, ALB request count, or custom.
- Best for: **daily or weekly cyclical traffic** and **apps with long initialization times**.
- Usually **combined with dynamic scaling**: predictive sets the baseline and target tracking handles surprises.
- Exam keywords: *"recurring patterns"*, *"application takes a long time to initialize"*, *"provision capacity before the load arrives"*, *"without manually defining schedules"*.

### Scheduled vs predictive: how to choose

- You **know** the exact times (a sale event, business hours) → **Scheduled**.
- The pattern is **recurring but you don't want to manage schedules**, or it **shifts gradually** → **Predictive**.

## 3. Metrics to know cold

- **EC2 basic monitoring** reports every **5 minutes**. **Detailed monitoring** reports every **1 minute** (paid). Enable detailed monitoring so the ASG reacts faster.
- **There is no built-in memory or disk utilization metric for EC2.** To scale on memory, install the **CloudWatch agent**, publish a custom metric, and use it in target tracking or step scaling.
- `ALBRequestCountPerTarget` is the best metric for **web tier** scaling on request load.
- **Scaling on an SQS queue (classic exam question):**
    - Don't scale on `ApproximateNumberOfMessagesVisible` alone, because it doesn't scale proportionally with capacity.
    - Calculate a **backlog per instance** custom metric: `ApproximateNumberOfMessagesVisible / InService instances`.
    - Set a target tracking policy where **target = acceptable latency ÷ processing time per message**. Example: 10 s acceptable latency ÷ 0.1 s per message = target backlog of 100 per instance.
- **ASG group metrics** (`GroupDesiredCapacity`, `GroupInServiceInstances`, and so on) are for visibility, not usually for triggering scaling.

## 4. Cooldowns vs instance warmup

| Concept | Applies to | Purpose |
|---|---|---|
| **Cooldown** (default 300 s) | **Simple scaling** (and manual scaling) | Stops new scaling activities until the last one takes effect |
| **Instance warmup** / default instance warmup | **Target tracking, step, and predictive** | Doesn't count a new instance's metrics toward the group aggregate until it has warmed up, so the group doesn't over-scale |

AWS now recommends setting a **default instance warmup** on the ASG.

## 5. Health checks and replacement

- **EC2 status checks**: always on. Catch hardware and OS reachability failures.
- **ELB health checks**: **off by default**, and you must enable them on the ASG. Without them, an instance whose **app is down but OS is fine** stays "healthy" and doesn't get replaced. **This is a very common exam question.**
- **EBS health checks** and **VPC Lattice** health checks are also available.
- **Custom health checks**: call `SetInstanceHealth` from your own monitoring.
- **Health check grace period**: the time after launch before health checks count. Set it longer than boot time, or instances get killed while still booting.
- Unhealthy instance → **terminate, then launch a replacement**. The ASG does not reboot instances.

## 6. Lifecycle hooks

They pause an instance in a **wait state** during launch or termination so you can run custom actions.

- **Launch:** `Pending → Pending:Wait → Pending:Proceed → InService`. Use it to install software, pull config, or register with a third-party system.
- **Terminate:** `Terminating → Terminating:Wait → Terminating:Proceed → Terminated`. Use it to **copy logs off the instance**, drain work, or deregister.
- Default timeout is **1 hour**. Extend it with `RecordLifecycleActionHeartbeat` and finish with `CompleteLifecycleAction`.
- Notification targets: **EventBridge**, **SNS**, **SQS**, or a Lambda function triggered via EventBridge.
- Exam phrase: *"before the instance is terminated, the logs must be saved to S3"* → **termination lifecycle hook**.

## 7. Warm pools

- A pool of **pre-initialized** instances kept **Stopped** (cheapest), **Running**, or **Hibernated**.
- Scale-out pulls instances from the pool, which is much faster than a cold launch.
- Exam phrase: *"application has a very long boot or initialization time; reduce scale-out latency"* → **warm pool** (or predictive scaling).

## 8. Termination policy (which instance goes on scale-in)

**Default policy, in order:**

1. Pick the **AZ with the most instances** that aren't scale-in protected, to keep AZs balanced.
2. Within it, terminate instances that best align the group with its **allocation strategy** (On-Demand vs Spot, instance types).
3. Then the instance with the **oldest launch template or launch configuration**.
4. Then the one **closest to the next billing hour**.
5. Then random.

**Other policies:** `OldestInstance`, `NewestInstance`, `OldestLaunchConfiguration`, `OldestLaunchTemplate`, `ClosestToNextInstanceHour`, `AllocationStrategy`, or a **custom Lambda** policy.

**Instance scale-in protection** prevents specific instances from being terminated by scale-in. Health-check replacement can still terminate them.

## 9. Mixed instances and Spot

They require a **launch template**.

- **On-Demand base capacity**: the first N instances are always On-Demand.
- **On-Demand percentage above base**: for example, 20% On-Demand and 80% Spot above the base.
- **Spot allocation strategies:**
    - `price-capacity-optimized` (**recommended**): balances price against interruption risk.
    - `capacity-optimized`: picks the deepest pools and has the fewest interruptions.
    - `lowest-price`: cheapest pools, with the highest interruption risk.
- **Capacity Rebalancing**: launches a replacement when a Spot **rebalance recommendation** arrives, before the 2-minute interruption notice.
- **Attribute-based instance type selection**: specify vCPU and memory ranges instead of listing types.

## 10. Instance refresh, suspend processes, and other operations

- **Instance refresh**: a rolling replacement to roll out a new AMI or launch template. Settings include **minimum healthy percentage**, checkpoints, skip matching, and **auto rollback**.
- **Suspend processes**: `Launch`, `Terminate`, `HealthCheck`, `ReplaceUnhealthy`, `AZRebalance`, `AlarmNotification`, `ScheduledActions`, `AddToLoadBalancer`, `InstanceRefresh`.
    - Troubleshooting an instance without the ASG killing it → suspend `ReplaceUnhealthy` / `HealthCheck`, or put the instance in **Standby**.
- **Standby state**: takes an instance out of service, and out of the load balancer, while it stays in the group.
- **Detach**: removes an instance from the group entirely.
- **AZRebalance**: after an AZ outage recovers, the ASG launches in the depleted AZ **first** and then terminates elsewhere, so capacity briefly exceeds Desired (up to 10% over Max).

## 11. Application Auto Scaling (other services)

Same idea (target tracking, step, scheduled) but for other services:

- **ECS** service desired task count
- **DynamoDB** RCUs and WCUs (provisioned mode)
- **Aurora** replica count
- **Lambda** provisioned concurrency
- **Spot Fleet**, **EMR**, **SageMaker endpoints**, **ElastiCache**, **Keyspaces**, and others

Exam phrase: *"Aurora read replicas should increase when reader CPU is high"* → **Aurora Auto Scaling** (Application Auto Scaling target tracking on replica count).

## 12. Scenario cheat list

| Scenario | Answer |
|---|---|
| Web tier; scale on load per instance | Target tracking on `ALBRequestCountPerTarget` |
| Keep CPU around 50% | Target tracking on `ASGAverageCPUUtilization` |
| Scale on memory | CloudWatch agent → custom metric → target tracking |
| Worker fleet reading from SQS | Target tracking on custom **backlog per instance** |
| Spikes every weekday at 9 AM | Scheduled action (or predictive) |
| Daily/weekly cyclical pattern, long boot | Predictive scaling (+ dynamic) |
| Very slow boot; scale out faster | Warm pool, or a pre-baked **golden AMI** |
| Different responses to different breach sizes | Step scaling |
| App is hung but instance passes EC2 checks | Enable **ELB health checks** on the ASG |
| Save logs before termination | Termination lifecycle hook |
| Instances killed while still booting | Increase the health check **grace period** |
| Roll out a new AMI with no downtime | Instance refresh |
| Cut cost on a fault-tolerant fleet | Mixed instances, Spot, `price-capacity-optimized` |
| Instances launching too slowly after a spike (simple scaling) | Switch to target tracking or step (no cooldown wait) |

**Small-business lens:** for your own SaaS, start with **target tracking on ALB requests per target**, **Min 2 across 2 AZs**, ELB health checks on, and a mixed-instances policy with Spot above an On-Demand base. That's a solid, cheap default.

---

# Practice Questions — Auto Scaling

**Q1.** An e-commerce app behind an ALB has unpredictable traffic. The team wants the simplest way to keep each instance serving about 1,000 requests per minute. Which scaling policy?
A) Simple scaling on CPU  B) Step scaling on RequestCount  C) Target tracking on ALBRequestCountPerTarget  D) Scheduled scaling

**Q2.** Users report 502 errors. The ASG shows all instances healthy, but the app process on two instances has crashed. What fixes this?
A) Enable detailed monitoring  B) Configure the ASG to use ELB health checks  C) Add a step scaling policy  D) Increase the cooldown

**Q3.** A batch processing fleet pulls jobs from SQS. Each message takes about 2 seconds to process, and the business wants messages handled within 60 seconds of arrival. What's the best scaling approach?
A) Target tracking on ApproximateNumberOfMessagesVisible with a target of 30
B) Target tracking on a custom backlog-per-instance metric with a target of 30
C) Scheduled scaling every 60 s  D) Simple scaling on CPU at 70%

**Q4.** An app needs 15 minutes to initialize. Traffic follows a strong daily pattern, peaking at noon. The company wants capacity ready before the peak without maintaining schedules. Best choice?
A) Target tracking only  B) Predictive scaling  C) Simple scaling with a 15-minute cooldown  D) Step scaling

**Q5.** Before an instance is terminated during scale-in, application logs must be uploaded to S3. What should you use?
A) User data  B) Termination lifecycle hook  C) Instance scale-in protection  D) Standby state

**Q6.** The ASG must add 1 instance when CPU exceeds 60%, 3 instances when it exceeds 80%, and 5 when it exceeds 90%. Which policy?
A) Target tracking  B) Step scaling  C) Simple scaling  D) Predictive scaling

**Q7.** A company needs to scale on memory utilization. What's needed?
A) Select the MemoryUtilization predefined metric  B) Install the CloudWatch agent to publish a custom memory metric and use it in a scaling policy  C) Enable detailed monitoring  D) Use AWS Config

**Q8.** An ASG uses simple scaling. During a sudden spike it adds one instance, then waits several minutes before adding more, even though CPU stays at 100%. Why?
A) Warm pool is empty  B) Cooldown period  C) Grace period  D) Termination policy

**Q9.** Newly launched instances are marked unhealthy and terminated before the app finishes booting (about 4 minutes). What fixes this?
A) Increase the health check grace period  B) Decrease the cooldown  C) Use a launch configuration  D) Disable EC2 health checks

**Q10.** A stateless fleet must minimize cost and tolerate interruptions, but always keep at least 2 instances that can't be interrupted. Which configuration?
A) All Spot with lowest-price  B) Mixed instances policy: On-Demand base capacity 2, the rest Spot with price-capacity-optimized  C) Dedicated Hosts  D) All Reserved Instances

**Q11.** Traffic always triples on the first business day of each month at 8 AM, and the date is known. Simplest solution?
A) Predictive scaling  B) Scheduled action raising Min/Desired before 8 AM  C) Step scaling  D) Lambda polling CloudWatch

**Q12.** An admin needs to SSH into an instance to troubleshoot it without the ASG terminating or replacing it, while keeping it out of load balancer traffic. What should they do?
A) Detach it and delete it  B) Put the instance into Standby  C) Increase Max  D) Change the termination policy

**Q13.** After an AZ outage ends, the ASG briefly runs more instances than Desired. Which process explains this?
A) ReplaceUnhealthy  B) AZRebalance  C) ScheduledActions  D) AlarmNotification

**Q14.** You want Aurora read replicas to grow automatically when average reader CPU is high. What should you use?
A) EC2 Auto Scaling group  B) Aurora Auto Scaling (Application Auto Scaling) target tracking  C) RDS storage autoscaling  D) Lambda + CloudWatch

## Answers

1. **C.** Target tracking on `ALBRequestCountPerTarget` is purpose-built for "N requests per instance" and is the simplest option.
2. **B.** EC2 status checks don't see app failures. ELB health checks catch them and trigger replacement.
3. **B.** Acceptable backlog = 60 s ÷ 2 s = 30 messages per instance. Use the **custom backlog-per-instance** metric because the raw queue depth isn't proportional to capacity.
4. **B.** Predictive scaling launches ahead of forecast peaks and suits long initialization times plus cyclical patterns.
5. **B.** A termination lifecycle hook holds the instance in `Terminating:Wait` so you can upload the logs.
6. **B.** Different adjustments for different breach sizes is the definition of step scaling.
7. **B.** EC2 has no native memory metric, so you need the CloudWatch agent and a custom metric.
8. **B.** Simple scaling ignores alarms during the cooldown (default 300 s).
9. **A.** The health check grace period should exceed boot time.
10. **B.** The On-Demand base guarantees 2 non-interruptible instances, and Spot covers the rest cheaply.
11. **B.** A known date and time calls for a scheduled action.
12. **B.** Standby removes the instance from service and the load balancer but keeps it in the group, unharmed.
13. **B.** AZRebalance launches new instances before terminating old ones.
14. **B.** Application Auto Scaling manages Aurora replica count.
