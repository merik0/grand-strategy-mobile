# AI team automation plan (research result, nothing installed)

Status: **proposal only.** Written 2026-12-22. No automation, webhook, workflow, permission
or game file was changed to produce this document. The owner must approve before anything is
created. Merge authority stays with the owner.

## 1. Roles

| Role | Who | Can it be triggered automatically, free? |
| --- | --- | --- |
| Main developer (code, tests, fixes, PRs) | OpenHands | **Yes** — GitHub events reach OpenHands Cloud through the installed GitHub App |
| Independent reviewer (no code changes, no commits, no merge) | Antigravity | **No** — only cron automations; cloud automations are a paid plan feature |
| Coordinator / decision evaluator | ChatGPT | **No** — no free inbound trigger; the API is paid |
| Owner (final approval, merge) | User | Manual by definition |

## 2. Verified environment facts

Checked on 2026-12-22 against the live services, not assumed:

| Check | Result |
| --- | --- |
| `GET /api/automation/v1/capabilities` | `ready: true`, `triggerKinds: ["cron","event"]`, `maxAutomationTimeoutSeconds: 1800` |
| Event sources available | `github`, `jira_dc`, `bitbucket_data_center`, `azure_devops` |
| GitHub event keys | `pull_request.*`, `issue_comment.*`, `push`, `pull_request_review.*`, `workflow_run.*`, `check_run.*`, `check_suite.*`, `issues.*`, `release.*`, `status` |
| `GET /user/installations` (GitHub) | `openhands-ai` App installed, `repository_selection: selected` |
| Repos granted to that App | exactly 1: `merik0/grand-strategy-mobile` |
| `GET /repos/merik0/grand-strategy-mobile/hooks` | 0 webhooks — none needed, events arrive through the App |
| `RUNTIME_URL` | public `https://…prod-runtime.all-hands.dev`, so inbound event delivery works |
| `GET /api/automation/v1` | 0 existing automations |
| `GET /api/billing/credits` | `{"credits":"0.00"}` — no purchased credits |

Consequence: **PR opened, new commit, PR comment and CI result can all start an OpenHands run
with no GitHub-side setup at all.** The blocker is model usage, not connectivity.

## 3. What does not work on a free plan

| Capability | Reality | Consequence |
| --- | --- | --- |
| Antigravity review started by a GitHub event | No inbound webhook or API is documented. `/automation` is cron-only, and its docs state cloud automations "require Google AI Pro, Google AI Ultra, or an eligible work plan … (not included on Free or Google AI Plus)". Free tier keeps **local** automations, which need the desktop App running (`~/.gemini/config/sidecars/<id>/sidecar.json`). SDK "hooks/triggers" are in-process lifecycle hooks, not webhooks. | Antigravity review stays **manual**, started from the phone |
| ChatGPT started by a GitHub event | No free inbound trigger; the OpenAI API is paid | ChatGPT coordination stays **manual** (paste the report) |
| Automatic merge | Not offered, not wanted | Owner merges |
| OpenHands runs at zero cost | Every triggered run starts an agent conversation and spends model usage | Free quota must be confirmed before enabling event triggers |

So the honest end state is a **half-automated** loop:

```
GitHub event (App already installed)
        ↓
OpenHands automation  → gate report / review-comment fix / push to PR branch   AUTOMATIC
        ↓
Antigravity review                                                            MANUAL (phone)
        ↓
ChatGPT coordination                                                          MANUAL (paste)
        ↓
Owner merge + milestone APK                                                   MANUAL
```

## 4. Proposed automations

Two, no more. Both are OpenHands automations, not GitHub Actions, so no workflow trigger changes.

### 4.1 `gsm-pr-gate` — test evidence on every new PR

