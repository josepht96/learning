# Camunda 8.9: Changes for Consuming Services

Scope: our Spring Boot services that use `camunda-spring-boot-4-starter` (job workers, client calls) and anything calling the Operate, Tasklist or Orchestration Cluster (v2) REST APIs. The platform is already on 8.9.

> Not exhaustive. See the [8.9 APIs & Tools migration guide](https://docs.camunda.io/docs/8.9/apis-tools/migration-manuals/migrate-to-89/) and the [8.9 release announcements](https://docs.camunda.io/docs/8.9/reference/announcements-release-notes/890/890-announcements/).

---

## TL;DR

- No Zeebe, Operate or Tasklist endpoints were **removed**. v1 Operate/Tasklist REST and Zeebe gRPC still work but are **deprecated** (removed in 8.10).
- Clients are forward-compatible, so 8.8 services keep working against the 8.9 cluster. Bump them at our own pace.
- Plain `@JobWorker` code needs no changes.
- The main thing to check per service is **Jackson/ObjectMapper behavior**.

---

## 1. Spring Boot starter bump

- [ ] Bump `camunda-spring-boot-4-starter` to **8.9.x**. In 8.9 it's identical to `camunda-spring-boot-starter` (Spring Boot 4.0.x). No artifact change is needed; just don't put both on the classpath.
- [ ] Services on **Spring Boot 4.1** need **8.9.12+** (first verified patch).
- [ ] **Recompile every service.** The client pagination API isn't binary-compatible. If a service uses client search APIs:
  - `SearchRequestPage` → `AnyPage`, `SearchRequestOffsetPage` → `OffsetPage`
  - Inline lambdas like `.page(p -> p.from(5).limit(10))` compile unchanged; they just need a rebuild.

## 2. Jackson / ObjectMapper (check each service)

Affects services that use `spring-boot-jackson2`, or get a Jackson 2 `ObjectMapper` from a library, **and** don't define their own mapper bean. Jackson 3-only services are not affected.

| Starter version | Behavior |
|---|---|
| 8.9.0 – 8.9.30 | Starter ignores the app's `ObjectMapper`, so `java.time` values in job variables fail to serialize |
| 8.9.31+ | Uses a copy of the app's mapper (like 8.8). `spring.jackson2.*` properties and modules now apply to job variables and REST calls. `java.util.Date` serializes as an ISO string instead of epoch millis, which can break FEEL/DMN comparisons that expect numbers |

- [ ] Target **8.9.31+**.
- [ ] Grep services for `jackson2`, custom `ObjectMapper` beans and `java.util.Date` in job variables.
- [ ] Temporary escape hatch: `camunda.client.use-bare-object-mapper=true` (deprecated, removed in 8.11).

## 3. BPMN parsing in the client (8.9.31+)

- [ ] Services that embed `zeebe-bpmn-model` (it comes with the Java client) **and** override only one of `DocumentBuilderFactory` / `SchemaFactory` (for example, by pulling in Xerces) will fail to read models. Take both from the same library.
- [ ] Models with `xsi:schemaLocation` hints are now validated only against Camunda's bundled schemas. If we relied on hints to reject bad custom extensions, validate them in CI instead.

---

## 4. Orchestration Cluster REST API (v2) changes

Only relevant for code that calls `/v2/...` directly, or that handles these fields through the client.

| Endpoint / field | Change | Action |
|---|---|---|
| `POST /resources/{resourceKey}/deletion` | Returns a JSON body instead of an empty 204 | Don't assume no content |
| `GET /decision-instances/{key}` | Malformed key returns **400** (was 404) | Handle 400 as well as 404 |
| All search endpoints | All filter validation errors returned together; `title` is `"INVALID_ARGUMENT"` (was `"Bad Request"`); more detailed `detail` | Update any error-body parsing |
| Message subscription search filter | `processDefinitionKey` is now `{ "$eq": "..." }` instead of a plain string | Update request payloads |
| `versionTag` | `null` instead of `""` when not set | Change empty-string checks to null checks |
| `FormResult.schema` | Typed as string. Java `Form::getSchema()` returns `String` | Remove `Object` casts |
| Document responses | New `DocumentMetadataResponse`; some fields nullable (`expiresAt`, `processDefinitionId`, `processInstanceKey`, `contentHash`) | Null-check those fields |
| `candidateGroups` (user task responses) | Always present | Null checks can go |
| Enums | New `DELETE_DECISION_INSTANCE`, `USER_TASK`, `COMPLETE` | Add `default` branches to switches |
| Schema rename | `ProcessInstanceIncidentSearchQuery` → `IncidentSearchQuery` | Only matters for generated clients |

## 5. Operate / Tasklist v1 APIs and URLs

- [ ] **v1 REST APIs (`/v1/...`)** still work but are deprecated. Inventory which services call them.
- [ ] **Tasklist v1 candidate-group visibility regression (8.9.10).** If services query tasks by candidate group through v1, check behavior on our patch.
- [ ] **Frontend URLs need the app prefix.** Services that **build links** (emails, notifications, UI deep links) must use:
  - `/operate/processes/<id>` (not `/processes/<id>`)
  - `/tasklist/tasks/<id>` (not `/tasks/<id>`)
  - Prefix-less paths return 404.
- [ ] **Identity → Admin.** Any calls to `/identity/*` should move to `/admin/*` (the old paths redirect but are deprecated).

## 6. Tests

- [ ] If we use **Camunda Process Test** with a remote runtime, the Connectors port moved from **8085 to 8086** (8.9.1+).

---

## 7. Must do before 8.10

- [ ] Operate/Tasklist v1 REST calls → v2 Orchestration Cluster API
- [ ] Any leftover `ZeebeClient` / `io.camunda.zeebe.*` client classes → Camunda Java Client
- [ ] Zeebe Process Test → Camunda Process Test
- [ ] Job-based user tasks → Camunda user tasks
- [ ] Stop using the deprecated enum values `UNSPECIFIED` (`DecisionDefinitionTypeEnum`) and `UNKNOWN` (`DecisionInstanceStateEnum` / filter property)