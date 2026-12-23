---
name: improve-codebase-architecture
description: Find and implement refactors that put a whole responsibility behind a small interface and make its behavior easier to test.
---

Follow a real caller through the code. Look for decisions repeated across callers, rules split across files and tests that pass even when the caller uses a helper incorrectly. Prefer a small interface that hides those decisions.

If the scope is open, rank a few concrete candidates. For each, name the coupled code, what can go wrong and the behavior a test should cover. Recommend where to start and ask which to tackle. Skip this step when the user has already chosen the work.

Implement the selected refactors directly. "All" means all of them. Choose the simplest interface that fits the callers. Ask only when a trade-off needs the user's judgment. If the user asked only for a review or design, stop there.

Test through the new interface. Use [REFERENCE.md](REFERENCE.md) to choose how to handle dependencies. Replace redundant helper tests once their behavior is covered. Run the relevant checks and report what changed and what remains unverified.

Create GitHub issues only when explicitly requested, using the write-an-issue skill.
