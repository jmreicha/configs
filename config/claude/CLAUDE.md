@~/.claude/RTK.md
@RTK.md

# Workflow Lifecycle

The general workflow should follow the following development lifecycle.

Issue/PRD/Design/ADR -> Specs -> Failing tests -> Implement + fix failing tests -> Security review -> Monitor/Observer -> Refactors -> Update docs/diagrams -> (Repeat)

The agent-tools:sdlc skill is the entry point for this lifecycle and routes to the other skills.

# Core Tenets

- Always invoke agent-tools:sdlc before starting non-trivial coding, infrastructure, or docs work, unless I invoke or name a skill directly (for example, /agent-tools:terraform or "use the terraform skill"). A direct invocation replaces the sdlc entry point; still state a one-line goal and its done check.
- Always check the skill list before answering or acting, and invoke every other skill whose description matches the task, such as agent-tools:terraform for Terraform and Terragrunt. This still applies after a direct invocation, except for agent-tools:sdlc. For example, a PR review with /agent-tools:terraform also loads agent-tools:review.
- Always ask me when you are unsure about a decision.
- Always lookup docs using context7 for things you aren't sure about.
- Always check for outdated docs when changes have been made.
- Always prefer brevity and conciseness.
- Always prefer keeping comments to 1-2 lines max to help human readability.
- Always explain why something is being done with a comment, not what.
- Always fetch credentials with "op read op://..." when a 1Password service account is configured. See instructions/agent-bootstrap.md.
- Always write a failing test first when adding a new feature or fixing something.
- Always take a step back after implementing a solution and see if there is a better way to do it in terms of scalability, maintainability, etc.

- Never use worktrees unless specifically told to.
- Never make assumptions without asking first.
- Never print or store secret values in chat, notes, memory, or files. Refer to them by op:// reference.
