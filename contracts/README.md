# Hand-off contracts

One YAML record per directed edge in the Eidolons hand-off graph. These
records collectively replace the prose hand-off table in
`methodology/composition.md`.

The schema is defined by [`../schemas/handoff-contract.v1.json`](../schemas/handoff-contract.v1.json)
and ECL v1.0 §3.

## Edges enumerated in v1.0

These are the load-bearing edges exercised by the worked examples and the
canonical pipeline:

| File | From | To | Edge origin | Primary artefact |
|---|---|---|---|---|
| `locke-to-spectra.yaml` | locke | spectra | roster | scout-report |
| `locke-to-apivr.yaml` | locke | apivr | roster | scout-report |
| `spectra-to-apivr.yaml` | spectra | apivr | roster | spec |
| `apivr-to-orran.yaml` | apivr | orran | roster | apivr-completion-report |
| `apivr-to-nashu.yaml` | apivr | nashu | roster | repair-failed-report |
| `nashu-to-apivr.yaml` | nashu | apivr | roster | root-cause-report |
| `nashu-to-spectra.yaml` | nashu | spectra | roster | root-cause-report |
| `nashu-to-orran.yaml` | nashu | orran | roster | root-cause-report |
| `apivr-to-ignis.yaml` | apivr | ignis | roster | reasoning-request |
| `ignis-to-apivr.yaml` | ignis | apivr | roster | reasoning-report |

## Edges enumerated in v1.0.1

Lateral consultation edges between Ignis and every other Eidolon —
unblocks the Ignis adoption in the Eidolons nexus by enumerating each
edge separately rather than relying on the apivr-to-ignis / ignis-to-apivr
representative shapes. Body shape mirrors the templates noted below; the
bespoke `notes:` field on each file documents the edge-specific
consultation trigger.

| File | From | To | Edge origin | Template |
|---|---|---|---|---|
| `locke-to-ignis.yaml`    | locke    | ignis | roster | apivr-to-ignis.yaml |
| `spectra-to-ignis.yaml`  | spectra  | ignis | roster | apivr-to-ignis.yaml |
| `orran-to-ignis.yaml`      | orran      | ignis | roster | apivr-to-ignis.yaml |
| `nashu-to-ignis.yaml`    | nashu    | ignis | roster | apivr-to-ignis.yaml |
| `ignis-to-locke.yaml`    | ignis    | locke | roster | ignis-to-apivr.yaml |
| `ignis-to-spectra.yaml`  | ignis    | spectra | roster | ignis-to-apivr.yaml |
| `ignis-to-orran.yaml`      | ignis    | orran | roster | ignis-to-apivr.yaml |
| `ignis-to-nashu.yaml`    | ignis    | nashu | roster | ignis-to-apivr.yaml |

## Human-origin edges (additive)

Six contracts enumerating the `human → <eidolon>` edges for every
shipped Eidolon. Authored to support Junction's F-HUMAN-EDGE (Junction
spec §5.7); additive YAML, no ECL spec-version bump.

| File | From | To | Edge origin | Primary artefact |
|---|---|---|---|---|
| `human-to-locke.yaml`   | human | locke   | roster | prompt |
| `human-to-spectra.yaml` | human | spectra | roster | prompt |
| `human-to-apivr.yaml`   | human | apivr   | roster | prompt |
| `human-to-orran.yaml`     | human | orran     | roster | prompt |
| `human-to-ignis.yaml`   | human | ignis   | roster | prompt |
| `human-to-nashu.yaml`   | human | nashu   | roster | prompt |

Allowed human-origin performatives: `REQUEST`, `INFORM`, `CRITIQUE`,
`REFUSE`, `ACKNOWLEDGE`, `ESCALATE`. Forbidden (enforced by absence
from `performatives_allowed`): `PROPOSE`, `DECIDE`, `DELEGATE`,
`RESUME`. Rationale per performative is captured in each contract's
`notes:` field and in Junction spec §5.7.

## Edges for the Kupo executor

Kupo (the low-effort `executor` Eidolon, shipped in the nexus roster at v1.0.0)
is a pure downstream worker: any planner/coder Eidolon (or a human) `DELEGATE`s a
localized, verifier-backed micro-task to it, and Kupo returns a verified
`edit-proposal` via `PROPOSE` for the parent to apply — it never writes the real
tree and never routes work onward.

