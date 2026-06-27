# INTENT - persona-pi

What the psyche has explicitly intended for this project. Synthesised from
psyche statements; not embellished.

## Goals

- Persona Pi is intended as the Codex-advisor harness for Persona and should
  ship packaged Pi extensions.
- Persona Pi agent-chain automation should run without making the psyche press
  Enter in a UI for already-authorized work. The psyche said: *I want the agent
  to be able to start it without my manual approval - the whole point of
  automation is for me not to be in the loop when things are getting
  automated.*

## Principles

- Pi extension packaging is declarative through Nix.
- Pi extension APIs should adapt into the workspace signal-data-tree philosophy
  rather than mirroring Pi's flat namespace; underlying Pi machinery can remain
  Pi-shaped.

