---
name: supabase-best-practices
description: Use only for concrete Supabase/backend needs that are explicitly approved for MergeProduction. Do not imply an existing Supabase service.
---

# Supabase Best Practices

Supabase is future and conditional, not an existing project service. Use it only when an explicitly approved concrete backend requirement needs it. The approved local persistence technology and constraints are recorded in [design.md](../../../docs/WorkingDocs/design.md).

## Use When

- Designing approved Supabase/Postgres tables, queries, indexes, RLS, migrations, or synchronization.
- Implementing a concrete cloud backup, cross-device sync, account, or server-owned feature after explicit approval.
- Diagnosing approved Supabase query, locking, RLS, or performance work.

## Do Not Use When

- Working on local state or persistence for which no backend need has been explicitly approved.
- Introducing a backend merely for convenience or speculative future needs.

## Rules

- Keep Supabase access in dedicated adapters; UI components and pure domain logic do not call it directly.
- Prefer local persistence when it meets the requirement. Define data ownership, sync behavior, and failure handling before implementing cloud writes.
- Define explicit user/data ownership only if the approved feature requires identity. Do not assume a project schema or ownership model.
- Use migrations, constraints, indexes, prepared/parameterized queries, least privilege, and RLS when they apply.
- Keep SQL examples and detailed Postgres guidance in `references/`; consult the smallest relevant reference file.

## Workflow

1. Confirm the explicitly approved concrete backend requirement and identify what should remain local.
2. Define data ownership, sync direction, conflict behavior, and offline failure behavior as relevant to the approved requirement.
3. Implement the narrow adapter, schema/migration, and RLS/query path required.
4. Keep domain logic and presentation contracts independent of Supabase implementation details.
5. Verify the focused behavior, security boundaries, and query plan when performance changes.
