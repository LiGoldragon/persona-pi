# persona-pi — Architecture

`persona-pi` is the Nix-packaged Pi harness for the Persona agent
ecosystem. It is the agent-harness backend for the Pi coding agent,
wiring the upstream `earendil-works/pi` source into a Nix package
that fits the Persona engine's harness slot, with Pi-side CriomOS
integration and per-engine sandbox + linkup wiring.

## Role

`persona-pi` packages Pi as a Persona-compatible agent harness. Persona's
`persona-harness` component spawns harness sessions; `persona-pi` is one
of the harness backends those sessions can target. The package keeps the
`persona-` prefix per Spirit record 371's **agent-harness exception** to
the prefix-shedding pattern: agent-harness backends remain inside the
Persona namespace because they bind to Persona's harness lifecycle and
inherit Persona's authority surface.

This crate is the **first** of the planned agent-harness triads to land
the Persona-prefix-retention discipline; subsequent agent-harness backends
(`persona-claude`, `persona-codex`, etc., if/when they exist as Nix
packages) follow the same pattern.

## Boundaries

This repo owns:

- The Nix package for upstream Pi (`pi-subagents`, `pi-linkup`).
- The CriomOS Pi integration (`persona-pi-criomos`).
- The composed `persona-pi` derivation that delivers a Persona-compatible
  Pi harness binary.
- A per-package layout check.
- The flake devshell that puts the packaged Pi first on `PATH`.

This repo does NOT own:

- The Pi source itself (upstream `earendil-works/pi`).
- Persona's harness contract (`signal-persona-harness`).
- The harness-spawn lifecycle (lives in `persona-harness`).
- The terminal transport (lives in `persona-terminal` / `terminal-cell`).

## Pi-side wiring

The Nix package adapts Pi to Persona's spawn envelope:

- `PI_CODING_AGENT_DIR` and `PI_CODING_AGENT_SESSION_DIR` are isolated
  per-engine, per-harness paths derived from the `SpawnEnvelope.state_dir`.
- `PI_PACKAGE_DIR` records the Nix-built package path for inspection.
- The auth file is created empty inside the per-engine sandbox; Pi's
  bootstrap-auth flow runs inside the sandbox without copying host
  authentication files.
- Pi uses the local Prometheus-backed model path on the Pi harness;
  this is one reason Pi is the preferred first harness for the sandbox
  full-engine witness in `persona`'s sandbox runner.

## Code Map

```text
flake.nix                    Nix package + devshell + checks
nix/pi-subagents.nix          upstream Pi subagent integration
nix/pi-linkup.nix             linkup adapter
nix/persona-pi-criomos.nix    CriomOS-side Pi integration
pi-packages/persona-pi-criomos  the CriomOS module
checks/                       per-package layout checks
```

## Pending schema-engine upgrade

**Status:** scheduled for migration to schema-language-based contract per `reports/designer/326-v13-spirit-complete-schema-vision.md` + `reports/designer/324-migration-mvp-spirit-handover-re-specification.md`.

**Target:** any agent-harness-specific Persona-side wire surface that emerges (today this crate carries no `signal_channel!` invocation — it's a Nix-packaged harness backend, not a contract crate) will convert to a `persona-pi/persona-pi.schema` file when the agent triad / persona-harness schema cutover lands.

**Sequence:** Spirit pilots `primary-ezqx.1` first. **The agent triad lands its schema-engine substrate before persona-pi's cutover.** The agent triad's schema cutover (per Slice B's `signal-agent` + agent-daemon-if-exists work) covers harness-spawn lifecycle, harness identity, and harness control verbs; persona-pi's cutover follows only if Pi-side state grows a Persona-wire surface beyond what the agent triad covers. Most likely this crate stays Nix-package-only and gains no schema file of its own.

**Per-component concerns:**
- Agent-harness backend (per Spirit record 371's agent-harness exception); pi-side wiring is mostly Nix package composition + CriomOS integration, not Persona wire contract.
- Schema cutover lands **after the agent triad** lands its schema substrate; if the agent triad covers all harness-side state, this crate may not need its own cutover.
- Pi auth bootstrap and per-engine sandbox isolation (`PI_CODING_AGENT_DIR` / `PI_CODING_AGENT_SESSION_DIR` / `PI_PACKAGE_DIR`) are package-shape state, not contract-shape state; they live in the Nix package, not in any schema.

**References:**
- `reports/designer/326-v13-spirit-complete-schema-vision.md` — uniform header form + schema-language design
- `reports/designer/324-migration-mvp-spirit-handover-re-specification.md` — migration MVP + handover state
- `reports/designer/322-spirit-mvp-positional-schema-worked-example.md` — Spirit MVP worked example
- `reports/operator/174-schema-import-header-design-critique-2026-05-24.md` — header/body/feature separation + lowering rules

## See also

- `persona/ARCHITECTURE.md` — Persona engine-manager that orchestrates
  harness lifecycle through `persona-harness`.
- `persona-harness/ARCHITECTURE.md` — the harness lifecycle and
  delivery-adapter component that consumes harness backends like this one.
- `signal-persona-harness/ARCHITECTURE.md` — the harness wire contract
  that the harness-side adapter binds to (not consumed directly by this
  crate, but the surface persona-harness binds against when spawning
  Pi sessions).
