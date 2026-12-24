# GitHub API Endpoints Used by Gito

All endpoints target `https://api.github.com` with `Authorization: Bearer <token>`.

## User
| Method | Path | Used by |
|--------|------|---------|
| GET | `/user` | Account validation |

## Rate Limit
| Method | Path | Used by |
|--------|------|---------|
| GET | `/rate_limit` | Dashboard |

## Repositories
| Method | Path | Used by |
|--------|------|---------|
| GET | `/user/repos` | Repos list (infinite pagination) |
| POST | `/user/repos` | Create repo |
| PATCH | `/repos/{owner}/{repo}` | Rename / update |
| DELETE | `/repos/{owner}/{repo}` | Delete repo |

## Branches & Refs
| Method | Path | Used by |
|--------|------|---------|
| GET | `/repos/{owner}/{repo}/branches` | Branch list |
| GET | `/repos/{owner}/{repo}/git/ref/heads/{branch}` | Branch SHA |
| POST | `/repos/{owner}/{repo}/git/refs` | Create branch / tag |
| PATCH | `/repos/{owner}/{repo}/git/refs/heads/{branch}` | Update ref (push) |
| DELETE | `/repos/{owner}/{repo}/git/refs/heads/{branch}` | Delete branch |

## Git Data API
| Method | Path | Used by |
|--------|------|---------|
| GET | `/repos/{owner}/{repo}/git/commits/{sha}` | Commit tree SHA |
| GET | `/repos/{owner}/{repo}/git/trees/{sha}?recursive=1` | Recursive tree |
| POST | `/repos/{owner}/{repo}/git/blobs` | Create blob (base64) |
| POST | `/repos/{owner}/{repo}/git/trees` | Create tree |
| POST | `/repos/{owner}/{repo}/git/commits` | Create commit |

## Contents
| Method | Path | Used by |
|--------|------|---------|
| GET | `/repos/{owner}/{repo}/contents/{path}` | File read |
| PUT | `/repos/{owner}/{repo}/contents/{path}` | File save |

## Commits / Compare
| Method | Path | Used by |
|--------|------|---------|
| GET | `/repos/{owner}/{repo}/commits` | History |
| GET | `/repos/{owner}/{repo}/commits/{sha}` | Commit detail |
| GET | `/repos/{owner}/{repo}/compare/{base}...{head}` | Compare |

## Pull Requests
| Method | Path | Used by |
|--------|------|---------|
| GET | `/repos/{owner}/{repo}/pulls` | PR list |
| GET | `/repos/{owner}/{repo}/pulls/{number}` | PR detail |
| GET | `/repos/{owner}/{repo}/pulls/{number}/files` | PR files |
| POST | `/repos/{owner}/{repo}/pulls` | Create PR |
| POST | `/repos/{owner}/{repo}/pulls/{number}/reviews` | Review |
| PUT | `/repos/{owner}/{repo}/pulls/{number}/merge` | Merge |

## Issues
| Method | Path | Used by |
|--------|------|---------|
| GET | `/repos/{owner}/{repo}/issues` | Issue list |
| POST | `/repos/{owner}/{repo}/issues` | Create issue |
| PATCH | `/repos/{owner}/{repo}/issues/{number}` | Update |
| GET/POST | `/repos/{owner}/{repo}/issues/{number}/comments` | Comments |
| GET | `/repos/{owner}/{repo}/labels` | Labels |

## Tags & Releases
| Method | Path | Used by |
|--------|------|---------|
| GET | `/repos/{owner}/{repo}/tags` | Tags list |
| GET | `/repos/{owner}/{repo}/releases` | Releases list |
| POST | `/repos/{owner}/{repo}/releases` | Create release |

## Actions (Build Center)
| Method | Path | Used by |
|--------|------|---------|
| GET | `/repos/{owner}/{repo}/actions/workflows` | Workflows |
| POST | `/repos/{owner}/{repo}/actions/workflows/{id}/dispatches` | Dispatch |
| GET | `/repos/{owner}/{repo}/actions/runs` | Runs list |
| GET | `/repos/{owner}/{repo}/actions/runs/{id}` | Run detail |
| GET | `/repos/{owner}/{repo}/actions/runs/{id}/jobs` | Jobs |
| POST | `/repos/{owner}/{repo}/actions/runs/{id}/cancel` | Cancel |
| POST | `/repos/{owner}/{repo}/actions/runs/{id}/rerun` | Re-run |
| POST | `/repos/{owner}/{repo}/actions/runs/{id}/rerun-failed-jobs` | Re-run failed |
| GET | `/repos/{owner}/{repo}/actions/runs/{id}/logs` | Logs ZIP |
| GET | `/repos/{owner}/{repo}/actions/runs/{id}/artifacts` | Artifacts |
| GET | `/repos/{owner}/{repo}/actions/artifacts/{id}/zip` | Artifact ZIP |

## Token Scopes Required

| Feature | Classic PAT | Fine-grained PAT |
|---------|-------------|------------------|
| Repos, contents, branches | `repo` | Contents: R/W, Metadata: R |
| Actions | `workflow` | Actions: R |
| Delete repository | `delete_repo` | Administration: R/W |
| Issues / PRs | `repo` | Issues: R/W, Pull requests: R/W |

Authenticated rate limit: **5,000 / hour**.
