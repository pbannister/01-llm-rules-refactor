# Semantic-sort naming
<!-- roles: implementor -->
<!-- rule: semantic-sort-naming -->

Use `<domain>_<role>_<purpose>_<variant>` for identifiers, omitting absent components.
Group related names by stable prefixes and apply the same order to plan blocks where applicable.
Use the established project vocabulary and acronym spelling.
Without a local precedent, capitalize an acronym only when the language or external interface requires it.
Preserve externally defined names and required framework, language and public API conventions.

Use plurals for collections and singulars for one entity, value or operation target.
Use an established predicate such as `is`, `has`, `can` or `should` for booleans where permitted.
Follow the language's constant style.
Give broad scopes descriptive names and reserve `i`, `s`, `n`, `p` and `o` for very small scopes.
Use `o1`, `o2` and `o3` only for an obvious local transformation sequence.
Give complex nested or structural types a semantic alias using the same component order, for example with `using` or `typedef`.

Check assigned filenames and directories for stable, sortable names with hyphens or underscores and no CamelCase unless externally required.
Prefer distinctive compound names for broadly referenced files and directories so a literal search isolates their uses.
For project-owned collections, form a semantic chain: prefix each child with its immediate parent's domain, as in `prompts/prompts-gates/gates-behavior/`.
Do not accumulate ancestor prefixes or repeat a domain in an already distinctive filename.
Preserve established top-level names, conventional filenames and external path contracts.
Use `<feature-number>-<feature-name>.md` for features and `<number>-<name>.md` for ordered prompts.
Prefix ordered scripts with `<number>-` before the domain and role.
Use `YYYY-MM-DD-HH-MM-SS-<description>.log` for timestamped logs.
Refer conflicts with assigned paths back to planning.
