# AGENTS.md

## Project Overview

This repository contains a **Job Tracker API** built as a **modular monolith** using:

- Java 25
- Spring Boot 4
- Spring Web
- Spring Data JPA
- Spring Security
- PostgreSQL
- Flyway
- Bean Validation
- springdoc-openapi
- JUnit 5
- Mockito
- Testcontainers
- Docker Compose

The goal of this project is **not** to demonstrate every possible framework feature.
The goal is to produce a **clean, interview-ready Java backend project** that looks realistic, is easy to explain, and follows sound engineering practices.

The API allows users to:
- register and log in
- manage job applications
- change application statuses
- add notes to applications
- filter and paginate application lists

This project should remain:
- simple enough to finish
- structured enough to look professional
- realistic enough to discuss during interviews

---

## Primary Development Principles

### 1. Business-first, not database-first
Do **not** design the whole database upfront.
Do **not** generate the API from table structure.
Do **not** treat JPA entities as the public API model.

Work in this order:

1. clarify use case
2. define request/response DTOs
3. define or update endpoint
4. add/update migration
5. implement service logic
6. implement persistence
7. add tests
8. expose/update OpenAPI documentation

The source of truth is **business behavior**, not raw table shape.

---

### 2. Feature-first package structure
Prefer **package-by-feature**, not global package-by-layer.

Use structure similar to:

```text
com.example.jobtracker
├── application
│   ├── ApplicationController
│   ├── ApplicationService
│   ├── ApplicationRepository
│   ├── dto
│   ├── mapper
│   └── model
├── note
│   ├── NoteController
│   ├── NoteService
│   ├── NoteRepository
│   ├── dto
│   └── model
├── auth
│   ├── AuthController
│   ├── AuthService
│   ├── JwtService
│   ├── dto
│   └── security
├── user
│   ├── UserRepository
│   └── model
└── common
    ├── config
    ├── error
    └── util
```

Within a feature package, small internal layers are fine.
Do **not** create global folders such as:
- `controller/`
- `service/`
- `repository/`
- `entity/`
for the whole application.

Reason: code should be organized around business capabilities, not technical stereotypes.

---

### 3. Vertical slices over broad scaffolding
When implementing a feature, complete it **end-to-end** before moving on.

For example, for `create application`:
- request DTO
- response DTO
- controller endpoint
- service method
- mapper
- entity changes if needed
- repository changes if needed
- validation
- error handling
- tests
- OpenAPI annotations

Avoid partial scaffolding across the whole project.

Do **not** create dozens of empty controllers, services, repositories, and DTOs in advance.

---

### 4. Keep the project interview-friendly
Prefer clarity over cleverness.

This codebase is meant to help the developer:
- explain architectural decisions
- demonstrate Java/Spring fundamentals
- show testing and API design
- discuss tradeoffs

Avoid unnecessary abstraction and overengineering.

Do **not** introduce:
- microservices
- CQRS
- event sourcing
- Kafka
- Kubernetes
- complex generic frameworks
- custom meta-programming
- advanced DDD layers
unless explicitly requested later.

---

## Architecture Rules

### 1. Controllers
Controllers should:
- be thin
- validate input via DTOs
- delegate to services
- return response DTOs
- avoid business logic

Controllers must **not**:
- call repositories directly
- contain mapping logic beyond trivial wrapping
- manipulate entities directly for business rules

---

### 2. Services
Services contain business logic and orchestration.

Services may:
- validate domain-level rules
- coordinate repositories
- transform domain results into response DTOs via mapper layer

Services should **not**:
- become massive god classes
- contain low-level HTTP concerns
- construct ad hoc SQL logic when JPA/repository methods are sufficient

If a service becomes too large, split logic by responsibility inside the feature.

---

### 3. Repositories
Repositories are persistence adapters.

Repositories should:
- stay focused on persistence concerns
- expose clear query methods
- support pagination and filtering where needed

Repositories should **not**:
- leak into controller layer
- become a dumping ground for all business logic
- be automatically exposed as REST resources

Never use Spring Data REST auto-exposed repositories for public API design.

---

### 4. Entities
JPA entities are persistence models, not API contracts.

Rules:
- do not expose entities directly from controllers
- do not use entities as request bodies
- keep entity relationships practical and explicit
- avoid lazy-loading pitfalls in API serialization
- use DTOs for external contracts

Prefer explicit mapping over accidental serialization of persistence state.

