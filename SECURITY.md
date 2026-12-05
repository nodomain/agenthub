# Security Policy

## Reporting a vulnerability

Do not open a public issue for security problems. Use GitHub's private
vulnerability reporting (Security tab, "Report a vulnerability"). Expect an
acknowledgement within a few days.

## Scope

This repository contains setup scripts and container definitions. The UI
password, the OpenRouter key and the Tailscale login are secrets. They must
never be committed or pasted into issues.

## Automated maintenance

- Dependabot opens weekly update pull requests for GitHub Actions and Docker
  base images, plus security updates for any dependency.
- Patch and minor updates from Dependabot are squash-merged automatically once
  CI passes. Major updates wait for a human.
- Secret scanning and push protection are enabled on the repository.
- CI runs gitleaks on every push and pull request.
