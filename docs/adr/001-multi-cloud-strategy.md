# ADR-001: Multi-Cloud Deployment Strategy

**Status:** Accepted
**Date:** 2024-01-15

---

## Context

We need to decide how to structure infrastructure-as-code that can deploy the same application architecture to multiple cloud providers. The primary drivers are:

- Avoid vendor lock-in for enterprise clients with existing cloud commitments
- Enable migration paths between cloud providers
- Demonstrate that architecture patterns are portable

## Decision

We will maintain **separate Terraform root modules per cloud provider** (`aws/` and `azure/`) rather than attempting to abstract both providers behind a single set of modules.

Each provider directory contains provider-specific modules (`modules/networking`, `modules/compute`) that implement the same *logical* architecture using that provider's native resources.

## Alternatives Considered

### Option A: Single abstraction layer
Use a shared module interface that both AWS and Azure implement.

**Rejected because:** AWS and Azure have fundamentally different resource models (e.g., AWS Security Groups vs Azure NSGs, EC2 Launch Templates vs VMSS). Forcing a single abstraction produces leaky abstractions and makes both implementations harder to read and maintain.

### Option B: Separate repos per cloud
Maintain fully independent repositories.

**Rejected because:** It prevents side-by-side comparison, makes shared documentation harder, and doesn't show the architectural mapping between providers.

### Option C: Selected (separate dirs, shared patterns)
Same repository, separate provider directories, consistent naming and module structure across both.

**Accepted because:**
- Reviewers can compare AWS and Azure implementations directly
- Each provider's code is idiomatic and readable without abstraction overhead
- Consistent naming (`project_name`, `environment`, `networking`, `compute`) makes the pattern clear

## Consequences

- Each provider must be maintained independently when adding new infrastructure components
- A change to the shared architecture (e.g., adding a caching layer) requires updates in both `aws/` and `azure/`
- This is an acceptable trade-off given the portfolio and demonstration purpose of this project
