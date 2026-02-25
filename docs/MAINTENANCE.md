# MAINTENANCE.md — Documentation Governance & Ownership

**Purpose**: Define how SDD documentation is maintained, reviewed, and evolved.

**Audience**: Tech leads, architects, documentation owners, all contributors

**Last Updated**: 2026-02-25  
**Review Cycle**: Quarterly (every 3 months)

---

## 1. Documentation Ownership Matrix

### By Section

| Section | Owner | Backup | Responsibility | Update Cadence |
|---------|-------|--------|-----------------|-----------------|
| `docs/fundamentals/` | @tech-lead | @architect | SDD philosophy, workflow, concepts | Quarterly |
| `docs/security/` | @security-lead | @architect | Security patterns, AppSec, risk | Monthly |
| `docs/ai-ides/` | @ai-lead | @frontend-lead | IDE tools, Copilot, Claude, Cursor, etc | Bi-weekly |
| `docs/coding-practices/` | @dev-lead | @qa-lead | Code standards, linting, testing | Quarterly |
| `docs/migration/` | @platform-lead | @tech-lead | Docker, infrastructure, legacy migration | Monthly |
| `docs/tools/` | @devops-lead | @platform-lead | Kiro, Spec-kit, Tessl, other tools | Quarterly |
| `docs/advanced/` | @research-lead | @ai-lead | Prompts, RAG, MCP agents, research | As-needed |
| `ks/SPEC_TEMPLATE.md` | @tech-lead | @architect | Master template (agnóstico) | Quarterly |
| `ks/services/` | @platform-lead | @dev-lead | Service templates (Node/Java/Python) | Bi-annually |
| `examples/` | @dev-lead | @tech-lead | Case studies, migration examples | As-needed |
| `docs/READING_MAP.md` | @tech-lead | @ai-lead | Navigation guide (this repo) | Quarterly |
| `docs/MAINTENANCE.md` | @tech-lead | — | This governance (self-maintaining) | Annually |

**Roles Definition**:
- **@tech-lead**: Overall SDD strategy, architecture decisions, team guidance
- **@architect**: Infrastructure, security models, scalability patterns
- **@dev-lead**: Coding standards, service templates, implementation guides
- **@ai-lead**: AI tooling (Copilot, Claude, etc), prompt engineering, LLM safety
- **@security-lead**: AppSec, SAST tools, JWT/auth patterns, compliance
- **@platform-lead**: Docker, Kubernetes, CI/CD, infrastructure-as-code
- **@devops-lead**: Monitoring, logging, deployment tooling
- **@research-lead**: Long-term patterns, advanced topics, academic collaboration

---

## 2. Update Cadence & Process

### Quarterly Review (Every 3 Months)

**When**: First week of Q1, Q2, Q3, Q4

**Owners**: @tech-lead + section owners

**Process**:
```
1. Audit (1 day)
   - List all docs in section
   - Check: outdated? broken links? new section needed?
   - Answer: "Is this doc still accurate?"
   
2. Update (2-3 days)
   - Fix: version numbers (Node 18→20, OpenAPI 3.1, etc)
   - Fix: links (internal, external)
   - Fix: examples (still work?)
   - Add: new tools/frameworks if emerged
   
3. Review (1 day)
   - PR review (backup owner approves)
   - Merge with changelog entry
   
4. Communicate (1 day)
   - Slack: "Docs updated in Q1 2026: security/ now covers [x]"
   - READING_MAP.md: update timestamps
```

**Success Criteria**:
- ✅ All docs have "Last Updated: [date]" header
- ✅ All version numbers current (Node, Copilot, etc)
- ✅ All links verified (no 404s)
- ✅ Timestamp in git log within 1 week of review

### Monthly Updates (Time-Sensitive Sections)

**Sections**: `docs/ai-ides/`, `docs/security/`

**Why Monthly**: Tools evolve, security patches, AI models update

**Owners**: @ai-lead (ai-ides), @security-lead (security)

**Process**:
1. Weekly: Scan for new releases/breaches (15 min)
2. Monthly (1st Friday): Batch updates, test, PR, merge
3. Changelog: Note what changed

**Examples of Monthly Changes**:
- Copilot: new features (GitHub Copilot Agent, etc)
- Claude: new model available (3.5 Sonnet → 4 Claude)
- Security: new SAST vuln (Log4j CVE-era)
- Node.js/Python/Java: patch releases (18.20.0 → 18.20.1)

