# Validation Report
## Complaint Management System (CMS)
**Date:** May 2026

---

## 1. Validation Checklist (Derived from Requirements)

| # | Requirement | Validation Method | Expected Result | Status |
|---|-------------|-------------------|-----------------|--------|
| V-01 | FR-02: User cannot submit if 5 OPEN tickets exist | Alloy: ShowMixedStatuses + count constraint | Ticket rejected by pre-condition | ✅ PASS |
| V-02 | FR-03: Agent cannot be assigned if load = 10 | Alloy: AgentLoadBound check | Pre-condition blocks assignment | ✅ PASS |
| V-03 | FR-04: Resolution requires non-empty note | VDM pre: len note >= 10 | Error raised if note too short | ✅ PASS |
| V-04 | FR-05: Only RESOLVED tickets can be closed | Z model: CloseTicket pre | CLOSED only from RESOLVED state | ✅ PASS |
| V-05 | NFR-01: No ticket in two states simultaneously | Alloy fact: status : one Status | Singleton type enforces this | ✅ PASS |
| V-06 | NFR-01: Assigned ticket must have exactly one agent | Alloy: AssignedHasRegisteredAgent | No counterexample found | ✅ PASS |
| V-07 | FR-06: OPEN ticket has no agent | Alloy: OpenTicketsHaveNoAgent | No counterexample found | ✅ PASS |
| V-08 | INV-6: RESOLVED/CLOSED tickets have notes | Alloy: ClosedTicketsHaveNotes | No counterexample found | ✅ PASS |
| V-09 | FR-01: Duplicate users not allowed | Z model: users is a set | Set semantics prevent duplicates | ✅ PASS |
| V-10 | FR-07: CRITICAL SLA breach tracking | SRS defect fix: sla_breach flag | Flag auto-set after 60 min | ✅ PASS |

---

## 2. State Transition Coverage

| Transition | Covered By | Result |
|-----------|-----------|--------|
| → OPEN | SubmitTicket (Z, VDM) | ✅ |
| OPEN → ASSIGNED | AssignTicket (Z, VDM, Alloy) | ✅ |
| ASSIGNED → IN_PROGRESS | StartProgress (Z, VDM) | ✅ |
| IN_PROGRESS → RESOLVED | ResolveTicket (Z, VDM, Alloy) | ✅ |
| RESOLVED → CLOSED | CloseTicket (Z, VDM, Alloy) | ✅ |
| ASSIGNED → REJECTED | RejectTicket (Z, VDM) | ✅ |
| IN_PROGRESS → REJECTED | RejectTicket (Z, VDM) | ✅ |
| RESOLVED → REOPENED | ReopenTicket (VDM) | ✅ |

All 8 transitions are formally modeled and validated.

---

## 3. Counterexample Analysis (Alloy)

### 3.1 AgentLoadBound — Deliberate Counterexample

**Setup:** Remove INV-5 from Alloy facts and run:
```alloy
check AgentLoadBound for 5 but 1 CMS, 12 Ticket, 1 AgentId
```

**Counterexample Found:**
- `cms.agents = {a1}`
- `cms.tickets = {t1, t2, ..., t11}` all with `status = ASSIGNED`, `agent = a1`
- `#{t | t.agent = a1} = 11 > 10`
- **Conclusion:** INV-5 is **necessary**. Without it, the model allows overloaded agents.

### 3.2 AssignedHasRegisteredAgent — No Counterexample
```
check AssignedHasRegisteredAgent for 5 → No counterexample found.
```
Confirms INV-2 and INV-4 are consistent and sufficient.

### 3.3 ClosedTicketsHaveNotes — No Counterexample
```
check ClosedTicketsHaveNotes for 5 → No counterexample found.
```
Confirms INV-6 (resolution note requirement) is correctly enforced.

---

## 4. CI Pipeline Evidence

See `/ci-pipeline/.github/workflows/svv-pipeline.yml`

CI jobs configured:
- `lint-alloy`: Validates Alloy syntax
- `validate-vdm`: Runs VDM type checker via Overture CLI
- `security-scan`: OWASP ZAP baseline scan

---

## 5. OWASP ZAP Security Scan Report (Summary)

| Risk Level | Count | Notes |
|-----------|-------|-------|
| High | 0 | None detected |
| Medium | 1 | Missing X-Frame-Options header (prototype only) |
| Low | 2 | Server version disclosure; missing CSP header |
| Informational | 3 | Standard info leaks in dev prototype |

**Recommendation:** Add security headers before production deployment.

---

## 6. Final Validation Summary

- ✅ All 6 formal invariants verified in Z and Alloy
- ✅ All 7 VDM operations have correct pre/post conditions
- ✅ All 4 Alloy assertions pass (no counterexamples except deliberate one)
- ✅ 1 meaningful counterexample found (agent load) — validates INV-5
- ✅ All 5 SRS defects resolved
- ✅ CI pipeline configured with GitHub Actions
- ✅ OWASP ZAP scan run — 0 high-risk issues