| Field | Value |
| --- | --- |
| Trigger | `event`, `source: github`, `on: ["pull_request.opened", "pull_request.ready_for_review"]` |
| Filter | `repository.full_name == 'merik0/grand-strategy-mobile'` |
| Timeout | 1800 s |
| Repos | `merik0/grand-strategy-mobile` |
| Secrets | `GITHUB_TOKEN` only |
| Writes to the repo | **Comments only.** No code, no commit, no push, no merge, no APK |

Why it matters: the GitHub Actions workflows are manual-dispatch, so today a new PR gets no
automatic verification. This closes that gap without touching any workflow.

Prompt draft:

```
You are the automated test gate for merik0/grand-strategy-mobile, a Godot 4.4.1 GDScript
grand strategy game. This run only reports test evidence.

Hard limits: do NOT modify code, do NOT commit, do NOT push, do NOT merge, do NOT edit
.github/workflows, do NOT build an APK.

1. From the event payload read the pull request number, head sha and base branch.
2. List the PR comments. If any body contains the marker
   <!-- oh-gsm pr=<number> sha=<head sha> kind=gate -->, stop immediately and post nothing.
3. Check out the PR head branch.
4. Install Godot 4.4.1 the same way .github/workflows/godot-validation.yml does.
5. Run the gate: `godot --headless --editor --path . --quit` (no SCRIPT ERROR); every
   tests/test_*.gd through tools/run_godot_test.sh; `python3 tools/validate_world_data.py`;
   `pip install shapely==2.2.0` then `python3 tools/validate_provinces.py`;
   `python3 tools/validate_country_state.py`; `python3 tools/build_country_state.py --check`;
   and `godot --headless --path . --quit-after 120`.
6. Post exactly one PR comment in Turkish, starting with
   <!-- oh-gsm pr=<number> sha=<head sha> kind=gate -->, holding a table of every step with
   PASS or FAIL and the first error line of each failure. Maximum 30 lines.
7. If anything fails, do not try to fix it in this run. Report and stop.
```

### 4.2 `gsm-review-fix` — address a review comment

| Field | Value |
| --- | --- |
| Trigger | `event`, `source: github`, `on: ["issue_comment.created", "pull_request_review.submitted"]` |
| Filter | `repository.full_name == 'merik0/grand-strategy-mobile' && icontains(comment.body, '@openhands') && sender.type == 'User'` |
| Timeout | 1800 s |
| Repos | `merik0/grand-strategy-mobile` |
| Secrets | `GITHUB_TOKEN` only |
| Writes to the repo | Commits **only** to the PR's own head branch, only when the gate is green |

Note: inline review-comment events (`pull_request_review_comment.created`) are not in the
deployment's GitHub event list, so a general PR comment or a submitted review is the trigger.
Antigravity findings therefore have to be posted as a PR comment containing `@openhands`.

Prompt draft:

```
You are the fix agent for merik0/grand-strategy-mobile.

Hard limits: never merge, never push to main, never edit .github/workflows, never build an APK,
never rewrite or delete existing systems. Work only on the PR's own head branch.

1. Read the triggering comment or review body and the PR context.
2. Count the markers <!-- oh-gsm pr=<number> kind=fix attempt= --> in the PR comments. If the
   highest attempt is already 3, post one comment saying the three-round limit is reached and
   manual review is needed, then stop.
3. If the request is unclear, or asks for something outside docs/PHASED_IMPLEMENTATION_PLAN.md,
   post one clarifying question and stop. Do not guess.
4. Check out the PR head branch and make the smallest change that addresses the request.
5. Run the full gate, the same commands as gsm-pr-gate. If it fails and you cannot fix it in
   this run, revert your change, post the failure detail and stop. Never leave the branch red.
6. Commit and push to the PR head branch only.
7. Post one Turkish comment starting with
   <!-- oh-gsm pr=<number> kind=fix attempt=<previous+1> sha=<new head sha> --> that lists the
   changed files and the gate result.
```

### 4.3 Loop and duplicate protection