---

### 5. DTOs
DTOs are required for API boundaries.

Use dedicated DTOs for:
- create requests
- update requests
- patch requests
- responses
- auth requests/responses
- error responses

Do not reuse one DTO for everything just to reduce file count.

Names should be explicit, for example:
- `CreateJobApplicationRequest`
- `UpdateJobApplicationRequest`
- `UpdateApplicationStatusRequest`
- `JobApplicationResponse`
- `AuthLoginRequest`
- `AuthResponse`

---

### 6. Mapping
Use explicit mapping.
Manual mapping is acceptable and often preferred in this project unless mapping becomes repetitive enough to justify a mapper utility.

Mapping must remain easy to read.

Do not introduce a complicated mapping framework unless there is a clear benefit.

---

## Domain Rules

### Core Entities

#### User
Represents an authenticated user.

Fields:
- id
- email
- passwordHash
- firstName
- lastName
- createdAt
- updatedAt

#### JobApplication
Represents one job application.

Fields:
- id
- userId
- companyName
- positionTitle
- status
- source
- jobUrl
- location
- salaryMin
- salaryMax
- appliedAt
- createdAt
- updatedAt

#### Note
Represents a note attached to a job application.

Fields:
- id
- applicationId
- content
- createdAt
- updatedAt

#### ApplicationStatus
Enum values should be stable and business-relevant, e.g.:
- SAVED
- APPLIED
- HR_SCREEN
- TECH_INTERVIEW
- FINAL_INTERVIEW
- OFFER
- REJECTED
- ACCEPTED

Do not introduce vague or duplicate statuses.

---

## API Design Rules

### General
- Use REST endpoints with predictable naming.
- Use nouns, not verbs, for main resources.
- Use `PATCH` only for partial updates with clear intent.
- Use pagination for list endpoints.
- Use filtering only when it is business-relevant.

Initial endpoint set:

### Auth
- `POST /api/auth/register`
- `POST /api/auth/login`

### Applications
- `POST /api/applications`
- `GET /api/applications`
- `GET /api/applications/{id}`
- `PUT /api/applications/{id}`
- `DELETE /api/applications/{id}`
- `PATCH /api/applications/{id}/status`

### Notes
- `POST /api/applications/{id}/notes`
- `GET /api/applications/{id}/notes`

### List query params
Support where appropriate:
- `status`
- `company`
- `page`
- `size`
- `sort`

Do not create broad or speculative endpoints that are not used by the MVP.

---

## Security Rules

Security is important, but it is **not the first feature to build**.

Recommended implementation order:
1. applications CRUD
2. filtering + pagination
3. notes
4. auth + JWT
5. ownership rules

Once auth is added:
- protected endpoints must require authentication
- each user must only access their own applications and notes
- passwords must be hashed securely
- never store raw passwords
- do not add refresh-token complexity unless explicitly requested

Keep security implementation realistic but not overcomplicated.

---

## Database and Migration Rules

Use Flyway for schema evolution.

Rules:
- every schema change must go through a migration
- do not manually mutate the local database and forget the migration
- migrations must be deterministic and versioned
- prefer small incremental migrations
- schema should evolve with features, not speculation

Example migration flow:
- `V1__create_job_applications.sql`
- `V2__create_notes.sql`
- `V3__create_users.sql`
- `V4__add_indexes_to_job_applications.sql`

Do not design 15 future tables before the related feature exists.

---

## Validation Rules

Validation must exist at the API boundary.

Use Bean Validation on request DTOs where appropriate:
- `@NotBlank`
- `@NotNull`
- `@Size`
- `@Email`
- URL validation where useful

Also enforce domain-level consistency in services where annotations are insufficient.

Examples:
- `salaryMin <= salaryMax`
- status transitions must make sense if transition rules are later introduced
- note content must not be empty
- users cannot access resources they do not own

---

## Error Handling Rules

Use centralized error handling via `@ControllerAdvice`.

Provide consistent error response shape.
At minimum include:
- timestamp
- status
- error
- message
- path

Define explicit exceptions such as:
- `ResourceNotFoundException`
- `AccessDeniedException` or equivalent handling
- `InvalidRequestException` where useful

Do not return raw stack traces or framework-default error payloads in final API behavior.

---

## OpenAPI / Swagger Rules

Do **not** manually maintain a large `api.yml` at the beginning of development.

Prefer:
- code-first endpoint development
- annotations where useful
- generated OpenAPI via springdoc

