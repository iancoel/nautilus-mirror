---
title: CI
icon: lucide/infinity
---

The `.gitlab-ci.yaml` file defines job run by the forge when new commit are added on the main branch or when new merge requests are created.
It also defines specific job when new version of the code are released.

## Process

### Merge requests

By default, no job are run on branch other that main.

To start the process of merging branch with the default one, user should open a merge request.

Doing so will allow the forge to run a set of jobs to ensure that the code is valid and that the tests are passing.

### New release

When a new version should be released, creating a tag on the main branch will trigger a job to publish the new version of the code:

The following jobs are run:

- Publish the documentation as a Gitlab Pages
- Publish to PyPI the source distribution of `nautilus-astrochem` and `nautilus-astrochem-code`.
- Optionally, build and publish wheels for `nautilus-astrochem-code`, requires `macOS` runner.

/// note

The source distribution ensure that all user can at least build the code from source during the installation.
They will need to install the required dependencies for that.
///

/// warning

For now, wheels for linux should be built by maintainers.
For `macOS`, a runner should be made available.
///
