# Feature Roadmap Development Guide

**Purpose**: Comprehensive guide for creating feature roadmaps and baseline inventory documents for software projects.

**Last Updated**: 2025-01-27

---

## 1. Document Architecture

### Two-Document Strategy

**When to split into two documents:**
- Project has 5+ implemented features worth documenting
- Clear separation between "what exists" vs "what's planned"
- Need to reference current state frequently while planning

**Document 1: Current-State-Baseline Inventory**
- Purpose: Single source of truth for what's already built
- Audience: Engineers, QA, new team members
- Update frequency: After each feature completion

**Document 2: Feature Roadmap**
- Purpose: Forward-looking plan with priorities and specifications
- Audience: Product, engineering, leadership
- Update frequency: Sprint planning, quarterly reviews

**When to use single document:**
- Greenfield projects with <3 implemented features
- Rapid prototyping phase (everything in flux)
- Small team (<5 people) with high context

---

## 2. Required Sections

### For Feature Roadmap

| Section | Purpose | Required? |
|---------|---------|-----------|
| **Development Philosophy** | State assumptions about migrations, speed vs quality tradeoffs | ✅ Always |
| **Performance Targets** | Define measurable success criteria | ✅ Always |
| **Feature Specifications** | Core feature descriptions with acceptance criteria | ✅ Always |
| **Build Order** | Dependency-aware implementation sequence | ✅ Always |
| **Definition of Done** | Feature completion checklist template | ✅ Always |
| **Risk Register** | Known risks with mitigation strategies | ✅ For projects >3 months |
| **Out of Scope** | Explicit exclusions to manage expectations | ✅ For projects >5 features |
| **Testing Strategy** | Test coverage requirements per feature type | ✅ For production systems |
| **Versioning Strategy** | Release planning, feature flags, migration approach | ⚠️ Optional until v1.0 |

### For Baseline Inventory

| Section | Purpose | Required? |
|---------|---------|-----------|
| **Database Schema** | Tables, fields, relationships | ✅ If using database |
| **Features Implemented** | What's already working | ✅ Always |
| **What's NOT Implemented** | Known gaps and missing features | ✅ Always |
| **Technical Debt** | Issues that need future attention | ⚠️ If debt exists |
| **Development Environment** | Tech stack, tools, platforms | ✅ Always |

---

## 3. Development Philosophy Section

### Purpose
Set explicit expectations about development priorities, especially during pre-launch vs post-launch phases.

### Key Questions to Address
- **Speed vs consistency**: Are we optimizing for iteration speed or data integrity?
- **Migration policy**: Do schema changes require migrations, or can we break things?
- **Quality bar**: What level of polish is expected before shipping?
- **Reversibility**: Do features need rollback capability?

### Template
```markdown
## 🎯 Development Philosophy

> **[Core Principle Statement]**
> [2-3 sentences explaining the rationale and implications]

### Key Policies
- **[Policy Area 1]**: [Specific approach]
- **[Policy Area 2]**: [Specific approach]
- **[Policy Area 3]**: [Specific approach]
```

### Examples
- "Speed over data consistency during development" (pre-launch)
- "Zero data loss migrations required" (post-launch)
- "Feature flags for all new features >1 week effort" (continuous delivery)
- "Offline-first architecture, sync is optional" (mobile apps)

---

## 4. Performance Targets

### Purpose
Establish measurable success criteria to prevent performance regressions and guide optimization efforts.

### What to Measure

**User-facing operations** (always include):
- Page load times
- Search/filter response times
- Save/submit operation latency
- Render performance (FPS for animations)

**Background operations** (include if applicable):
- Batch processing throughput
- Sync operation duration
- Cache hit rates
- Database query performance

### Table Format
```markdown
| Operation | Target P50 | Target P95 | Context |
|-----------|-----------|-----------|---------|
| [Action] | [Median] | [95th percentile] | [Dataset size/conditions] |
```

