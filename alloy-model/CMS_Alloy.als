module CMS

// ============================================================
// Signatures (Types)
// ============================================================

abstract sig Status {}
one sig OPEN, ASSIGNED, IN_PROGRESS, RESOLVED, CLOSED, REJECTED, REOPENED extends Status {}

abstract sig Priority {}
one sig LOW, MEDIUM, HIGH, CRITICAL extends Priority {}

sig UserId {}
sig AgentId {}
sig Note {}

sig Ticket {
    owner    : one UserId,
    status   : one Status,
    priority : one Priority,
    agent    : lone AgentId,
    note     : lone Note
}

sig CMS {
    tickets : set Ticket,
    users   : set UserId,
    agents  : set AgentId
}

// ============================================================
// Well-Formedness Constraints (Global Invariants)
// ============================================================

fact Invariants {
    all cms : CMS {
        // INV-1: All ticket owners are registered users
        all t : cms.tickets | t.owner in cms.users

        // INV-2: Assigned/InProgress tickets must have exactly one agent
        all t : cms.tickets |
            t.status in (ASSIGNED + IN_PROGRESS) implies
            one t.agent

        // INV-3: OPEN/REJECTED/CLOSED tickets have no agent
        all t : cms.tickets |
            t.status in (OPEN + CLOSED + REJECTED) implies
            no t.agent

        // INV-4: Agent must be registered if assigned
        all t : cms.tickets |
            some t.agent implies t.agent in cms.agents

        // INV-5: Agent load <= 10
        all a : cms.agents |
            #{ t : cms.tickets | t.agent = a and
               t.status in (ASSIGNED + IN_PROGRESS) } <= 10

        // INV-6: RESOLVED and CLOSED tickets must have a note
        all t : cms.tickets |
            t.status in (RESOLVED + CLOSED) implies
            one t.note

        // INV-7: OPEN tickets have no note and no agent
        all t : cms.tickets |
            t.status = OPEN implies (no t.note and no t.agent)
    }
}

// ============================================================
// Predicates for Operations
// ============================================================

// SubmitTicket: Add a new OPEN ticket for a registered user
pred submitTicket[cms : CMS, cms2 : CMS, t : Ticket, u : UserId, p : Priority] {
    // Pre: user registered, ticket not in system, user has < 5 OPEN
    u in cms.users
    t not in cms.tickets
    #{ tk : cms.tickets | tk.owner = u and tk.status = OPEN } < 5
    // Post: ticket added as OPEN with no agent/note
    t.owner = u
    t.status = OPEN
    t.priority = p
    no t.agent
    no t.note
    cms2.tickets = cms.tickets + t
    cms2.users = cms.users
    cms2.agents = cms.agents
}

// AssignTicket: Assign OPEN ticket to an agent
pred assignTicket[cms : CMS, cms2 : CMS, t : Ticket, t2 : Ticket, a : AgentId] {
    // Pre: ticket is OPEN, agent registered, agent load < 10
    t in cms.tickets
    t.status = OPEN
    a in cms.agents
    #{ tk : cms.tickets | tk.agent = a and tk.status in (ASSIGNED + IN_PROGRESS) } < 10
    // Post: ticket becomes ASSIGNED with agent set
    t2.owner = t.owner
    t2.priority = t.priority
    t2.status = ASSIGNED
    t2.agent = a
    no t2.note
    cms2.tickets = (cms.tickets - t) + t2
    cms2.users = cms.users
    cms2.agents = cms.agents
}

// ResolveTicket: Agent resolves an IN_PROGRESS ticket with a note
pred resolveTicket[cms : CMS, cms2 : CMS, t : Ticket, t2 : Ticket, a : AgentId, n : Note] {
    // Pre: ticket IN_PROGRESS, assigned to this agent
    t in cms.tickets
    t.status = IN_PROGRESS
    t.agent = a
    // Post: RESOLVED, note attached, agent removed
    t2.owner = t.owner
    t2.priority = t.priority
    t2.status = RESOLVED
    no t2.agent
    t2.note = n
    cms2.tickets = (cms.tickets - t) + t2
    cms2.users = cms.users
    cms2.agents = cms.agents
}

// CloseTicket: User closes a RESOLVED ticket
pred closeTicket[cms : CMS, cms2 : CMS, t : Ticket, t2 : Ticket, u : UserId] {
    t in cms.tickets
    t.status = RESOLVED
    t.owner = u
    t2.owner = t.owner
    t2.priority = t.priority
    t2.status = CLOSED
    no t2.agent
    t2.note = t.note
    cms2.tickets = (cms.tickets - t) + t2
    cms2.users = cms.users
    cms2.agents = cms.agents
}

// ============================================================
// Assertions (Properties to Verify)
// ============================================================

// ASSERT-1: CLOSED tickets always have a resolution note
assert ClosedTicketsHaveNotes {
    all cms : CMS, t : cms.tickets |
        t.status = CLOSED implies one t.note
}

// ASSERT-2: No ticket can be ASSIGNED without a registered agent
assert AssignedHasRegisteredAgent {
    all cms : CMS, t : cms.tickets |
        t.status = ASSIGNED implies t.agent in cms.agents
}

// ASSERT-3: No OPEN ticket has an agent
assert OpenTicketsHaveNoAgent {
    all cms : CMS, t : cms.tickets |
        t.status = OPEN implies no t.agent
}

// ASSERT-4: An agent cannot exceed load 10
assert AgentLoadBound {
    all cms : CMS, a : cms.agents |
        #{ t : cms.tickets | t.agent = a and
           t.status in (ASSIGNED + IN_PROGRESS) } <= 10
}

// ============================================================
// Check Assertions
// ============================================================

check ClosedTicketsHaveNotes      for 5 but 3 CMS, 6 Ticket, 3 AgentId, 3 UserId
check AssignedHasRegisteredAgent  for 5 but 3 CMS, 6 Ticket, 3 AgentId, 3 UserId
check OpenTicketsHaveNoAgent      for 5 but 3 CMS, 6 Ticket, 3 AgentId, 3 UserId
check AgentLoadBound              for 5 but 3 CMS, 12 Ticket, 3 AgentId, 3 UserId

// ============================================================
// Run Scenarios (Satisfiability)
// ============================================================

// Scenario 1: A valid CMS with at least one RESOLVED ticket
run ShowResolvedTicket {
    some cms : CMS |
        some t : cms.tickets |
            t.status = RESOLVED and some t.note
} for 4 but 1 CMS, 3 Ticket, 2 AgentId, 2 UserId

// Scenario 2: A valid CMS with both OPEN and ASSIGNED tickets
run ShowMixedStatuses {
    some cms : CMS |
        (some t1 : cms.tickets | t1.status = OPEN) and
        (some t2 : cms.tickets | t2.status = ASSIGNED)
} for 4 but 1 CMS, 4 Ticket, 2 AgentId, 2 UserId
