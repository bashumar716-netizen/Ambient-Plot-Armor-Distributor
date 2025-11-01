# Ambient Plot Armor Distributor

A simple Clarity smart-contract system that applies “narrative protection” to everyday on-chain actions. The idea is playful: help users avoid embarrassing outcomes by pre-planning safe paths (foreshadowing) and enabling last‑resort guards (deus‑ex saves).

This repository contains two self-contained contracts (no cross-contract calls, no traits):

- foreshadowing-inserter.clar — lets users register lightweight “clues” (pre-commit notes) about intended actions, then later mark those actions as convincingly prepared.
- deus-ex-middleware.clar — allows users to set up limited emergency saves that can be consumed to undo or mute a risky move before it lands.

Both contracts are intentionally simple, with clear data types and straightforward logic.

## Highlights

- Pure Clarity 2.x, no traits, no cross-contract calls
- Clean, readable state with data maps and events
- Deterministic flows: add → update → consume
- Works with Clarinet: `clarinet check`

## Directory Structure

- contracts/
  - foreshadowing-inserter.clar
  - deus-ex-middleware.clar
- tests/
- settings/
- Clarinet.toml
- package.json

## Contract Summaries

### foreshadowing-inserter
Purpose: Users plant small “clues” that they are about to do something smart. Later, they can confirm success, building a verifiable track record.

Storage:
- clues: { id: uint } → { owner: principal, topic: (string-utf8 64), note: (string-utf8 160), created-at: uint, confirmed: bool }
- next-id: uint (counter)

Key entrypoints:
- (public add-clue (topic (string-utf8 64)) (note (string-utf8 160))) → uint
- (public confirm-clue (id uint)) → bool
- (read-only get-clue (id uint)) → (response (tuple ...) uint)

Rules:
- Only the owner may confirm their clue.
- IDs are monotonically increasing.
- Emits events for add/confirm.

### deus-ex-middleware
Purpose: Users pre-fund a small pool of “saves”. A save can be burned to nullify a risky action before it finalizes (out of band signal; contract just tracks state).

Storage:
- saves: { owner: principal } → { quota: uint, used: uint, updated-at: uint }

Key entrypoints:
- (public deposit-saves (amount uint)) → bool
- (public consume-save ()) → bool
- (read-only get-saves (who principal)) → (response (tuple ...) uint)

Rules:
- You cannot consume if you have no remaining saves.
- Arithmetic is bounded; no under/overflow by design.
- Emits events on deposit/consume.

## Local Development

1) Install Clarinet and GitHub CLI.
2) Install dependencies (optional for tests):

```bash
npm install
```

3) Syntax check:

```bash
clarinet check
```

## Testing Ideas (not included)
- Add and confirm a clue; ensure only the owner can confirm.
- Deposit saves then consume until exhausted; ensure errors when none remain.

## Security Notes
- No inter-contract calls; isolated state per contract.
- No admin keys; fully user‑controlled flows.
- Keep notes short to avoid excessive chain data.

## License
MIT