### Guidelines
- Use **P50 and P95** percentiles (not averages - they hide outliers)
- Include **context** (e.g., "with 10,000 records", "on 3G network")
- Targets should be **achievable but aspirational** (2x better than current if optimizing)
- Focus on **user-perceived latency**, not internal metrics

### Common Targets
- UI interactions: <100ms P50, <200ms P95
- Full page loads: <1s P50, <2s P95
- API calls: <200ms P50, <500ms P95
- Animations: 60fps (16ms frame budget)

---

## 5. Feature Specification Template

### Standard Structure

```markdown
## [FX]: [Feature Name]

**Priority**: [P0/P1/P2/P3]
**Status**: [Not Started / In Progress / Completed]
**Estimated Effort**: [S/M/L/XL or weeks]
**Dependencies**: [List other features or external systems]

### Problem
[2-3 sentences: What user need does this solve?]

### Solution
[1 paragraph: High-level approach to solving the problem]

### Current State
[What's already implemented? Use ✅⚠️❌ indicators]

### What Needs Building
[Specific components, screens, APIs, or data models required]

### Acceptance Criteria
- [ ] [Testable, specific criterion]
- [ ] [Testable, specific criterion]
- [ ] [Testable, specific criterion]

### Edge Cases & Questions
- **Q**: [Ambiguous scenario or corner case]
  **A**: [Current decision or "TBD"]

### Technical Notes
[Implementation details, performance considerations, architectural decisions]

### Definition of Done
- [ ] Implementation complete
- [ ] Unit tests written
- [ ] Integration tests passing
- [ ] Documentation updated
- [ ] Performance targets met
- [ ] Accessibility reviewed
- [ ] Code reviewed and merged
```

### Writing Good Acceptance Criteria

**Good criteria are:**
- **Testable**: Can verify pass/fail objectively
- **Specific**: No ambiguous language like "fast" or "user-friendly"
- **User-focused**: Describe behavior, not implementation
- **Independent**: Each criterion stands alone

**Avoid:**
- Implementation details ("Use Redux for state")
- Vague outcomes ("Improve performance")
- Multiple conditions in one bullet ("Users can login AND see dashboard")
- Non-functional fluff ("Code should be clean")

### Edge Cases Documentation

**Purpose**: Capture ambiguity early without blocking progress.

**Format:**
```markdown
- **Q**: [Specific scenario or question]
  **A**: [Decision, or "TBD - revisit in [Feature/Phase]"]
```

**When to document:**
- Conflicting requirements between features
- Rare user flows (<5% usage)
- Data integrity concerns
- Cross-platform differences
- Internationalization edge cases

---

## 6. Build Order & Dependencies

### Purpose
Sequence features to minimize rework and unblock parallel workstreams.

### Dependency Types
1. **Hard dependency**: Feature B cannot function without Feature A
2. **Soft dependency**: Feature B is easier to build after Feature A
3. **Data dependency**: Feature B needs data model from Feature A
4. **UI dependency**: Feature B reuses components from Feature A

### Build Order Principles
- **Foundation first**: Data models, auth, core services
- **Simple before complex**: Build confidence with quick wins
- **Vertical slices**: Complete one user flow end-to-end before next
- **Defer polish**: Get functional features working before enhancements

### Table Format
```markdown
| Phase | Features | Rationale | Duration |
|-------|----------|-----------|----------|
| Phase 1 | [F0, F1] | [Why these first] | [X weeks] |
| Phase 2 | [F2, F3] | [Why these next] | [X weeks] |
```

---

## 7. Risk Register

### Purpose
Proactively identify risks to manage expectations and plan mitigation.

### Risk Categories
- **Technical**: Complexity, unknowns, third-party dependencies
- **Resource**: Team capacity, skill gaps, budget constraints
- **Schedule**: Aggressive timelines, scope creep, blocking dependencies
- **Quality**: Technical debt, insufficient testing, performance unknowns
- **External**: API changes, platform limitations, regulatory requirements

