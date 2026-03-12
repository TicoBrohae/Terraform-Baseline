# ADR-002: Three-Tier Network Segmentation

**Status:** Accepted
**Date:** 2024-01-15

---

## Context

We need to define the network topology for the application. The key security and availability requirements are:

1. Application servers must not be directly reachable from the internet
2. The database must only be reachable from the application tier
3. The architecture must survive a single availability zone failure (AWS) or zone failure (Azure)

## Decision

We will use a **three-tier segmented network**:

| Tier | Subnet Type | Contains | Accessible From |
|------|-------------|----------|-----------------|
| 1 | Public | Load Balancer | Internet |
| 2 | Private | Compute (EC2/VMSS) | Load Balancer only |
| 3 | Private | Database (RDS/SQL) | Compute tier only |

Security boundaries are enforced at the network layer:
- **AWS:** Security Groups on each resource + subnet routing
- **Azure:** Network Security Groups applied at the subnet level

## Rationale

### Defense in Depth
Each tier can only receive traffic from the tier directly above it. An attacker who compromises the load balancer cannot directly reach the database — they must also compromise the application tier.

### Least Privilege Networking
- The database has no outbound internet access
- Application servers use a NAT Gateway for outbound-only internet access (package updates, etc.)
- No SSH/RDP access from the public internet (use AWS Systems Manager or Azure Bastion in production)

### High Availability
- AWS: Public and private subnets span 2 AZs. The ASG distributes instances across both
- Azure: VMSS is configured for zone redundancy where the region supports it
- AWS RDS: Multi-AZ enabled in production for automatic failover

## Alternatives Considered

### Flat network (single subnet)
Simpler, but provides no isolation between tiers. Rejected on security grounds.

### Three separate VPCs with VPC peering (AWS)
Stronger isolation, but significantly more complex routing and higher operational overhead. Appropriate for very large multi-team organizations, not for this baseline.

## Consequences

- The NAT Gateway (AWS) and outbound rules (Azure) add a small cost in production
- Debugging connectivity issues requires understanding the security group / NSG chain
- This network model is the industry-standard baseline recommended by the AWS Well-Architected Framework and Azure Architecture Center