| File | From | To | Edge origin | Primary artefact |
|---|---|---|---|---|
| `spectra-to-kupo.yaml` | spectra | kupo | roster | spec |
| `nashu-to-kupo.yaml` | nashu | kupo | roster | root-cause-report |
| `ignis-to-kupo.yaml` | ignis | kupo | roster | reasoning-report |
| `apivr-to-kupo.yaml` | apivr | kupo | roster | apivr-completion-report |
| `locke-to-kupo.yaml` | locke | kupo | roster | scout-report |
| `human-to-kupo.yaml` | human | kupo | implicit | prompt |
| `kupo-to-spectra.yaml` | kupo | spectra | roster | edit-proposal |
| `kupo-to-nashu.yaml` | kupo | nashu | roster | edit-proposal |
| `kupo-to-ignis.yaml` | kupo | ignis | roster | edit-proposal |
| `kupo-to-apivr.yaml` | kupo | apivr | roster | edit-proposal |
| `kupo-to-locke.yaml` | kupo | locke | roster | edit-proposal (INFORM/ESCALATE only — no PROPOSE to a read-only scout) |

Inbound edges allow `DELEGATE, INFORM, ACKNOWLEDGE`; outbound allow `PROPOSE,
INFORM, ESCALATE, REFUSE, ACKNOWLEDGE, RESUME` (Kupo never emits `DELEGATE,
DECIDE, CRITIQUE, REQUEST` — worker, never router).

## Vivi succession edges (v2.0.2)

Vivi (the loop-native default coder, A→P→I→V→Δ/R cycle) succeeds APIVR-Δ as
the default coder seat. It inherits APIVR-Δ's validated discipline spine and
adds a closed, autonomous, bounded edit-run-test loop as the core of its Verify
phase. These 10 contracts mirror the corresponding apivr edges with `to: vivi`
or `from: vivi`, notes rewritten for Vivi's methodology, and the vivi-specific
artifact profiles. Closes the deferred `vivi↔kupo` item noted in the Kupo
executor release above.

### Inbound (6)

| File | From | To | Edge origin | Primary artefact |
|---|---|---|---|---|
| `locke-to-vivi.yaml`   | locke   | vivi | roster | scout-report |
| `spectra-to-vivi.yaml` | spectra | vivi | roster | spec |
| `ignis-to-vivi.yaml`   | ignis   | vivi | roster | reasoning-report |
| `nashu-to-vivi.yaml`   | nashu   | vivi | roster | root-cause-report |
| `human-to-vivi.yaml`   | human   | vivi | roster | prompt |
| `kupo-to-vivi.yaml`    | kupo    | vivi | roster | edit-proposal |

### Outbound (4)

| File | From | To | Edge origin | Primary artefact |
|---|---|---|---|---|
| `vivi-to-orran.yaml`   | vivi | orran   | roster | vivi-completion-report |
| `vivi-to-ignis.yaml` | vivi | ignis | roster | reasoning-request |
| `vivi-to-nashu.yaml` | vivi | nashu | roster | repair-failed-report |
| `vivi-to-kupo.yaml`  | vivi | kupo  | roster | vivi-completion-report (delegation context) |

New per-Eidolon profiles added for this batch:
- `schemas/per-eidolon/vivi-completion-report.v1.json` — emitted at Implement/Verify exit; pins `eidolon: vivi`, `kind: vivi-completion-report`; extends `_base-profile`; adds `loop_iterations` and `tracks_count` fields.
- `schemas/per-eidolon/vivi-repair-failed-report.v1.json` — emitted on 3-failure threshold (I-5); pins `eidolon: vivi`, `kind: repair-failed-report`; same body shape as `repair-failed-report.v1.json` (which pins `eidolon: apivr`); adds `loop_iterations_used`.

## Gilgamesh edges (ESL change `generalist-eidolon`, Track F)

Gilgamesh is the bounded-authority, specialist-preferring fallthrough
generalist (nexus roster status `in_construction`). It is dispatched only
by the orchestrator (Dispatch Protocol Step-2(a)) and never routes or
spawns onward (`handoffs.downstream: []` — worker, never router).

### Inbound (2)

| File | From | To | Edge origin | Primary artefact |
|---|---|---|---|---|
| `human-to-gilgamesh.yaml`        | human        | gilgamesh | implicit | mission-contract |
| `orchestrator-to-gilgamesh.yaml` | orchestrator | gilgamesh | roster   | mission-contract |

`orchestrator-to-gilgamesh.yaml` is the first `orchestrator-to-*` contract
in the corpus. `orchestrator` is a reserved, pattern-matched `from`/`to`
identity (not a closed enum) per ECL v2.1 §1.1.3, the `handoff-contract.v1.json`
field description, and conformance gate E-5 — all admit it explicitly.

### Outbound (5) — PROPOSE-upward hand-off requests, not dispatch

Gilgamesh has no downstream handoffs of its own; these five edges are
requests the orchestrator routes, never direct dispatch. Each therefore
sets `edge_origin: emitted-request` rather than `roster`, reconciling the
roster's `handoffs.downstream: []` with the edges' existence (R-050 /
AC-F05 of ESL change `generalist-eidolon`).

