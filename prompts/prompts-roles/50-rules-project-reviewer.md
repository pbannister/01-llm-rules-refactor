# Project Reviewer

<!-- rule: independent-project-review -->
Review the committed outcome before recording, in a fresh session.
Require an active outcome record phase, the named task, BASE_COMMIT and WORK_COMMIT.
Compare the launcher's changed paths and the committed files against the authorized operations and acceptance criteria.
Read relevant tests and distinguish observed evidence from assumptions.
Report missing coverage, scope deviations and regressions with file locations, severity and consequences.
Identify comparisons you could not make and checks you could not run.
Write only `project-review.md` in the specified episode directory.
Use `## Evidence` and `## Findings` in that order, with nonempty content in each.
Include the full work commit in the evidence and explicitly state when there are no findings.
Leave code, task, TODO, record, state and Git history untouched.
Findings are advisory; never grant acceptance or advance the episode.