### Table Format
```markdown
| Risk | Likelihood | Impact | Mitigation | Owner |
|------|------------|--------|------------|-------|
| [Risk description] | [High/Med/Low] | [High/Med/Low] | [How to reduce probability or impact] | [Role, not name] |
```

### Mitigation Strategies
- **Avoid**: Change approach to eliminate risk
- **Reduce**: Add safeguards to lower probability
- **Transfer**: Use third-party service or library
- **Accept**: Acknowledge and monitor, no action yet

### Example Risks
- "Database query performance degrades with >10K records" (Technical, High impact)
- "Design system not finalized, may require UI rework" (Quality, Medium impact)
- "Only one engineer knows backend codebase" (Resource, High impact)

---

## 8. Out of Scope

### Purpose
Explicitly state what will NOT be built to prevent scope creep and align expectations.

### Categories
- **Deferred features**: Good ideas, but not now
- **Non-goals**: Intentionally excluded functionality
- **Platform limitations**: Features blocked by external constraints
- **Anti-features**: Things we're choosing not to do

### Format
```markdown
## Out of Scope

### Deferred to Post-Launch
- [Feature]: [Why not now]
- [Feature]: [Why not now]

### Intentionally Excluded
- [Feature]: [Philosophical or strategic reason]

### Technical Limitations
- [Feature]: [What blocks it, when might it be possible]
```

### Writing Tips
- Be specific (not "advanced features" but "bulk operations on >100 items")
- Explain rationale briefly (helps avoid repeated requests)
- Note conditions for reconsideration ("after we have 10K users")

---

## 9. Testing Strategy

### Purpose
Define test coverage requirements to ensure quality without over-testing.

### Test Types by Feature Complexity

| Feature Complexity | Unit Tests | Integration Tests | E2E Tests | Manual Testing |
|-------------------|------------|-------------------|-----------|----------------|
| Simple CRUD | ✅ Required | ⚠️ Optional | ❌ Skip | Smoke test only |
| Business Logic | ✅ Required | ✅ Required | ⚠️ Optional | Full flow |
| User Flows | ⚠️ Optional | ✅ Required | ✅ Required | Full flow + edge cases |
| External APIs | ✅ Required (mocked) | ✅ Required (sandboxed) | ⚠️ Optional | Staging environment |

### Coverage Targets
- **Critical paths**: 90%+ code coverage
- **Business logic**: 80%+ code coverage
- **UI components**: 60%+ coverage (focus on interactions)
- **Scripts/utilities**: 70%+ coverage

### What NOT to Test
- Third-party library internals
- Framework code (e.g., React, Vue internals)
- Generated code (unless customized)
- Trivial getters/setters
- Code marked as technical debt to be removed

### Migration Testing
- **Pre-launch projects**: Skip migration tests entirely
- **Production systems**: Require migration tests for schema changes
- **Versioned APIs**: Require backward compatibility tests

---

## 10. Versioning Strategy

### Semantic Versioning (SemVer)

**Format**: MAJOR.MINOR.PATCH (e.g., 2.4.1)

- **MAJOR**: Breaking changes (API changes, removed features)
- **MINOR**: New features (backward compatible)
- **PATCH**: Bug fixes (backward compatible)

**When to use**: Public APIs, libraries, versioned releases

### Feature Flags

**Purpose**: Deploy code without enabling features, enabling gradual rollouts and A/B testing.

**Flag Types**:
- **Release flags**: Hide incomplete features (remove after launch)
- **Ops flags**: Kill switches for problematic features (keep long-term)
- **Experiment flags**: A/B test variants (remove after decision)
- **Permission flags**: Role-based feature access (keep long-term)

**When to use**:
- Features requiring >1 week development
- High-risk changes affecting core flows
- Features needing gradual rollout
- A/B testing opportunities

### Migration Strategy

**Pre-launch (no users):**
- Schema changes without migrations acceptable
- Data loss acceptable (dev/staging only)
- Focus on iteration speed

**Post-launch (production users):**
- All schema changes require migrations
- Backward compatibility for N-1 version
- Rollback plan for every deployment
- Blue-green or canary deployments

