# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

### Changed

- Dependency updates
  - Upgrade the `cnpg-cluster` chart from `1.1.0` to `1.1.1`.

- Dependency updates
  - Upgrade `jenkins-shared-library` from `1.3.0` to `2.1.1`.

- Dependency updates
  - Upgrade the `cnpg-cluster` chart from `1.0.2` to `1.1.0`.
  - Upgrade the `secobserve` chart from `2.0.3` to `2.0.4`.

- Dependency updates
  - Upgrade the `cnpg-cluster` chart from `1.0.1` to `1.0.2`.

- Dependency updates
  - Upgrade `jenkins-shared-library` from `1.2.0` to `1.3.0`.
  - Upgrade the `secobserve` chart from `2.0.0` to `2.0.3`.

### Fixed

## [1.1.0] - 2026-12-26

### Changed

- [DEVSECOPS-251](https://raulstechtips.atlassian.net/browse/DEVSECOPS-251)
  - Upgrade the `cnpg-cluster` chart from `0.2.0-main-60e1817-6` to `1.0.1`. The database certificate is now valid for 90 days instead of 1 year. The backup cleanup job also gets the image `alpine/k8s` `1.37.3`.

- [DEVSECOPS-250](https://raulstechtips.atlassian.net/browse/DEVSECOPS-250)
  - Upgrade `jenkins-shared-library` from `1.1.0` to `1.2.0`.

- Hotfix: Upgrade `jenkins-shared-library` from `1.0.0` to `1.1.0`.

## [1.0.0] - 2026-12-12

### Added

- [DEVSECOPS-218](https://raulstechtips.atlassian.net/browse/DEVSECOPS-218)
    - Add the SecObserve wrapper chart with CloudNativePG, production network policies and security checks.
    - Generate application credentials for new installations, preserve existing DEV credentials, and allow optional scoped Keycloak access for production OIDC.

### Changed

- [DEVSECOPS-245](https://raulstechtips.atlassian.net/browse/DEVSECOPS-245)
    - Fix CHANGELOG format.
    - Update Shared Jenkins Library to 1.0.0

- [DEVSECOPS-239](https://raulstechtips.atlassian.net/browse/DEVSECOPS-239)
    - Set `argo-release-targets` in `project-pipeline-config.yaml`. When `argo-deploy` is on, a release opens a `cluster-config` pull request for `argo/prod/secobserve.yaml`. The library no longer uses `project-name` as a default target.

### Fixed

- [DEVSECOPS-218](https://raulstechtips.atlassian.net/browse/DEVSECOPS-218)
    - Allow public HTTPS egress for license data and other external downloads while keeping private networks restricted.

[Unreleased]: https://github.com/raulstechtips/SecObserve/compare/1.1.0...HEAD
[1.1.0]: https://github.com/raulstechtips/SecObserve/compare/1.0.0...1.1.0
[1.0.0]: https://github.com/raulstechtips/SecObserve/releases/tag/1.0.0
