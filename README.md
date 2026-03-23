# Enterprise AI Platform Reference Architecture (AWS)

## Project Badges

![Terraform](https://img.shields.io/badge/IaC-Terraform-623CE4?logo=terraform)
![GitHub Actions](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?logo=githubactions)
![DevSecOps](https://img.shields.io/badge/Security-DevSecOps-green)
![FinOps](https://img.shields.io/badge/Cost-FinOps-blue)
![Compliance](https://img.shields.io/badge/Compliance-Policy%20as%20Code-orange)
![License](https://img.shields.io/badge/License-MIT-yellow)

---

# Overview

This repository demonstrates a **production-grade Enterprise AI Platform on AWS** built for **security, governance, resilience, cost visibility, and scalable workload delivery**.

It is designed to show how a modern enterprise platform can be engineered using:

- **Terraform** for Infrastructure as Code
- **GitHub Actions** for CI/CD and automated governance
- **DevSecOps controls** embedded into the delivery pipeline
- **Policy-as-Code** for standards enforcement
- **FinOps visibility** with pre-deployment cost estimation
- **Security evidence generation** with SARIF-based reporting
- **Hub-and-spoke networking** for secure segmentation
- **Multi-region disaster recovery**
- **AI / ML-ready platform services**

This is not only an infrastructure example. It is also a reference for how to implement **enterprise platform engineering**, **cloud governance**, and **controlled infrastructure delivery**.

---

# What This Repository Demonstrates

The platform is built to reflect real-world enterprise concerns:

- secure workload hosting for APIs, containers, Kubernetes, and serverless
- centralized network and security services
- consistent module-based Terraform architecture
- environment-based deployment structure (`prod` and `dr`)
- policy gates before apply
- cost estimation before deployment
- evidence collection for architecture, security, and audit reviews

The goal is to show how infrastructure can move from “just provisioning resources” to a **governed platform operating model**.

---

# Architecture Objectives

The platform is designed around these objectives:

| Objective | Implementation |
|----------|----------------|
| Secure by Default | embedded security scans and policy gates |
| Governed Delivery | standards checks, approved module controls, Conftest policy evaluation |
| Infrastructure Consistency | reusable Terraform modules and environment structure |
| Cost Awareness | Infracost estimation for `prod` and `dr` before apply |
| Resilience | disaster recovery design with cross-region replication patterns |
| Auditability | SARIF findings, plan artifacts, drift reports, and job summaries |
| Platform Reuse | shared foundational services and modular design |
| Enterprise Readiness | approvals, evidence, policy enforcement, and summary dashboards |

---

# High-Level Architecture (HLD)

![Enterprise AI Platform Architecture](Enterprise%20AI%20Platform%20Reference%20Architecture%20(AWS)HLD.png)

The **High-Level Design** shows the logical service relationships and major security and networking boundaries.

Key focus areas:

- **CloudFront + AWS WAF** for secure external entry
- **API Gateway** for managed API ingress
- **EKS / ECS / Lambda** for workload execution
- **RDS / DynamoDB / ElastiCache / S3** for the data tier
- **KMS + Secrets Manager** for encryption and secret handling
- **CloudWatch / CloudTrail / Security Hub / GuardDuty** for monitoring and security operations
- **Hub-and-spoke connectivity** for centralized network governance
- **Disaster Recovery region** for resilience planning

The HLD is intended for architecture review, stakeholder discussions, and platform capability communication.

---

# Low-Level Architecture (LLD)

![Enterprise AI Platform Architecture](Enterprise%20AI%20Platform%20Reference%20Architecture%20(AWS)LLD.png)

The **Low-Level Design** translates the platform into deployable implementation detail.

It covers:

## Network Implementation
- VPC CIDR allocation
- public, private, and endpoint subnet layout
- routing structure
- egress design
- security group patterns
- firewall and endpoint placement

## Identity and Access
- IAM roles and policies
- workload role mapping
- service-to-service permissions
- permissions boundaries

## Compute Configuration
- ECS, EKS, and Lambda deployment patterns
- ECR integration
- autoscaling and runtime placement
- API integration patterns

## Data Services
- RDS and replication patterns
- DynamoDB and DR metadata handling
- S3 storage and replication controls
- encryption and backup controls

## Security Controls
- KMS-based encryption
- Secrets Manager usage
- WAF placement
- logging and audit evidence
- policy and compliance validation points

The LLD is the implementation view used for build, deployment, and operational hardening.

---

# Architecture Principles

The platform follows core enterprise cloud principles.

| Principle | Implementation |
|----------|----------------|
| Security by Design | policy enforcement, scanning, encryption, and least privilege |
| Infrastructure as Code | Terraform modules and environment-based deployment roots |
| Platform Reuse | shared modules and approved “golden” Terraform modules |
| DevSecOps | security, cost, compliance, and plan controls embedded in CI/CD |
| Least Privilege | IAM scoping, policy analysis, and governance checks |
| Observability | centralized logging, metrics, and audit records |
| FinOps | cost estimation before deployment and cost evidence in pipeline summaries |
| Resilience | DR region deployment model and cross-region replication patterns |
| Governance | standards checks, policy-as-code, approvals, and summary evidence |

---

# DevSecOps and CCoE Governance Flow

A major part of this repository is the **governed delivery model**.

The pipeline is not just CI. It acts as a **Cloud Center of Excellence (CCoE) control layer** that validates:

- standards
- approved module usage
- policy compliance
- security posture
- cost impact
- destructive change prevention
- drift awareness
- deployment evidence

## Pipeline Flow

```mermaid
flowchart LR
A[Developer Commit / Pull Request] --> B[Code Validation]
B --> C[Terraform fmt / validate / TFLint]

C --> D[CCoE Standards Gate]
D --> D1[Naming / Tags / Regions / Accounts]

D1 --> E[Golden Modules Gate]
E --> E1[Approved Terraform Modules]

E1 --> F[Security & Quality Scans]
F --> F1[Trivy]
F --> F2[Gitleaks]
F --> F3[tfsec]
F --> F4[Checkov]
F --> F5[Terrascan]

F5 --> G[Preview Plan]
G --> H[Policy-as-Code on Plan JSON]
H --> H1[OPA / Conftest]

H1 --> I[No-Destroy Gate]
I --> J[Refresh-Only Drift Check]

J --> K[FinOps Estimation]
K --> K1[Infracost for PROD]
K --> K2[Infracost for DR]

K2 --> L[Environment Plan]
L --> L1[DR Plan]
L --> L2[PROD Plan]

L1 --> M[Plan Policy Validation]
L2 --> M

M --> N[Approval / Release Decision]
N --> O[Terraform Apply]

O --> P[Evidence Generation]
P --> P1[SARIF Reports]
P --> P2[Plan Artifacts]
P --> P3[Drift Evidence]
P --> P4[Cost Reports]
P --> P5[Job Summary Dashboard]
```

---

# Why This Pipeline Matters

This pipeline is designed to validate more than syntax.

It verifies:

- infrastructure correctness
- Terraform quality
- policy compliance
- security posture
- secret leakage risks
- benchmark alignment
- plan safety
- deployment cost
- artifact-based evidence

This makes the pipeline suitable for:
- platform engineering teams
- cloud governance teams
- security review boards
- architecture review processes
- audit and compliance preparation

---

# Pipeline Control Layers

## 1. Code and IaC Quality
The first layer verifies Terraform correctness and consistency.

Controls include:

- `terraform fmt`
- `terraform validate`
- `tflint`

Purpose:
- prevent malformed IaC
- enforce baseline Terraform quality
- reduce downstream plan/apply failures

## 2. CCoE Standards Gate
This layer validates organizational standards such as:

- naming conventions
- tag requirements
- region restrictions
- account restrictions
- baseline governance rules

Purpose:
- align deployments with enterprise platform standards
- prevent non-compliant infrastructure definitions early

## 3. Golden Module Gate
This layer enforces approved module usage.

Purpose:
- ensure teams use vetted Terraform modules
- reduce configuration drift between teams
- improve consistency and supportability
- block unapproved or ad hoc infrastructure patterns

## 4. Security and Compliance Scans
This layer uses multiple scanners because each tool sees different risks.

| Tool | Primary Purpose |
|------|------------------|
| Trivy | dependency, filesystem, and misconfiguration scanning |
| Gitleaks | secret and credential leak detection |
| tfsec | Terraform security misconfiguration analysis |
| Checkov | policy and compliance scanning |
| Terrascan | security benchmarking and rule-based checks |

## 5. Policy-as-Code
Terraform plan JSON is evaluated using:

- **OPA / Conftest**
- Rego policy rules
- organization-specific governance baselines

Purpose:
- validate the actual resolved plan
- catch issues after variables and interpolations are resolved
- enforce plan-level governance

## 6. Safety Gates
The pipeline includes:

- **No-destroy gate**
- **Refresh-only drift check**

Purpose:
- reduce accidental destructive changes
- surface existing drift before apply
- improve operational confidence

## 7. FinOps and Cost Visibility
Infracost is integrated to estimate the projected cost of both:

- `envs/prod`
- `envs/dr`

Purpose:
- show expected cost before apply
- support architecture and budget reviews
- improve cost transparency in CI/CD

## 8. Evidence and Reporting
The pipeline produces reusable evidence for governance and audit scenarios.

Outputs include:

- SARIF security findings
- Terraform plan artifacts
- Infracost reports
- drift outputs
- job summary dashboards
- policy gate results

---

# Current Deployment Model

The repository uses **environment roots** rather than one flat Terraform root.

Current environment structure:

- `envs/prod`
- `envs/dr`

This keeps deployment intent explicit and makes it easier to apply policy, cost, and plan validation per environment.

---

# Repository Structure

```text
Enterprise-AI-Platform-Reference-Architecture-AWS/
├── README.md
├── docs/
│   ├── architecture-decisions.md
│   ├── deployment-flow.md
│   ├── finops-cost-model.md
│   └── security-and-compliance.md
│
├── envs/
│   ├── prod/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── terraform.tfvars
│   │   └── terraform.tfvars.example
│   └── dr/
│       ├── main.tf
│       ├── variables.tf
│       ├── terraform.tfvars
│       └── terraform.tfvars.example
│
├── governance/
│   ├── approved-modules.yaml
│   └── standards.yaml
│
├── modules/
│   ├── ai_ml/
│   ├── cicd_iac/
│   ├── data_layer/
│   ├── dr_data/
│   ├── edge/
│   ├── network_hub/
│   ├── s3_replication/
│   ├── security_baseline/
│   ├── shared_services/
│   └── workload_platform/
│
├── policy/
│   └── plan/
│       ├── accounts.rego
│       ├── regions.rego
│       ├── security_baseline.rego
│       └── tags.rego
│
├── scripts/
│   ├── check_approved_modules.py
│   └── check_standards.py
│
└── .github/
    └── workflows/
        └── pipeline.yml
```

> In a secure enterprise setup, `terraform.tfvars` should normally be managed carefully and not contain sensitive secrets. A safer pattern is to keep `terraform.tfvars.example` in Git and inject real values through CI/CD or environment management when required.

---

# Terraform Module Responsibilities

| Module | Responsibility |
|-------|----------------|
| `shared_services` | shared platform foundations such as ECR, KMS, and common services |
| `network_hub` | central networking, routing, and hub security controls |
| `workload_platform` | application platform layer for ECS / EKS / Lambda workloads |
| `data_layer` | primary relational, NoSQL, cache, and storage services |
| `dr_data` | DR-oriented data services and replication support |
| `s3_replication` | cross-region object replication patterns |
| `security_baseline` | security guardrails, logging, and compliance services |
| `edge` | CloudFront, WAF, and external edge protection |
| `cicd_iac` | CI/CD infrastructure components |
| `ai_ml` | AI / ML related platform services |

---

# Governance Configuration

The repository includes explicit governance configuration:

## `governance/standards.yaml`
Defines platform standards such as:
- required tags
- allowed regions
- naming rules
- account restrictions

## `governance/approved-modules.yaml`
Defines approved Terraform module sources.

Purpose:
- establish reusable “golden modules”
- prevent ad hoc patterns
- improve consistency across deployments

## `policy/plan/*.rego`
Contains plan-level policy rules used by Conftest / OPA.

Purpose:
- validate plan safety
- enforce security baseline rules
- block public exposure or non-compliant infrastructure patterns

---

# Security and Compliance Reporting

Security tools generate **SARIF outputs** that can be surfaced in GitHub and in the CI/CD job summary.

Typical reported issues include:

- missing encryption
- insecure S3 or network defaults
- wildcard IAM permissions
- public ingress/egress exposure
- insufficient logging
- compliance benchmark violations

These results support:

- developer feedback
- security triage
- governance evidence
- remediation prioritization

---

# Evidence and Job Summary Dashboard

One of the most useful outputs of the pipeline is the **job summary dashboard**, which consolidates:

- pipeline gate status
- security scan counts
- SARIF details
- cost estimation
- plan evidence
- environment-specific outputs

This makes the workflow useful not only for engineers but also for:

- reviewers
- approvers
- architects
- governance teams

---

# FinOps Cost Estimation

Cost estimation is performed in CI/CD using **Infracost**.

The pipeline is intended to estimate both:

- **PROD**
- **DR**

This allows cost visibility across:
- primary deployment
- recovery environment
- architecture tradeoffs
- resilience cost impact

Benefits include:

- cost awareness before apply
- better architecture decisions
- early budget feedback
- support for FinOps conversations

---

# Security Model

The platform follows **Zero Trust and defense-in-depth principles**.

Key characteristics:

- least privilege IAM
- network segmentation
- private service communication where possible
- encryption at rest and in transit
- auditable changes
- centralized monitoring and detection
- policy-backed governance before deployment

---

# Security Services

| Service | Purpose |
|--------|---------|
| AWS IAM Identity Center | centralized authentication and workforce access |
| AWS IAM | role-based and service-level access control |
| AWS Organizations | account governance and structure |
| AWS Config | configuration compliance tracking |
| Security Hub | centralized security posture management |
| GuardDuty | threat detection |
| AWS Detective | investigation support |
| AWS WAF | application-layer protection |
| AWS KMS | encryption key management |
| Secrets Manager | secret storage and rotation patterns |
| Network Firewall | traffic inspection and policy enforcement |
| CloudTrail | audit logging |

---

# Encryption Model

| Data State | Protection |
|-----------|------------|
| At Rest | AWS KMS |
| In Transit | TLS 1.2+ |
| Secrets | AWS Secrets Manager |
| Audit Trails | CloudTrail + log retention controls |

---

# Networking Architecture

The platform follows a **Hub-and-Spoke topology**.

## Hub VPC
Centralized shared network services:

- Transit Gateway connectivity
- Network Firewall
- private DNS patterns
- VPC endpoints
- centralized routing and governance

## Workload / Spoke VPCs
Application and platform workloads run in isolated workload environments.

Benefits:
- reduced blast radius
- centralized control points
- simpler governance
- clearer separation of shared vs application concerns

---

# Data Layer

| Service | Use Case |
|--------|----------|
| Amazon RDS | relational data |
| DynamoDB | key-value / NoSQL workloads |
| ElastiCache | low-latency caching |
| Amazon S3 | object storage and artifact persistence |

Typical logical flow:

**Application → Cache → Database → Object Storage**

---

# AI / ML Layer

| Service | Function |
|--------|----------|
| Amazon SageMaker | model training and managed ML workflows |
| Amazon Bedrock | foundation model integration |
| Amazon S3 | model artifacts and data storage |

Supports use cases such as:

- ML pipelines
- inference services
- GenAI applications
- retrieval-augmented generation patterns
- model artifact lifecycle management

---

# Observability and Security Telemetry

| Service | Purpose |
|--------|---------|
| CloudWatch | logs, metrics, and alarms |
| CloudTrail | API activity audit trail |
| AWS X-Ray | distributed tracing where enabled |
| Security Hub | security posture aggregation |
| GuardDuty / Detective | detection and investigation |

This enables:
- operational visibility
- traceability
- security monitoring
- evidence collection

---

# Disaster Recovery

The platform includes a dedicated DR deployment model.

Potential DR mechanisms include:

- RDS cross-region replication
- DynamoDB global or replicated patterns
- S3 cross-region replication
- recovery environment planning in `envs/dr`

Target outcomes:
- lower recovery time
- lower recovery point objectives
- improved resilience posture

The exact RTO/RPO depends on the chosen service configuration and operational model.

---

# How to Work with This Repository

## Local Terraform Workflow

Example for PROD:

```bash
cd envs/prod
terraform init
terraform plan -var-file=terraform.tfvars
```

Example for DR:

```bash
cd envs/dr
terraform init
terraform plan -var-file=terraform.tfvars
```

## CI/CD Expectations

The pipeline expects environment-specific configuration to exist and be resolvable for:

- `envs/prod`
- `envs/dr`

It also expects governance and policy files to remain aligned with the Terraform module structure.

---

# Pipeline Outcomes Before Apply

Before any apply stage, the delivery model is intended to verify:

- Terraform syntax and quality
- standards compliance
- approved module usage
- security posture
- policy compliance
- destructive change risk
- drift awareness
- projected cost impact
- summary evidence for reviewers

This is the core platform engineering value of the repository.

---

# Future Enhancements

Potential next improvements include:

- blue/green or canary environment strategies
- stronger environment protection rules in GitHub
- richer policy baselines
- more advanced cost dashboards
- automated drift remediation
- chaos engineering for resilience validation
- stronger AI / ML lifecycle automation
- expanded compliance evidence generation

---

# Purpose

This repository demonstrates how to build a **secure, governed, and resilient enterprise AI platform on AWS** by combining:

- cloud architecture
- DevSecOps delivery
- policy-based governance
- security validation
- FinOps visibility
- evidence-driven infrastructure delivery
- multi-region operational readiness

It is intended as both a **technical reference architecture** and a **platform governance example**.