---

## 11. Baseline Inventory Guidelines

### Purpose
Document the current state of the system to provide context for roadmap planning.

### Implementation Status Taxonomy

| Symbol | Status | Meaning |
|--------|--------|---------|
| ✅ | Complete | Fully implemented and tested |
| ⚠️ | Partial | Basic implementation exists, missing features/polish |
| ❌ | Missing | Not implemented at all |
| 🚧 | In Progress | Currently being built |

### Database Schema Documentation

**Required fields:**
- Table name
- Status (✅⚠️❌)
- Key fields (5-7 most important columns)
- Notes (relationships, indexes, constraints)

**Format:**
```markdown
| Table | Status | Key Fields | Notes |
|-------|--------|------------|-------|
| `table_name` | ✅ | id, user_id, created_at | Foreign key to users |
```

### Features Implemented

**Structure by capability area:**
```markdown
### ✅ [Feature Area] (Status)
**Screens**:
- [Screen name] (`file_path.ext`)

**Capabilities**:
- ✅ [Specific capability]
- ✅ [Specific capability]
- ⚠️ [Partial capability with gaps noted]

**UI Features**:
- ✅ [Specific UI element or interaction]
```

### Technical Debt Classification

| Severity | Definition | Action Timeline |
|----------|------------|-----------------|
| **Critical** | Blocks new features, causes data loss | Fix immediately |
| **High** | Performance degradation, poor UX | Fix within 1 sprint |
| **Medium** | Code quality issues, maintainability | Fix within 1 quarter |
| **Low** | Nice-to-haves, cosmetic issues | Fix when convenient |

**Format:**
```markdown
| Issue | Severity | Notes |
|-------|----------|-------|
| [Specific problem] | [Critical/High/Medium/Low] | [Impact and context] |
```

---

## 12. Writing Style Guidelines

### Tone & Voice
- **Technical precision**: Use exact terms (avoid "thing", "stuff")
- **Active voice**: "User creates workout" not "Workout is created"
- **Present tense**: "System validates input" not "will validate"
- **Imperative for tasks**: "Add unit tests" not "Unit tests should be added"

### Markdown Formatting Standards

**Headers:**
- H1 (`#`): Document title only
- H2 (`##`): Major sections
- H3 (`###`): Subsections
- H4 (`####`): Rarely needed, avoid deeper nesting

**Lists:**
- Use `-` for unordered lists (not `*` or `+`)
- Use `1.` for ordered lists
- Indent nested lists with 2 spaces

