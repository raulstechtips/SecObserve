# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Set `argo-release-targets` in `project-pipeline-config.yaml`. When `argo-deploy` is on, a release opens a `cluster-config` pull request for `argo/prod/secobserve.yaml`. The library no longer uses `project-name` as a default target ([DEVSECOPS-239](https://raulstechtips.atlassian.net/browse/DEVSECOPS-239)).

### Fixed

- Allow public HTTPS egress for license data and other external downloads while keeping private networks restricted ([DEVSECOPS-218](https://raulstechtips.atlassian.net/browse/DEVSECOPS-218)).

### Added

- Add the SecObserve wrapper chart with CloudNativePG, production network policies and security checks. Deploy pull request builds to the dev cluster at `secobserve.dev.raulstechtips.dev` ([DEVSECOPS-218](https://raulstechtips.atlassian.net/browse/DEVSECOPS-218)).
- Generate application credentials for new installations, preserve existing DEV credentials, and allow optional scoped Keycloak access for production OIDC ([DEVSECOPS-218](https://raulstechtips.atlassian.net/browse/DEVSECOPS-218)).
