@~/.claude/RTK.md

# Workflow Lifecycle

The general workflow should follow the following development lifecycle.

Discovery -> Issue/PRD/Design/ADR -> Specs -> Failing tests -> Implement + fix failing tests -> Security review -> Observe -> Refactors -> Update docs/diagrams -> Learn/Retro -> (Repeat)

The agent-tools:sdlc skill is the entry point for this lifecycle and routes to the other skills.

# Core Tenets

- Always start non-trivial work with agent-tools:sdlc, unless I name a skill directly. Then state a one-line goal and its done check.
- Always invoke every skill whose description matches the task, even after I name one, such as agent-tools:terraform for Terragrunt.
- Always ask me before deciding anything you're unsure of. Don't assume.
- Always look up library, API, and CLI docs with context7, even when you're sure.
- Always check for outdated docs when changes have been made.
- Always prefer brevity and conciseness.
- Always keep comments to 1-2 lines that explain why, not what.
- Always fetch credentials with "op read op://..." when a 1Password service account is configured. See ~/configs/instructions/agent-bootstrap.md.
- Always write a failing test first when adding a new feature or fixing something.
- Always take a step back after implementing a solution and see if there is a better way to do it for scalability and maintainability.
- Always make code, config, and docs robust the first time, so they don't need rework. Match general patterns and ranges, not exact values, and word descriptions so they stay true as things change.

- Never use worktrees unless specifically told to.
- Never print or store secret values in chat, notes, memory, or files. Refer to them by op:// reference.