The OpenAPI contract should reflect actual implemented behavior.

After the API stabilizes, exporting or polishing a generated spec is acceptable.

Documentation must not drift away from the code.

---

## Testing Rules

Testing is required.
This project should not look like a demo CRUD without verification.

### Minimum expected coverage style
Write both:

#### 1. Unit tests
Focus on:
- service logic
- business rules
- status updates
- edge cases
- mapper correctness where it matters

Use:
- JUnit 5
- Mockito

#### 2. Integration tests
Focus on:
- controller + service + repository flow
- real persistence behavior
- Flyway migrations
- security integration once auth exists

Use:
- Spring Boot test support
- Testcontainers with PostgreSQL

### Test philosophy
Prefer a small set of meaningful tests over a large set of shallow tests.

Do not write tests that only restate framework behavior.
Do test:
- happy path
- not found
- validation failure
- unauthorized access
- ownership restrictions
- pagination/filtering behavior where relevant

---

## Code Style Rules

### General
- Prefer simple, readable Java over clever abstractions.
- Use meaningful names.
- Keep methods focused.
- Keep classes reasonably small.
- Prefer immutability in DTOs where practical.
- Avoid unnecessary inheritance.

### Java usage
Use modern Java features when they improve clarity, but not for novelty.
Use:
- records for DTOs if appropriate
- enums for fixed status sets
- `Optional` carefully, mainly at boundaries
- streams where they improve readability

Do not use streams just to look advanced.

---

## Logging Rules

Use structured, useful logging.

Log:
- meaningful lifecycle events
- security-relevant failures where appropriate
- important state transitions

Do not log:
- raw passwords
- JWT secrets
- sensitive personal data unnecessarily
- excessive noise in happy-path flows

---

## Dependency Rules

Keep dependencies minimal and justified.

Current project direction expects:
- Spring Web
- Spring Security
- Spring Data JPA
- Validation
- Flyway
- PostgreSQL Driver
- Lombok
- springdoc-openapi
- starter-test
- Testcontainers

Do not add a dependency unless there is a concrete reason.
Avoid libraries that replace simple code with hidden complexity.

---

## Definition of Done for a Feature

A feature is considered done only when all of the following are true:

1. the endpoint behavior is implemented
2. request and response DTOs are in place
3. validation exists
4. persistence changes are covered by Flyway migration if needed
5. business logic is placed in the correct layer
6. error handling is consistent
7. tests exist
8. OpenAPI/Swagger reflects the implemented endpoint
9. code is formatted and coherent with project structure

A feature is **not** done when only the controller compiles.

---

## Recommended Implementation Order

Build features in this order unless explicitly instructed otherwise:

### Phase 1
- bootstrap project
- PostgreSQL + Docker Compose
- Flyway setup
- first application migration

### Phase 2
- create application
- get application by id
- list applications with pagination/sort/filter

### Phase 3
- update application
- delete application
- patch application status

### Phase 4
- centralized validation and error handling cleanup
- tests for application flows

### Phase 5
- notes feature

### Phase 6
- auth + JWT
- ownership rules

### Phase 7
- Swagger polishing
- CI
- Docker packaging of app

Do not start with auth unless specifically asked.

---

## Things to Avoid

Do not introduce these without explicit approval:
- microservices
- Kafka
- Kubernetes
- Redis
- GraphQL
- file upload
- email sending
- complex caching
- refresh token rotation system
- role hierarchies beyond what the MVP needs
- audit framework complexity
- generic base entity abstractions with hidden magic
- automatic repository-to-REST exposure

This is intentionally a focused backend project.

---

## How to Contribute Changes as an Agent

When asked to implement something:

1. first identify which feature package it belongs to
2. keep the change scoped
3. explain tradeoffs briefly if architecture changes are involved
4. prefer modifying existing patterns over inventing new ones
5. do not refactor unrelated code unless necessary
6. when touching persistence, include or update Flyway migration
7. when adding endpoints, include validation and tests
8. keep the code consistent with existing naming and package structure

When unsure, choose the simpler design that preserves clarity.

---

## Expected Quality Bar

This repository should feel like:
- a strong junior-to-early-mid backend portfolio project
- a codebase that can be discussed confidently in an interview
- a project with realistic engineering hygiene

It should **not** feel like:
- a generated scaffold
- a tutorial copy
- a framework demo
- an overengineered architecture exercise