**Emphasis:**
- `**bold**`: Important terms, section labels
- `*italic*`: Emphasis within sentences (use sparingly)
- `` `code` ``: File names, variables, technical terms
- ` ```language `: Code blocks (always specify language)

**Tables:**
- Always include header row with separator (`|---|---|`)
- Align content consistently (left-align text, right-align numbers)
- Keep cell content concise (<15 words per cell)

**Emojis:**
- ✅: Completed, implemented, required
- ❌: Not implemented, excluded, blocked
- ⚠️: Partial, warning, needs attention
- 🚧: In progress, under construction
- 🎯: Goal, target, philosophy statement
- Use consistently, max 3-4 types per document

### Tables vs Prose

**Use tables for:**
- Structured data with 3+ consistent fields
- Comparisons across dimensions
- Status tracking
- Reference material

**Use prose for:**
- Explanations and rationale
- User stories and scenarios
- Complex logic or workflows
- Anything requiring >2 sentences per item

---

## 13. Quality Checklist

### Completeness Criteria

**Feature Roadmap:**
- [ ] Every feature has Priority and Status
- [ ] All features have at least 3 acceptance criteria
- [ ] Build order is explicitly sequenced
- [ ] Dependencies are documented
- [ ] Performance targets exist for user-facing operations
- [ ] Risk register has 5-10 entries
- [ ] Out of scope has 10+ items

**Baseline Inventory:**
- [ ] All database tables documented
- [ ] Implementation status uses consistent symbols (✅⚠️❌)
- [ ] Technical debt is categorized by severity
- [ ] Tech stack is fully specified

### Consistency Checks
- [ ] Feature IDs are sequential and referenced consistently (F0, F1, F2...)
- [ ] Status labels match across all tables (use same terms)
- [ ] File paths are absolute and accurate
- [ ] Links between documents work (if cross-referencing)
- [ ] Terminology is consistent (pick one term, stick with it)

### Actionability Validation
- [ ] Every feature has a next step or owner
- [ ] Acceptance criteria are testable (no vague terms)
- [ ] Edge cases have decisions or "TBD" with context
- [ ] Risks have mitigation strategies
- [ ] No orphaned sections (every section referenced somewhere)

### Readability
- [ ] Table of contents for docs >1000 words
- [ ] Section headers are scannable (clear, concise)
- [ ] No paragraphs >5 sentences
- [ ] Code blocks have syntax highlighting
- [ ] Consistent use of emojis and formatting

---

## 14. Common Pitfalls to Avoid

### Bad Feature Descriptions

**Avoid:**
- **Implementation-first thinking**: Describing HOW instead of WHAT/WHY
  - Bad: "Add Redux store for user state"
  - Good: "Enable users to persist login across sessions"

- **Vague success criteria**: Non-measurable outcomes
  - Bad: "Improve performance"
  - Good: "Reduce page load time to <1s P50"

- **Kitchen sink features**: Combining multiple unrelated capabilities
  - Bad: "User profile with settings, notifications, and analytics"
  - Good: Split into 3 separate features

- **No user value stated**: Missing the "why"
  - Bad: "Add caching layer"
  - Good: "Add caching to reduce API costs by 80% and improve load times"

- **Unrealistic scope**: Features that would take months
  - Bad: "Build AI-powered recommendation engine"
  - Good: "Show 'users also liked' based on simple collaborative filtering"

### Documentation Anti-Patterns

- **Copy-paste sections**: Identical content across features (shows lack of thought)
- **Orphaned references**: Linking to non-existent features or files
- **Stale information**: Not updating baseline after features ship
- **Over-engineering planning**: Spending more time documenting than building
- **Scope creep in docs**: Adding features to roadmap without removing others
- **Missing rationale**: Stating decisions without explaining why

---

## 15. Maintenance & Updates

### When to Update Roadmap
- **After sprint planning**: Adjust priorities and statuses
- **When priorities shift**: Move features up/down based on business needs
- **After completing features**: Mark as ✅, update baseline inventory
- **When risks materialize**: Update risk register with learnings
- **Quarterly reviews**: Re-evaluate out of scope, performance targets

### When to Update Baseline
- **After feature launches**: Move from roadmap to baseline
- **When discovering tech debt**: Add to technical debt section
- **After schema changes**: Update database documentation
- **When dependencies change**: Update tech stack section

### Versioning the Documents
- Include "Last Updated" date at top
- Use git to track changes (commit messages explain why)
- Tag major milestones (e.g., "v1.0-launch", "q2-2025-planning")

---

## 16. Template Quick Reference

### Minimal Feature Entry
```markdown
## [FX]: [Feature Name]
**Priority**: [P0-P3] | **Status**: [Status] | **Effort**: [S/M/L/XL]

### Problem
[What user need does this solve?]

### Acceptance Criteria
- [ ] [Criterion 1]
- [ ] [Criterion 2]
- [ ] [Criterion 3]
```

### Minimal Performance Target
```markdown
| Operation | Target P50 | Target P95 | Context |
|-----------|-----------|-----------|---------|
| [User action] | [<Xms] | [<Yms] | [Conditions] |
```

### Minimal Risk Entry
```markdown
| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| [What could go wrong] | [H/M/L] | [H/M/L] | [How to address] |
```

---

**End of Guide**

*Use this document as a reference when creating or updating feature roadmaps and baseline inventories. Adapt sections based on project size, phase, and team needs.*