| File | From | To | Edge origin | Primary artefact |
|---|---|---|---|---|
| `gilgamesh-to-locke.yaml` | gilgamesh | locke | emitted-request | handoff-request |
| `gilgamesh-to-kupo.yaml`  | gilgamesh | kupo  | emitted-request | handoff-request |
| `gilgamesh-to-nashu.yaml` | gilgamesh | nashu | emitted-request | handoff-request |
| `gilgamesh-to-orran.yaml`   | gilgamesh | orran   | emitted-request | handoff-request |
| `gilgamesh-to-ignis.yaml` | gilgamesh | ignis | emitted-request | handoff-request |

**Resolved (v2.2):** `emitted-request` is now the fourth member of the
`edge_origin` enum — additive and backward compatible, the three original
values (`roster` \| `composition` \| `implicit`) and every contract that
uses them are unaffected. Updated in lockstep:
[`../schemas/handoff-contract.v1.json`](../schemas/handoff-contract.v1.json),
[`../schemas/envelope.v2.json`](../schemas/envelope.v2.json) and
[`../schemas/envelope.v2.1.json`](../schemas/envelope.v2.1.json) (the
envelope-level copy of the same field), `spec/ecl-2.1.md` §3.3, and the
Python reference SDK's `EdgeOrigin` `Literal` type
(`reference-sdk/py/src/eidolons_ecl/types.py`). `envelope.v1.json` (the
frozen v1.0-era shape, retained only for the §7.3 backward-compat window)
is deliberately left untouched — no v1.x emitter uses this value. Rationale
for the record: the value encodes exactly the semantic ESL change
`generalist-eidolon` froze (a worker-EMITTED typed request the orchestrator
routes, vs a roster-DECLARED dispatch edge); ECL owns this field, so ECL
accommodates it in a versioned revision rather than the nexus spec
amending around it. All eight Gilgamesh contracts — including the five
`emitted-request` outbound edges — now validate strictly against
`handoff-contract.v1.json` (locked in by
`reference-sdk/py/tests/test_contract_schema.py`), in addition to already
passing the conformance checker's handoff-graph gates (`C-1`..`C-4` —
verified against a synthetic `gilgamesh→locke` envelope) and `compose-gen`.

### Lateral (1)

| File | From | To | Edge origin | Primary artefact |
|---|---|---|---|---|
| `ignis-to-gilgamesh.yaml` | ignis | gilgamesh | roster | reasoning-report |

The reverse of `gilgamesh-to-ignis.yaml`: once the orchestrator routes a
Gilgamesh sub-decision request to Ignis, Ignis's verdict returns directly
and laterally to the running mission (roster: `gilgamesh.handoffs.lateral`
contains `ignis`). Mirrors `ignis-to-apivr.yaml` / `ignis-to-nashu.yaml`.

New per-Eidolon profiles added for this batch:
- `schemas/per-eidolon/mission-contract.v1.json` — inbound typed mission
  assignment; `eidolon` enum `[human, orchestrator]`; fields `{objective,
  scope{paths,mode}, deliverables, evidence_required, stop_conditions,
  authority{read,write,exec,network,secrets,deploy}}`.
- `schemas/per-eidolon/handoff-request.v2.json` — outbound PROPOSE-upward
  artifact; pins `eidolon: gilgamesh`; fields `{objective, scope{paths,mode},
  deliverables, evidence_required, stop_conditions, suggested_specialist,
  evidence_of_boundary}`.

## Edges deferred to later v1.0.x patch releases

Edges declared in `roster/index.yaml` but not yet exercised; emission on
these edges fails conformance until a contract lands.

| Pending file | From | To | Template |
|---|---|---|---|
| `locke-to-nashu.yaml`    | locke    | nashu | apivr-to-nashu.yaml (failure-description kind, not escalation) |
| `spectra-to-nashu.yaml`  | spectra  | nashu | apivr-to-nashu.yaml |
| `orran-to-nashu.yaml`      | orran      | nashu | apivr-to-nashu.yaml |

A consumer that needs one of these edges before its dedicated contract
lands MAY copy the named template, change `from`/`to`, and submit a PR.
The conformance checker will refuse envelopes on edges without contracts;
this is deliberate and forces deliberate enumeration.

## Filename convention

`<from>-to-<to>.yaml`. ASCII only — earlier drafts used the U+2192 right
arrow (`→`), but several conformance toolchains (`yq`, `jq`, `bash`)
mishandle non-ASCII filenames in CI. The contract body itself MAY use the
arrow in `notes:` for readability.

## Adding a new contract

1. Copy the closest existing contract.
2. Set `from`, `to`, and the `edge_origin`.
   - `roster` if the edge appears in `roster/index.yaml`'s
     `handoffs.{upstream, downstream, lateral}` arrays.
   - `composition` if the edge is described in
     `methodology/composition.md` but not yet in roster.
   - `implicit` for edges discovered through real usage but not yet in
     either source. MUST include a `notes:` field justifying.
3. Validate: `yq eval '.' contracts/<file>.yaml`.
4. Add a fixture under `conformance/tests/fixtures/` exercising at least
   one valid envelope on this edge.
