# Mage-OS infrastructure

This repository contains infrastructure code like github actions and related code, and also serves as a place for technical [discussions](https://github.com/mage-os/infrastructure/discussions).

## Distribution CI

Actions and reusable workflows used by [mage-os/mageos-magento2](https://github.com/mage-os/mageos-magento2). Callers reference them at `@main`, so one copy serves every release branch.

| Path | Kind |
| --- | --- |
| [`actions/coding-standard-baseline`](./actions/coding-standard-baseline/README.md) | Composite action |
| [`actions/setup-di-compile`](./actions/setup-di-compile/README.md) | Composite action |
| [`actions/nx-integration-tests-setup`](./actions/nx-integration-tests-setup/action.yml) | Composite action |
| [`actions/supported-services-matrix-calculator`](./actions/supported-services-matrix-calculator/action.yml) | Composite action |
| [`actions/warden/setup-environment`](./actions/warden/setup-environment/README.md) | Composite action |
| [`actions/warden/integration-tests`](./actions/warden/integration-tests/action.yml) | Composite action |
| [`.github/workflows/nx-integration-tests.yml`](./.github/workflows/nx-integration-tests.yml) | Reusable workflow |
| [`.github/workflows/full-integration-tests.yml`](./.github/workflows/full-integration-tests.yml) | Reusable workflow |
| [`.github/workflows/unit-tests.yml`](./.github/workflows/unit-tests.yml) | Reusable workflow |

Example: `uses: mage-os/infrastructure/actions/warden/setup-environment@main`.
