# Connect Self-Feedback: Jun Kataoka
**Period:** FY27 H1 (lookback ~206 days, 2026-05-18 → 2026-12-10)
**Generated:** 2026-12-10 — DRAFT. Resolve every `[TODO]` before submitting.

---

## 0. Proposed goals — 3 axes (per Masayuki 1-1, 2026-12-04)

> Applied to `goals/jun.md` on 2026-12-10.

**1. Delivery success.** Lead FDE engagements (Toyota Powertrain change-impact first) to customer-agreed, measured outcomes while managing QCD explicitly (scope, quality bar and cost trade-offs stated in writing, no silent over-service). *Success signal:* Phase 2 acceptance criteria met on expert-reviewed ground truth; customer sponsor willing to extend or refer; staged 3+3+3-month roadmap toward customer self-run agreed.

**2. Leadership (Create Clarity · Generate Energy).** Frame ambiguous customer asks from the customer's higher-level goal, turn them into decisions and acceptance criteria, and grow teammates (Roger) into independent customer-facing DSs. *Success signal:* workshops end in written decisions; Roger handles a difficult customer exchange and a scoping block on his own; CPR learnings captured and reused.

**3. Org contribution.** Turn delivery pain into cross-org process and tooling: FDE delivery-improvement proposal (with Numa-san and Taichi-san) submitted to Sayaka by FY-end; reusable evaluation tooling and agents so any DS can run multiple eval → change → re-eval cycles per sprint regardless of who's staffed. *Success signal:* proposal reviewed with Sayaka; the eval tooling is used on ≥1 engagement other than my own.

---

## 1. What results did you deliver, and how did you do it?

The most consequential result this period was the Toyota Powertrain change-impact engagement. [TODO firefighting: the state of the engagement when I stepped in, and what was at risk.] I made it evaluation-first: before tuning the agent I wrote ADR-004 so every change was measured against agreed ground truth. I kept deterministic work (dependency-graph traversal) in code, used the LLM only for judgment, and added token budgets, stop conditions and human review. On the preliminary sample, correct design edits rose from 40 to 55 of 73 and impact-tracing F1 reached 0.987. Cost per run fell 55% (USD 5.24 → 2.37) and tokens per case fell 72%. These numbers are pending customer expert review, and I've been explicit with the customer about that. [TODO: the 2-day deliverable — what it was and who used it.] [TODO: customer praise, quote or paraphrase with name and role.]

Creating clarity was most of the work. When the October workshop turned into a product-owner-only session, I helped reframe the agenda from co-development into decisions: acceptance criteria, priorities, expert review, the real-data path and the next scope. The two days in Nagoya ended with agreement on graph-based impact analysis plus AI suggestions plus human review, and a ground-truth plan built from historical changes with SME spot checks; this became the Phase 2 basis. I also gave a "Think Like a Data Scientist" session so the customer could read our metrics correctly. For the ground-truth baseline I proposed 2–3 designers each re-doing one past change, cross-checked against DR records, and I held the target at 50% rather than 20%, which would have been noise-level and weak messaging. [TODO: the billable engagement this led to and my part in it.]

Beyond my own delivery, I'm building reusable evaluation tooling and agents so evaluation is standardised across whoever is staffed and a sprint can run several eval-improve cycles. With Numa-san and Taichi-san, I'm turning FDE delivery issues (customer commitment, customer capability, staffing) into IT asks and a proposal for Sayaka. [TODO: status by submission time.] I coached Roger through his first FDE engagement, [TODO: 1–2 concrete moments, e.g. a scoping block he ran, or how we handled sharp feedback by acknowledging the point and then answering with facts and the missing assumptions]. The KT partnership continued as well: our joint paper was accepted to the NeurIPS 2026 VLM4RWD workshop, co-authored with two KT data scientists.

## 2. Reflect on recent setbacks — what did you learn and how did you grow?

[TODO: confirm this is the setback you want to own.] The clearest setback was that I let the RAI Impact Assessment for Powertrain slip past its 24 November due date while delivery work crowded it out. It was carried forward on my list for weeks instead of being escalated or re-dated. The same pattern showed up on the ground-truth plan: it depended on customer data that needed a senior manager's approval, and I treated that as background risk rather than a visible blocker with an owner and a date.

The lesson, which Masayuki reinforced, is that on high-expectation, high-value engagements quality, cost and timeline compete. When I absorb the gap quietly, by working longer or letting compliance work wait, it doesn't scale and it hides the real trade-off from the customer and my team. I now write the assumptions and the missing customer inputs into the plan and raise them in the sprint review, so slipping them becomes an explicit decision. [TODO: one concrete example since the 1-1, e.g. a QCD trade-off raised in writing or the RAI date re-committed.] I'm also using the CPR with Roger to capture what we'd change in exploration and scoping, so the next proposal (Toyota) starts with customer-side ownership built in rather than more Microsoft engineers.

---

### Inputs consulted
- Goals: `goals/jun.md` (last updated 2026-05-17; FY26 priorities. Proposed 3-axis rewrite in §0)
- Manager 1-1: `~/notes-md/meetings/masayuki-1-1-2026-12-04.md`
- Wiki evidence: `meetings/nagoya-workshop-summary-2026-10-22-23.md`, `meetings/toyota-workshop-agenda-revised-2026-10-20.md`, `sessions/2026-11-12-ads-data-section-powertrain.md`, `meetings/toyota-standard-dr-spec-ccode-hearing-2026-11-11.md`, `worknotes/2026/10/29/anz-neurips-travel-request-email.md`, `worknotes/2026/12/0{4,7}.md`
- WorkIQ: **not available this session**, so meeting- and email-driven results may be underrepresented.
- Received Perspectives: **none new since May**. Section 2 is grounded in the manager 1-1 and worknotes instead.

### Questions for Aki (Principal DS 1-1)
- Which 2–3 pieces of evidence most moved your promotion case: scope across customers, reusable IP, or people leadership?
- How did you show "sets direction across engagements" while staffed mainly on delivery?
- How did you write Create Clarity and Generate Energy into Connect without it reading as name-dropping?
- What did you stop doing as you moved toward Principal?
