# READING_MAP.md — Navigation Guide for SDD Documentation

**Purpose**: Guide different personas through this repository's 36 documentation files based on their role, experience level, and time availability.

**Last Updated**: 2026-02-25  
**Scope**: All files in `/docs` + `/ks` directories

---

## 1. Persona Profiles

### Persona 1: Iniciante (Beginner Developer)

**Profile**:
- New to team or organization
- First exposure to SDD, OpenAPI, TypeScript
- ~2-3 years experience (any language)
- Wants quick ramp-up without overwhelming detail

**Goals**:
- ✅ Understand SDD philosophy (why not just code?)
- ✅ Learn how to read a spec before writing code
- ✅ See a working example
- ✅ Know where to find answers

**Recommended Path** (6-8 hours):

| # | Document | Time | Purpose |
|---|----------|------|---------|
| 1 | [docs/fundamentals/concepts.md](#) | 30min | **Start here**: What is SDD? Why does it matter? |
| 2 | [examples/orders-migration/README.md](#) | 15min | Quick-start example overview |
| 3 | [examples/orders-migration/SPEC.md](#) | 45min | Read Sections 1-3: understand this real spec |
| 4 | [ks/SPEC_TEMPLATE.md](#) | 30min | Learn master template structure |
| 5 | [docs/fundamentals/workflow.md](#) | 30min | SDD workflow step-by-step |
| 6 | [docs/ai-ides/ai-enhanced-sdd.md](#) | 20min | How AI helps with SDD |
| 7 | [examples/orders-migration/HOW_TO_USE_SPEC.md](#) | 30min | See how implementation follows spec |
| 8 | [docs/coding-practices/vibe-coding-rules.md](#) | 20min | Code quality standards |

**Milestones**:
- ✅ After step 1: "I understand why spec-first matters"
- ✅ After step 3: "I can read & understand a real spec"
- ✅ After step 7: "I can implement from a spec"
- ✅ After step 8: "I know our coding quality standards"

**When Stuck**:
- Concept questions → [docs/fundamentals/concepts.md](#)
- How to read spec → [examples/orders-migration/SPEC.md](#) Sections 7-8
- Implementation help → Ask in #engineering-sdd (team Slack)

---

### Persona 2: Developer (Mid-Level)

**Profile**:
- 3-7 years development experience
- Comfortable with REST APIs, databases, testing
- May have used OpenAPI before
- Contributing features to existing services

**Goals**:
- ✅ Master SDD for service design
- ✅ Reference correct template for new services
- ✅ Understand security-by-spec
- ✅ Know testing strategy

**Recommended Path** (10-14 hours):

| # | Document | Time | Purpose |
|---|----------|------|---------|
| 1 | [docs/fundamentals/workflow.md](#) | 40min | Full context of SDD workflow |
| 2 | [ks/SPEC_TEMPLATE.md](#) | 1h | Learn master template all sections |
| 3 | [examples/orders-migration/SPEC.md](#) | 1.5h | Deep dive into realistic example |
| 4 | [examples/orders-migration/spec/orders-openapi.yaml](#) | 30min | Study formal OpenAPI contract |
| 5 | [ks/services/node/README.md](#) (or java/python) | 45min | Architecture patterns for your stack |
| 6 | [docs/security/sdd-security.md](#) | 1h | Security-by-specification patterns |
| 7 | [examples/orders-migration/HOW_TO_USE_SPEC.md](#) | 1h | Implementation workflow |
| 8 | [docs/ai-ides/github-copilot-sdd-guide.md](#) | 30min | Using your IDE with SDD |
| 9 | [docs/coding-practices/code-standardization-tools.md](#) | 30min | Tools & linting setup |
| 10 | [docs/fundamentals/use-cases.md](#) | 30min | When to use SDD (and when not) |

**Milestones**:
- ✅ After step 2: "I can create a spec from SPEC_TEMPLATE"
- ✅ After step 4: "I can write OpenAPI formally"
- ✅ After step 6: "I design security INTO the spec"
- ✅ After step 7: "I know implementation best practices"

**When Designing New Service**:
1. Read [SPEC_TEMPLATE.md](../ks/SPEC_TEMPLATE.md) Sections 1-2
2. Copy template → customize Sections 3-6
3. Reference [ks/services/YOUR_LANGUAGE/README.md](../ks/services/)
4. Generate OpenAPI from template
5. Review [docs/security/sdd-security.md](./security/sdd-security.md) for security decisions

**When Stuck**:
- Spec format → [SPEC_TEMPLATE.md](../ks/SPEC_TEMPLATE.md)
- Specific language → [ks/services/node/README.md](../ks/services/node/README.md) (or java/python)
- OpenAPI → Search [examples/orders-migration/spec/](../examples/orders-migration/spec/) or [OpenAPI 3.1 Official](https://spec.openapis.org/)
- Security → [docs/security/sdd-security.md](./security/sdd-security.md)

---

### Persona 3: Architect (Security/Infrastructure)

**Profile**:
- 7-12 years experience
- Responsible for security policies, infrastructure decisions
- Reviews specs for compliance, scalability
- Mentors junior architects

**Goals**:
- ✅ Define security requirements per service type
- ✅ Make infrastructure & platform decisions
- ✅ Establish SDD guidelines (mandatory fields in spec)
- ✅ Review specs from architectural POV

**Recommended Path** (14-18 hours):

| # | Document | Time | Purpose |
|---|----------|------|---------|
| 1 | [docs/security/sdd-security.md](./security/sdd-security.md) | 1h | Security patterns in SDD |
| 2 | [docs/migration/sdd-migration-guide.md](#) | 1h | How to migrate legacy services |
| 3 | [docs/fundamentals/sdd-adoption-strategy.md](#) | 1h | Organizational adoption strategy |
| 4 | [ks/SPEC_TEMPLATE.md](#) Sections 3-6 | 1.5h | Mandatory fields (architecture, security, testing) |
| 5 | [examples/orders-migration/SPEC.md](#) | 2h | Review security decisions in example |
| 6 | [docs/security/appsec-tools.md](#) | 1h | SAST/DAST tool integration |
| 7 | [docs/security/sast-tools.md](#) | 1h | Static analysis configuration |
| 8 | [docs/migration/docker-optimization-guide.md](#) | 1h | Container runtime decisions |
| 9 | [docs/migration/docker-security-performance.md](#) | 1.5h | Docker security hardening |
| 10 | [docs/fundamentals/ks-repo-structure.md](#) | 45min | KS (Knowledge Snippets) organization |
| 11 | [docs/plans/README.md](#) | 30min | Architecture review process |
| 12 | [docs/security/ai-risks-and-sdd-mitigation.md](#) | 1h | AI model risks + SDD mitigation |

**Milestones**:
- ✅ After step 1: "Security requirements must be in spec"
- ✅ After step 4: "I can define SDD mandatory sections"
- ✅ After step 6-9: "I can review infrastructure decisions"
- ✅ After step 12: "I understand AI risks + spec-driven mitigation"

**When Reviewing Specs**:
1. Check [SPEC_TEMPLATE.md](#) Sections 4-6 (required)
2. Verify security from [docs/security/sdd-security.md](#)
3. Verify compliance with [docs/security/ai-usage-policy.md](#)
4. Validate against [SAST-tools.md](#), [AppSec-tools.md](#)

**When Defining Guidelines**:
1. Reference [sdd-adoption-strategy.md](#)
2. Review [sdd-migration-guide.md](#)
3. Establish mandatory fields in [SPEC_TEMPLATE.md](#)
4. Document in [docs/plans/README.md](#) (architecture checklist)

---

### Persona 4: Tech Lead (Management + Architecture)

**Profile**:
- 8-15 years XP
- Responsible for team velocity, quality, hiring
- Owns product roadmap + technical decisions
- Coaches junior/mid devs

**Goals**:
- ✅ Understand full SDD workflow for team
- ✅ Know how to staff/schedule SDD projects
- ✅ Mentor team on SDD practices
- ✅ Balance speed vs. quality
- ✅ Measure SDD ROI (quality, velocity, AI effectiveness)

**Recommended Path** (16-20 hours):

| # | Document | Time | Purpose |
|---|----------|------|---------|
| 1 | [docs/fundamentals/concepts.md](#) | 40min | Philosophy (tell team) |
| 2 | [docs/fundamentals/workflow.md](#) | 1h | Full workflow with timing |
| 3 | [docs/fundamentals/sdd-adoption-strategy.md](#) | 1.5h | How to adopt in organization |
| 4 | [docs/fundamentals/use-cases.md](#) | 45min | When to use SDD (ROI analysis) |
| 5 | [docs/security/sdd-security.md](#) | 1h | Security holistically |
| 6 | [docs/ai-ides/ai-enhanced-sdd.md](#) | 1h | How AI acceleration works |
| 7 | [docs/ai-ides/github-copilot-sdd-guide.md](#) | 1h | Your primary tool (Copilot) |
| 8 | [examples/orders-migration/SPEC.md](#) | 2h | Realistic example (show team) |
| 9 | [docs/coding-practices/15-vibe-coding-rules.md](#) | 45min | Quality standards |
| 10 | [docs/migration/sdd-migration-guide.md](#) | 1h | Legacy → SDD migration strategy |
| 11 | [docs/security/ai-usage-policy.md](#) | 45min | AI governance + usage policy |
| 12 | [docs/security/ai-risks-and-sdd-mitigation.md](#) | 1h | Risk management |
| 13 | [MAINTENANCE.md](#) (this repo) | 1.5h | How to manage SDD docs |

**Milestones**:
- ✅ After step 1-2: "I can explain SDD to executives"
- ✅ After step 3: "I can create adoption roadmap"
- ✅ After step 7: "I know AI tooling + team productivity"
- ✅ After step 8: "I can teach spec-by-design to team"
- ✅ After step 13: "I can maintain SDD culture"

**For Team Mentoring**:
1. Start each person with [docs/fundamentals/concepts.md](#) (30min)
2. Show [examples/orders-migration/README.md](#) (15min, live walkthrough)
3. Assign [READING_MAP.md](#) (this doc) based on persona
4. Monthly: review one [docs/advanced/](#) article together

**For Quarterly Goals**:
- Track SDD adoption % (spec-first projects)
- Measure engineering velocity (story points/sprint)
- Measure quality (bugs per feature, test coverage %)
- Measure AI effectiveness (lines generated vs. lines written)

---

### Persona 5: Pesquisador/Contributor (SDD Evangelist)

**Profile**:
- Studying SDD, API design, or AI-assisted development
- Contributing to SDD toolkit / documentation
- May be academic or industry researcher
- Deep technical knowledge (can handle advanced topics)

**Goals**:
- ✅ Understand complete SDD theory & best practices
- ✅ Review all patterns (REST, Async, GraphQL, gRPC)
- ✅ Study AI assistance mechanisms
- ✅ Contribute improvements to docs/toolkit

**Recommended Path** (20+ hours, self-directed):

| # | Document | Time | Purpose |
|---|----------|------|---------|
| 1 | [docs/fundamentals/](./fundamentals/) (all 5 files) | 2.5h | Foundation |
| 2 | [docs/security/](./security/) (all 5 files) | 2.5h | Security deep-dive |
| 3 | [docs/ai-ides/](./ai-ides/) (all guide files) | 2h | AI IDE integration patterns |
| 4 | [docs/coding-practices/](./coding-practices/) (all files) | 1.5h | Coding standards |
| 5 | [docs/advanced/](./advanced/) (both files) | 2h | Advanced patterns (Prompts library, RAG, MCP agents) |
| 6 | [docs/migration/](./migration/) (all files) | 2h | Migration patterns |
| 7 | [docs/tools/](./tools/) (all files) | 1.5h | Tooling ecosystem |
| 8 | [ks/SPEC_TEMPLATE.md](../ks/SPEC_TEMPLATE.md) | 1.5h | Master template analysis |
| 9 | [examples/orders-migration/](../examples/orders-migration/) (all files) | 3h | Practical case study |
| 10 | [docs/references.md](./references.md) | 1h | External references |

**Deep Dives** (Optional):
- Pattern comparison: [REST](../ks/specs/) vs [Async](../ks/specs/) vs [GraphQL](../ks/specs/) vs [gRPC](../ks/specs/)
- Tool analysis: [kiro-overview.md](./tools/kiro-overview.md), [spec-kit-overview.md](./tools/spec-kit-overview.md), [tessl-overview.md](./tools/tessl-overview.md)
- Research: [ai-risks-and-sdd-mitigation.md](./security/ai-risks-and-sdd-mitigation.md) + implement new mitigations

**Contribution Ideas**:
- 📝 Add new pattern (gRPC, GraphQL detailed guide)
- 🛠️ Create tool wrapper (Semgrep rules, SonarQube plugin)
- 🧪 Case study: migrate real legacy service
- 📚 Academic paper: SDD + AI reduction in hallucinations

---

## 2. Document Dependency Matrix

```
┌─────────────────────────────────────────────────────────┐
│  TIER 1: Foundation (Start here - all personas)       │
├─────────────────────────────────────────────────────────┤
│  concepts.md                           (30 min)        │
│  SPEC_TEMPLATE.md (Sections 1-3)      (1 hour)         │
│  examples/orders-migration/README.md   (15 min)        │
└─────────────────────────────────────────────────────────┘
              ↓↓↓ Depends On
┌─────────────────────────────────────────────────────────┐
│  TIER 2: Specialized (Depends on role)                │
├─────────────────────────────────────────────────────────┤
│  workflow.md                  → ks-repo-structure.md   │
│  use-cases.md                 → concepts.md            │
│  sdd-adoption-strategy.md     → concepts.md, workflow  │
│  sdd-security.md              → concepts.md            │
│  ai-enhanced-sdd.md           → workflow.md            │
│  [ides]/[IDE]-sdd-guide.md    → ai-enhanced-sdd.md    │
│  ks/services/[lang]/README.md → SPEC_TEMPLATE.md      │
│  examples/orders-migration/   → SPEC_TEMPLATE.md      │
└─────────────────────────────────────────────────────────┘
              ↓↓↓ Depends On
┌─────────────────────────────────────────────────────────┐
│  TIER 3: Advanced (Deep dives)                         │
├─────────────────────────────────────────────────────────┤
│  migration/sdd-migration-guide.md              Tier 2  │
│  security/appsec-tools.md                      workflow│
│  advanced/prompts-library.md                   ai-ides │
│  advanced/rag-mcp-agents.md                    advanced│
└─────────────────────────────────────────────────────────┘
```

---

## 3. Discovery Query Guide

"I need to [ACTION]..." → Find this document:

### Design
- "**Create a new service spec**" 
  → [ks/SPEC_TEMPLATE.md](#) + [examples/orders-migration/SPEC.md](#)

- "**Choose API format (REST vs Async vs GraphQL)**" 
  → [ks/SPEC_TEMPLATE.md](#) Section 2

- "**Design security into my spec**" 
  → [docs/security/sdd-security.md](#)

### Implementation
- "**Scaffold Node.js/TypeScript service**" 
  → [ks/services/node/README.md](#) + [examples/orders-migration/HOW_TO_USE_SPEC.md](#)

- "**Use Copilot to generate code from spec**" 
  → [docs/ai-ides/github-copilot-sdd-guide.md](#)

- "**Know testing strategy**" 
  → [examples/orders-migration/SPEC.md](#) Section 6

### Standards
- "**Know our coding quality rules**" 
  → [docs/coding-practices/15-vibe-coding-rules.md](#)

- "**Setup linting & formatters**" 
  → [docs/coding-practices/code-standardization-tools.md](#)

- "**Configure SAST for my repos**" 
  → [docs/security/sast-tools.md](#)

### Organization
- "**How do we organize specs/code?**" 
  → [docs/fundamentals/ks-repo-structure.md](#)

- "**Who reviews what?**" 
  → [MAINTENANCE.md](#) (governance)

- "**What's the SDD workflow exactly?**" 
  → [docs/fundamentals/workflow.md](#)

### Learning
- "**I'm new, where do I start?**" 
  → This file (READING_MAP.md) → follow your persona

- "**Why bother with specs in 2026?**" 
  → [docs/fundamentals/concepts.md](#) or [use-cases.md](#)

- "**How does AI help with SDD?**" 
  → [docs/ai-ides/ai-enhanced-sdd.md](#)

---

## 4. Time Estimates (Full Context)

| Role | Tier | Minimal | Recommended | Complete |
|------|------|---------|------------|----------|
| Iniciante | 1-2 | 4h | **8h** | 12h |
| Developer | 1-2 | 6h | **14h** | 18h |
| Architect | 1-3 | 8h | **18h** | 24h |
| Tech Lead | 1-3 | 10h | **20h** | 28h |
| Pesquisador | 1-3 | 12h | **25h** | 40h+ |

**Recommended**: Allocate 6-8 hours over 2-3 weeks (not all at once)

---

## 5. How to Use This Map

### For Self-Onboarding (New Team Member)

1. Identify your persona (Sections 1)
2. Follow "Recommended Path" table for your persona
3. Mark docs as you read them (checkbox or notes)
4. When stuck, use "When Stuck" guidance
5. Come back to this map when adding new responsibilities

### For Managers (Team Onboarding)

1. Give each hire this READING_MAP.md
2. Assign recommended path for their persona (4-6 weeks)
3. Weekly 1:1: "What did you read? Questions?"
4. Code review: "Does PR follow SDD patterns?"
5. Monthly: Sync on adoption % across team

### For Architects (Knowledge Review)

1. Run quarterly: "What tier-1 docs might be outdated?"
2. Review [MAINTENANCE.md](#) ownership matrix
3. Check doc versions (last updated date)
4. Update per [MAINTENANCE.md](#) pre-merge checklist

---

## 6. Quick Links by Topic

### 📖 SDD Philosophy
- [concepts.md](#) — Core ideas
- [workflow.md](#) — Step-by-step process
- [use-cases.md](#) — When to use (ROI)
- [sdd-adoption-strategy.md](#) — Org adoption

### 🔧 Specification
- [SPEC_TEMPLATE.md](#) — Master template any format
- [examples/orders-migration/](#) — Real worked example
- [docs/tools/spec-kit-overview.md](#) — Tooling

### 🛡️ Security
- [sdd-security.md](#) — Security patterns
- [appsec-tools.md](#) — Tools integration
- [sast-tools.md](#) — Static analysis
- [ai-risks-and-sdd-mitigation.md](#) — AI safety

### 💻 Implementation
- [ks/services/node/README.md](#), [java/README.md](#), [python/README.md](#)
- [examples/orders-migration/HOW_TO_USE_SPEC.md](#)
- [code-standardization-tools.md](#)

### 🤖 AI-Assisted Development
- [ai-enhanced-sdd.md](#)
- [github-copilot-sdd-guide.md](#) (you use this one)
- [other-ides-sdd-guides.md](#) (Cursor, Windsurf, Devin, Claude)

### 📚 Advanced
- [prompts-library.md](#) — IA prompts for SDD
- [rag-mcp-agents.md](#) — Agent patterns
- [docker-optimization-guide.md](#), [docker-security-performance.md](#)

### 🏛️ Governance
- [READING_MAP.md](#) — This file (navigation)
- [MAINTENANCE.md](#) — Ownership, cadence, updates
- [ks-repo-structure.md](#) — KS organization

---

## 7. Keeping This Map Updated

**Frequency**: Quarterly review

**Trigger**: When docs added/removed/deeply updated

**Who**: [MAINTENANCE.md](#) section "Documentation Ownership"

**How**:
1. Run: `find docs/ -type f -name "*.md" | wc -l` → compare with Tier counts
2. Check timestamps: `git log --date=short docs/` → last 3 months updated?
3. Update this map: Add new docs to appropriate persona paths
4. Update MAINTENANCE.md: Add new owner if needed

---

**Version**: 1.0.0  
**For**: All team members (select path by persona)  
**Next Review**: Q3 2026

