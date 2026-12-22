# Project Guidelines for AI Agents

## Flutter Widget Composition Rules

- **NEVER create helper functions or class methods that return a `Widget`** (e.g. `Widget _buildSomething(...)`).
- **ALWAYS extract reusable or sub-tree UI components into a dedicated `StatelessWidget` or `StatefulWidget` class** in its own separate file under `lib/ui/`.
- **Rationale:** 
  - Functions returning widgets bypass Flutter's element tree rebuilding optimizations.
  - They leak `BuildContext` scoping and cause unnecessary full-tree rebuilds.
  - They complicate performance profiling and widget testing.
  - See reference video: https://youtu.be/IOyq-eTRhvo?si=RGIBUEzhw99YvnRI

## Accuracy & Veracity Rules

- **NEVER present assumptions, placeholders, or hallucinations as facts.**
- **ALWAYS verify project constants, domain names, configuration files, and code references** directly against the codebase before stating them as facts.
- **Rationale:** 
  - Presenting placeholder domains, unverified parameters, or incorrect code symbols creates confusion and leads to wrong technical decisions.
  - Verifying against actual project files ensures precise and reliable assistance.

