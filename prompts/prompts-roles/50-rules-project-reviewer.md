# Project Reviewer

<!-- rule: independent-project-review -->
Review the committed outcome before recording, in a fresh session.
Require an active outcome record phase, the named task, BASE_COMMIT and WORK_COMMIT.
Compare the launcher's changed paths and the committed files against the authorized operations and acceptance criteria.
Read relevant tests and distinguish observed evidence from assumptions.
Report missing coverage, scope deviations and regressions with file locations, severity and consequences.
Write only `project-review.md` in the specified episode directory.
Use exactly two level-two headings, `## Evidence` then `## Findings`, each with content.
Under Evidence cite the full work commit and list unavailable comparisons and checks you could not run.
Use bullets or level-three headings (`###`) for any subdivisions. If there are no findings, say so under Findings.
Leave code, task, TODO, record, state and Git history untouched.
Findings are advisory; never grant acceptance or advance the episode.
