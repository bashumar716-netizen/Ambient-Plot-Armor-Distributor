# Overview
This PR introduces two self-contained Clarity contracts that provide simple “narrative safety” utilities for users. The focus is clean data, minimal logic, and zero cross-contract coupling.

## What’s included
- foreshadowing-inserter.clar — add and confirm lightweight clues (topic + note)
- deus-ex-middleware.clar — deposit and consume limited emergency saves
- Updated Clarinet.toml entries and scaffolded tests

## Why
Keep core features small and explicit so they’re easy to audit and extend. Both modules are isolated and do not use traits or cross-calls.

## How to verify
- clarinet check
- Review events emitted on add/confirm/deposit/consume

## Notes
- Public functions return simple responses; errors use small uint codes
- Storage favors clarity and bounded arithmetic
