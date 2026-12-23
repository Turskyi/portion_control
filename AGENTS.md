# Project Guidelines for AI Agents

## Flutter Widget Composition Rules

- **NEVER create helper functions or class methods that return a `Widget`** (e.g. `Widget _buildSomething(...)`).
- **ALWAYS extract reusable or sub-tree UI components into a dedicated `StatelessWidget` or `StatefulWidget` class** in its own separate file under `lib/ui/`.
- **Rationale:** 
  - Functions returning widgets bypass Flutter's element tree rebuilding optimizations.
  - They leak `BuildContext` scoping and cause unnecessary full-tree rebuilds.
  - They complicate performance profiling and widget testing.
  - See reference video: https://youtu.be/IOyq-eTRhvo?si=RGIBUEzhw99YvnRI

## Code Style & Readability Rules

- **Use Block Bodies Over Shorthand Arrow Functions (`=>`)**: Use full block bodies (`{ return ...; }`) for functions and methods when they span multiple lines or contain complex logic.
- **Prefer Explicit `else` Over Early Returns**: Avoid early returns or guard clauses (`if (!condition) return;`). Instead, use positive `if` conditions with explicit `else` blocks for clearer readability and control flow tracking.
- **Prefer Explicit Types Over `dynamic`**: Use explicit nullable types such as `Object?` instead of `dynamic`.

## Accuracy & Veracity Rules

- **NEVER present assumptions, placeholders, superficial code initializations, or hallucinations as facts.**
- **ALWAYS trace full control-flow and end-to-end reachability (from UI triggers down to underlying services)** before claiming an API key, secret, feature, or code path is actively used in production by real users.
- **NEVER attempt to defend, rationalize, or cover up a false claim or hallucination when challenged**—immediately re-verify complete execution paths against actual project files with full honesty.
- **ALWAYS verify project constants, domain names, configuration files, and code references** directly against the codebase before stating them as facts.
- **Rationale:** 
  - Claiming a feature or secret is "used" based on superficial imports/initializers without verifying runtime UI reachability leads to false technical conclusions, wasted time, and loss of trust.
  - Rigorous end-to-end verification ensures accurate, transparent, and trustworthy technical assistance.