### Bi-Annually (Services & Tools)

**Sections**: `ks/services/`, `docs/tools/`, `docs/advanced/`

**When**: Midway through year (July) + end of year (December)

**Why**: Services stable, evolve slower. Tools mature quarterly.

**Process**:
1. Review last 6 months: What was different in production?
2. Update: Stack versions, frameworks, patterns
3. Add: New service type needed? (WASM, Edge, Blockchain? :))
4. Deprecate: Mark old patterns as obsolete

---

## 3. Pre-Merge Checklist (All PRs)

**Every PR that touches documentation must satisfy**:

- [ ] **Title is descriptive** (e.g., "docs: update Copilot 2026 features" not "update docs")

- [ ] **Changelog entry added** (see Section 4 format)

- [ ] **Headers are present**:
  - [ ] Title (`# ...`)
  - [ ] Last Updated (`**Last Updated**: 2026-02-25`)
  - [ ] Version info (if applicable)
  - [ ] Purpose (first 1-2 lines explain why this doc exists)

- [ ] **Links verified**:
  - [ ] Internal links correct: [docs/concepts.md](#) (relative paths)
  - [ ] External links alive (curl -I https://example.com/)
  - [ ] No broken references to non-existent sections

- [ ] **Code examples work** (if included):
  - [ ] Tested locally (npm install, docker-compose up, etc)
  - [ ] Syntax highlight correct (bash, typescript, yaml, json)
  - [ ] Comments explain each major step

- [ ] **Formatting consistent**:
  - [ ] H1 (`#`) for title, H2/H3 (`##`, `###`) for sections
  - [ ] Tables aligned (use `|` syntax)
  - [ ] Code blocks fenced (` ```lang ` `)
  - [ ] Lists use `-` or `1.` (not mixed)
  - [ ] No trailing whitespace

- [ ] **Tone consistent**:
  - [ ] Technical but accessible (not jargon-heavy)
  - [ ] Active voice where possible ("you implement" not "implementation is done")
  - [ ] Second person ("you") for guides, third person for concepts
  - [ ] No regional slang, gender bias, ableist language

- [ ] **References complete**:
  - [ ] External tools linked (OpenAPI, TypeScript, etc)
  - [ ] Related docs mentioned (see "References" section)
  - [ ] Attribution if based on external source

- [ ] **For new files**:
  - [ ] Added to READING_MAP.md (correct persona, tier, time)
  - [ ] Ownership assigned in MAINTENANCE.md
  - [ ] Exists in correct folder (`docs/`, `ks/`, `examples/`)

- [ ] **Review by section owner** (or backup)
  - [ ] At least 1 approval
  - [ ] No "changes requested" unresolved

---

## 4. Changelog Format

**File**: `docs/CHANGELOG.md` (to be created)

**Entry Format** (for each PR):

```markdown
## [Date: 2026-02-25] — Updates

### docs/ai-ides/github-copilot-sdd-guide.md
- ✨ Added: Section on Copilot Agent (2026 feature)
- 🔄 Updated: Node.js version 18 → 20
- 🐛 Fixed: Broken link to Cursor guide

### ks/SPEC_TEMPLATE.md
- ✨ Added: gRPC example (Section 4.4.2)
- 📝 Clarified: Security section mandates JWT by default

### docs/security/sdd-security.md
- 🔄 Updated: SQL injection pattern (PostgreSQL 15 specific)
- ⚠️ Deprecated: RSA-2048 (use RSA-4096 or ECDSA now)
```

**Legend**:
- ✨ Added: New content
- 🔄 Updated: Revised existing
- 🐛 Fixed: Corrected error
- ⚠️ Deprecated: Mark as outdated
- 🗑️ Removed: Content no longer relevant

---

## 5. Version Management (Tools & Frameworks)

**Version in Docs When**:
- Tool major version changes (Copilot API v1→v2, Node 18→20)
- Breaking change in how-to (TypeScript 5 generic constraints)
- Framework minimal version raised (Express 3→4, Spring Boot 2→3)

**Format in Doc**:

```markdown
### Stack Decisions

**Node.js**: 20 LTS (minimum 18, recommended 20+)

**Why**:
- ✅ Node 20: ES2024 features (BigInt, Array.fromAsync)
- ✅ Long-term support until April 2026
- ⚠️ Node 18: Legacy (EOL Sept 2025)
- ❌ Node 16: Ancient (EOL Sept 2023)

**Migration Path** (if stuck on 18):
1. Test on 20 locally (`nvm use 20`)
2. Update CI to 20 (node-version: 20)
3. Update Dockerfile FROM node:20-alpine
4. Gradual rollout (staging first, then prod)
```

**Update Trigger**:
- Minor version (20.1 → 20.2): ⏭️ don't list
- Major version (20 → 21): 📝 update docs immediately
- Breaking change: ⚠️ "**BREAKING**" header in changelog

---

## 6. Deprecation Policy

**When to Deprecate** (mark as ⚠️):

1. **Tool no longer maintained** → CVE risk
   Example: PHP 5.6 no longer supported (EOL 2018)
   ```markdown
   ⚠️ **DEPRECATED (Feb 2026)**: PHP versions below 8.1 are no longer supported.
      Migrate to PHP 8.1+ using [sdd-migration-guide.md](./migration/sdd-migration-guide.md).
   ```

2. **Better alternative available**
   Example: Async/await (newer) vs Promises (old)
   ```markdown
   ℹ️ **LEGACY PATTERN**: While callbacks still work, modern code uses async/await.
      See the async/await guide for the updated pattern.
   ```

3. **Security vulnerability**
   Example: JWT algorithm downgrade
   ```markdown
   🔴 **SECURITY ALERT (Do Not Use)**: HS256 with weak secrets.
      Migrate to RS256 (asymmetric) or ECDSA immediately.
      See [security/sdd-security.md](./security/sdd-security.md) (Section 5).
   ```

**How to Mark**:
- Deprecated: `⚠️ **DEPRECATED (Date)**:`
- Legacy: `ℹ️ **LEGACY PATTERN**:`
- Security Risk: `🔴 **SECURITY ALERT**:`
- Better Way: `💡 **MODERN**: Use ... instead of ...`

---

## 7. Documentation Template (For New Files)

**Copy this when creating new doc** (md file):

```markdown
# [Document Title]

**Purpose**: [One sentence: why does this doc exist?]

**Audience**: [Who should read this? Dev, architect, manager, etc?]

**Last Updated**: 2026-02-25  
**Maintainer**: @[owner-handle]  
**Review Cycle**: [Monthly/Quarterly/Annually]

---

## 1. Section Title

### Subsection

Content here...

---

## References

- Related doc: ../path/to/related.md
- External reference: https://example.com

---

**Version**: 1.0.0  
**Status**: ✅ Complete | 🟡 In Progress | ⚠️ Deprecated
```

**Required Sections** (minimum):
- Title
- Purpose (why reader should care)
- Last Updated
- Main content
- References
- Footer (version, status)

**Optional Sections**:
- Table of Contents (if > 5000 words)
- Troubleshooting (how-to docs)
- Examples (reference docs)
- Glossary (if many terms defined)

---

## 8. Link Management

### Internal Links (Within Repo)

**Format**: Relative paths + markdown link syntax

```markdown
❌ WRONG: ks/SPEC_TEMPLATE.md (file:///ks/SPEC_TEMPLATE.md)
❌ WRONG: concepts (/docs/fundamentals/concepts.md)
❌ WRONG: /docs/fundamentals/concepts.md
✅ CORRECT: [ks/SPEC_TEMPLATE.md](../ks/SPEC_TEMPLATE.md)
✅ CORRECT: [concepts](./fundamentals/concepts.md)
✅ CORRECT: [ordered migration](./migration/sdd-migration-guide.md)
```

**From**: `docs/ai-ides/github-copilot-sdd-guide.md`  
**To**: `ks/SPEC_TEMPLATE.md`  
**Use**: `ks/SPEC_TEMPLATE.md => ../../ks/SPEC_TEMPLATE.md`

### External Links

**Format**: Full URLs with https

```markdown
❌ WRONG: OpenAPI (spec.openapis.org)
❌ WRONG: types (typescriptlang.org/docs)
✅ CORRECT: [OpenAPI 3.1 Spec](https://spec.openapis.org/oas/v3.1.0)
✅ CORRECT: [TypeScript Docs](https://www.typescriptlang.org/docs/)
```

**Test links quarterly**:
```bash
# Install: npm install -g markdown-link-check
find docs/ -name "*.md" -exec markdown-link-check {} \;
```

---

## 9. How to Suggest Changes

### For Team Members

1. **Small fix** (typo, link, version update)
   → Make a PR directly, reference this MAINTENANCE.md
   
2. **Large change** (rewrite section, new doc)
   → Open issue first (template below)
   → Discuss with section owner
   → Then make PR

3. **Add new section**
   → Issue → Discuss → PR → Update READING_MAP.md + MAINTENANCE.md

### Issue Template

```markdown
# Title: [doc-path] — [what needs change]

## Context
Why is this needed? (gap, outdated tool, new pattern, etc)

## Proposed Change
What should we add/fix/remove?

## Acceptance Criteria
- [ ] Link to section owner's approval
- [ ] Follows READING_MAP.md
- [ ] Follows pre-merge checklist
- [ ] Links verified

## Effort Estimate
(e.g., "2 hours to research + write", "30 min to fix link")
```

### PR Review Process

1. **Self-review** (author):
   - Follow pre-merge checklist (Section 3)
   - Proofread for tone, clarity
   - Test code examples locally

2. **Section owner review** (1 approval required):
   - Accuracy + relevance
   - Consistency with policy
   - Changelog entry

3. **Merge** (by owner or author with 2nd approval):
   - Squash commit preferred
   - Message: "docs: [short desc]"
   - Update git tags if versioning

---

## 10. Quality Metrics

### Track These

```
1. Coverage: (# docs with "Last Updated" in last 3 months) / (total docs)
   Goal: 100% (all sections reviewed each quarter)

2. Link Health: (working links) / (total links)
   Goal: 99%+ (check quarterly with markdown-link-check)

3. Tool Version Freshness: (docs matching latest prod versions) / (total docs mentioning versions)
   Goal: 95%+ (within 1 minor version of prod)

4. Reader Satisfaction: Anonymous survey (1x/year)
   "Was docs helpful?" → target 4.0+ / 5.0 stars

5. Adoption: (team members cite docs in PRs) / (total PRs)
   Goal: 60%+ (e.g., "see READING_MAP for new hires")
```

### Report Quarterly

**To**: Engineering lead + team

**Format**: 1-slide summary
```
Q1 2026 Documentation Health:
- Coverage: 95% (4 docs overdue → assigned to owners)
- Link health: 98% (2 broken external links → fixed)
- Version freshness: 92% (Copilot updated to Agent API)
- Reader satisfaction: 4.2/5 (improve clarity in [x])
- Adoption: 55% (goal 60%)

Action items:
- @architect: update migration/ docs (overdue since Q4)
- @ai-lead: add Copilot Agent patterns (new feature)
- @tech-lead: simplify concepts.md (feedback says too dense)
```

---

## 11. Deprecation Examples

### Example 1: Framework Version

**Status**: Node 16 reached EOL Sept 2023

**Action**:
```markdown
### ✅ THEN (Pre-2024)
```
Node.js 16 LTS (recommended)
```

### ✅ NOW (Post-2024)
```
**DEPRECATED** (Feb 2024): Node 16 entered EOL.
Migrate to Node 20 using [node-upgrade-guide.md](#).

| Version | Status | EOL |
|---------|--------|-----|
| 20 LTS | ✅ Recommended | April 2026 |
| 18 LTS | ⚠️ Legacy | Sept 2025 |
| 16 LTS | 🔴 EOL | Sept 2023 |
```
```

### Example 2: Security Pattern

**Status**: JWT HS256 considered insecure with weak secrets

**Action**:
```markdown
### ❌ INSECURE (Do not use)
```typescript
// ⚠️ SECURITY RISK: Symmetric key (shared secret)
const secret = "my_secret_from_env";
jwt.sign(payload, secret, { algorithm: 'HS256' });
```
```

### ✅ SECURE (Use this)
```typescript
// ✅ Asymmetric key (private/public pair)
const privateKey = fs.readFileSync('private.pem', 'utf8');
jwt.sign(payload, privateKey, { algorithm: 'RS256' });
```
```
See [security/sdd-security.md](./security/sdd-security.md) (Section 5.3) for details.
```
```

---

## 12. Onboarding New Owners

**When**: Section owner changes roles, new section created, etc.

**Process** (2 hours):
1. **Knowledge transfer** (30 min)
   - Old owner: context, history, common questions
   - New owner: ask questions in live session

2. **Documentation audit** (30 min)
   - New owner reads entire section
   - Notes: "What's outdated?", "What's missing?"

3. **Update commitment** (30 min)
   - New owner commits to update cadence
   - Calendar: block time for reviews
   - Slack: add `@[new-owner]` to #sdd-docs channel

4. **First update** (1-2 hours)
   - New owner picks small fix/update
   - Makes PR, gets approved by tech-lead
   - Proves familiarity with process

---

## 13. Emergency Process (Critical Bugs/Security)

**Trigger**: Security vulnerability, critical error in docs affecting production

**Process** (fast-track, skip normal review):

1. **Report** → @tech-lead + @security-lead (Slack DM)
2. **Severity assessment** (5 min)
   - Critical: Security exploit possible
   - High: Compliance breach, data loss
   - Medium: Misleading info, broken link

3. **Fix** (15-30 min)
   - Create branch `docs/hotfix-[issue]`
   - Make minimal change (one thing)
   - Tag commit `[SECURITY]` or `[CRITICAL]`

4. **Review** (5-10 min)
   - Skip normal checklist, just verify correctness
   - One approval minimum (tech-lead or owner)

5. **Merge** (immediate)
   - Direct merge (don't squash, preserve commits)
   - Announce in #sdd-docs: "🔴 HOTFIX: [what was wrong]"

6. **Post-mortem** (next day)
   - Why did we miss this?
   - Process improvement?

---

## 14. FAQ (This Document)

**Q: I'm adding one sentence, do I need a full PR?**  
A: If it's a typo/obvious fix in one doc → direct PR is fine. If it's adding new info → use issue first.

**Q: How long should PRs be open?**  
A: Goal: merge within 1 business day. If stuck > 3 days → escalate to section owner.

**Q: Can multiple people own a section?**  
A: Recommended: 1 owner + 1 backup. More than 2 → unclear accountability. Exception: large sections like `ai-ides/` can have 2-3 owners (one per IDE).

**Q: What if owner is unavailable (vacation, leave)?**  
A: Backup owner takes over temporarily. Mention in Slack #sdd-docs so team knows who to ask.

**Q: Do all docs need code examples?**  
A: No. Concept docs (fundamentals/) need narrative + diagrams. How-to docs (guides/) need working code examples.

**Q: How do I report a broken link?**  
A: Slack #sdd-docs with link + context. Don't need to fix yourself (owner will).

**Q: What if I disagree with a doc decision?**  
A: Open issue → discuss with owner + tech-lead → may result in multiple "valid approaches" section, not one right answer.

---

## 15. Support Channels

### For Documentation Questions

- **Quick questions**: Slack #sdd-docs (team-level)
- **Design feedback**: GitHub issue (documented, searchable)
- **Ownership questions**: DM @tech-lead
- **Urgent (security)**: Ping @security-lead directly

### For SDD Implementation Questions

- **"How do I create a spec?"** → Read READING_MAP.md (your persona) + SPEC_TEMPLATE.md
- **"Can I use Y instead of X?"** → GitHub issue (document decision)
- **"Team thinks SDD is overkill"** → Reference [use-cases.md](#) + book sync with @tech-lead

---

## 16. Continuous Improvement

### Quarterly Retrospective

**When**: End of each quarter (end Q1, Q2, Q3, Q4)

**Attendees**: Section owners (20-30 min)

**Agenda**:
1. What worked well? (metrics from Section 10)
2. What didn't? (missed cadences, dropped issues)
3. What should we change? (process improvement)
4. Next quarter goals?

**Output**: 
- Update this MAINTENANCE.md if process changed
- Assign any new action items
- Communicate to team in #sdd-docs

### Annual Review

**When**: End of year (December)

**Scope**: Full audit of all docs

**Process**:
1. Inventory: List all docs, note ownership, dates
2. Health: Count metrics (coverage, links, versions)
3. Gaps: What sections missing? What docs stale?
4. Plan: Roadmap for next year (new sections, deprecations)

---

**Version**: 1.0.0  
**Status**: ✅ Active  
**Last Review**: 2026-02-25  

**Questions on this document?** → File GitHub issue or contact @tech-lead

