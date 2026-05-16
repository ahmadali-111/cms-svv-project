# Software Requirements Specification (SRS)
## Complaint Management System (CMS)
**Version:** 1.0  
**Date:** May 2026  
**Course:** Software Verification & Validation Lab

---

## 1. Introduction

### 1.1 Purpose
This document specifies the functional and non-functional requirements for a Complaint Management System (CMS). The CMS allows users to submit complaints/tickets, track their status, and enables agents/admins to manage and resolve them.

### 1.2 Scope
The CMS handles the full lifecycle of a complaint ticket:
- Submission by a registered user
- Assignment to an agent
- Resolution or rejection by an agent
- Closure or re-opening by the user

### 1.3 Definitions
| Term | Definition |
|------|-----------|
| Ticket | A formal complaint record submitted by a user |
| Agent | A staff member responsible for handling complaints |
| Admin | System administrator with full access |
| Status | Current state of a ticket (OPEN, ASSIGNED, IN_PROGRESS, RESOLVED, CLOSED, REJECTED) |
| SLA | Service Level Agreement – maximum time allowed per status |

---

## 2. Overall Description

### 2.1 System States
The ticket lifecycle follows these states:
```
OPEN → ASSIGNED → IN_PROGRESS → RESOLVED → CLOSED
                              → REJECTED
RESOLVED → REOPENED → ASSIGNED (if user disputes)
```

### 2.2 User Classes
1. **Customer/User** – submits and tracks complaints
2. **Agent** – handles assigned complaints
3. **Admin** – manages users, agents, and system

---

## 3. Functional Requirements

### FR-01: User Registration
- The system shall allow users to register with a unique email.
- Duplicate email registrations shall be rejected.

### FR-02: Ticket Submission
- A registered user shall be able to submit a complaint ticket.
- Each ticket shall be assigned a unique ticket ID upon creation.
- A newly submitted ticket shall have status = OPEN.
- A user shall not submit more than 5 OPEN tickets simultaneously.

### FR-03: Ticket Assignment
- An admin/agent shall assign an OPEN ticket to an available agent.
- Upon assignment, ticket status changes to ASSIGNED.
- An agent shall not be assigned more than 10 active tickets simultaneously.

### FR-04: Ticket Processing
- An agent shall update status from ASSIGNED to IN_PROGRESS when actively working.
- An agent shall add a resolution note before marking a ticket RESOLVED.
- An agent may REJECT a ticket with a mandatory reason.

### FR-05: Ticket Closure
- A user may CLOSE a RESOLVED ticket (confirming resolution).
- A user may REOPEN a RESOLVED ticket within 7 days if unsatisfied.
- A CLOSED ticket shall not be reopened.

### FR-06: Ticket Tracking
- A user shall view all their tickets and current statuses.
- An agent shall view all tickets assigned to them.
- An admin shall view all tickets in the system.

### FR-07: Priority Management
- A ticket shall have priority: LOW, MEDIUM, HIGH, CRITICAL.
- CRITICAL tickets shall be assigned within 1 hour (SLA constraint).

---

## 4. Non-Functional Requirements

### NFR-01: Consistency
- No ticket shall exist in two different statuses simultaneously.
- Every ASSIGNED/IN_PROGRESS ticket must have exactly one assigned agent.

### NFR-02: Integrity
- Deleting a user shall not remove their ticket history.
- Ticket IDs are immutable after creation.

### NFR-03: Security
- Only the submitting user or assigned agent may update a ticket.
- Admin credentials shall be stored with bcrypt hashing.

### NFR-04: Availability
- System shall be available 99.5% uptime.

---

## 5. Requirement Defect Taxonomy

| Req ID | Defect Type | Description | Fix Applied |
|--------|-------------|-------------|-------------|
| FR-02 | Ambiguity | "more than 5 OPEN tickets" — unclear if ASSIGNED counts | Clarified: only status=OPEN counts toward the 5-ticket limit |
| FR-05 | Inconsistency | Reopen window "within 7 days" conflicts with no defined timestamp on resolution | Added: resolved_at timestamp field is mandatory |
| FR-07 | Non-Verifiability | "CRITICAL tickets assigned within 1 hour" — no mechanism specified | Added: SLA_breach flag set automatically after 60 min |
| NFR-01 | Ambiguity | "simultaneously" undefined for distributed systems | Clarified: per transaction, enforced by DB constraint |
| FR-04 | Incompleteness | Resolution note format unspecified | Added: note must be ≥ 10 characters and non-null |

---

## 6. GitHub Issues Tracking Log

| Issue # | Title | Type | Status |
|---------|-------|------|--------|
| #1 | FR-02: Ambiguous OPEN ticket limit | Ambiguity | Resolved |
| #2 | FR-05: Missing resolved_at timestamp | Inconsistency | Resolved |
| #3 | FR-07: Non-verifiable SLA constraint | Non-Verifiability | Resolved |
| #4 | NFR-01: Simultaneous state definition | Ambiguity | Resolved |
| #5 | FR-04: Incomplete resolution note spec | Incompleteness | Resolved |