| Risk | Control |
| --- | --- |
| Same PR and commit reviewed twice | Hidden marker per `pr` + `sha` + `kind`; a matching marker makes the run exit silently |
| Endless fix → push → gate → fix cycle | Fix marker carries `attempt=`; at 3 the automation stops and asks for manual review |
| Automation reacting to its own comments | Filter requires `sender.type == 'User'` and an `@openhands` mention from a human |
| Automation reacting to its own pushes | The gate automation does not listen to `pull_request.synchronize` by default |
| Run leaves the branch broken | A failing gate means revert and no push; the automation never commits red |
| Run hangs | 1800 s platform cap, plus explicit per-command expectations in the prompt |
| Automation tries to merge | Forbidden in the prompt; the GitHub App token used by the agent has no merge step in any flow |

## 5. What the owner has to do once

1. **Approve** the two automations.
2. **Confirm model usage is available** for triggered runs. `/api/billing/credits` reports
   `0.00` (no purchased credits); the free quota state is not exposed through the API, so it
   has to be read from the OpenHands usage page. Without usable quota every run fails at the
   first model call.
3. **GitHub: nothing.** The App is installed and scoped to this repository. No webhook, no
   token, no phone-side setting.
4. **Antigravity:** nothing to install; reviews are started by hand from the phone.
5. **ChatGPT:** nothing to install; reports are pasted in by hand.

## 6. Install steps after approval

1. Create `gsm-pr-gate`:
   `POST /api/automation/v1/preset/prompt` with `name`, the prompt above, `timeout: 1800`,
   `repos: [{url: "https://github.com/merik0/grand-strategy-mobile"}]`, and the event trigger
   from section 4.1.
2. **Smoke test before anything else:** `POST /api/automation/v1/{id}/dispatch`, then read
   `/api/automation/v1/{id}/runs` and the run logs. Confirm Godot installs, the 18 tests run
   and a comment is posted. If this fails, stop, disable the automation and report.
3. Create `gsm-review-fix` the same way with the section 4.2 trigger.
4. Real test: comment `@openhands gate` on a draft PR and confirm the marked reply appears.
   This first test is report-only, so no code is touched.
5. Record the setup in this document and in `CURRENT_STATE.md` through a separate docs branch
   and draft PR.
6. On any failure: `PATCH /api/automation/v1/{id}` with `{"enabled": false}`, then report to the
   owner. No silent retries.

## 7. Automatic versus manual

| Automatic | Manual |
| --- | --- |
| Test gate report when a PR opens or becomes ready | Antigravity independent review |
| Fixing a review comment that mentions `@openhands` | ChatGPT coordination and decisions |
| Duplicate suppression and the 3-round limit | Merge, release decisions |
| Stopping and reporting on failure | M1–M4 APK builds |
| — | GitHub Actions workflows (unchanged, manual) |

## 8. Cost

Every triggered run is a full agent conversation: model usage plus sandbox time. The gate needs
about a minute of setup (Godot download) and two to three minutes of tests, well inside the
1800 s cap. Volume is low by design: one gate run per PR opening, and fix runs only when a human
mentions `@openhands`.

Cheaper variant if model usage becomes a constraint: implement the gate as a plugin-spec
automation with `entrypoint.runner: "script"`. It runs the same commands with no LLM and posts
the result deterministically. Cost: one small `automation/` plugin folder in this repository,
which needs its own approval. The fix automation still needs a model.

## 9. Open questions for the owner

1. Approve both automations as described?
2. Gate on PR opening only (cheap, default), or also on every new commit (`pull_request.synchronize`)?
3. Gate as a model-driven prompt preset (simple) or as an LLM-free plugin script (cheaper, needs a repo folder)?
4. Confirm model usage is available for triggered runs, given `credits: 0.00`.

## 10. What this document did not do

- No automation, webhook, secret or permission was created or changed.
- No GitHub Actions trigger was touched.
- No game code, game system or existing PR was modified.
- The PR #5 clock-fix instruction was not started.
