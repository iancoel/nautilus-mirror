---
title: Testing
icon: lucide/bug-off
---

Testing the code is a specific usage; we expect the code to compile, the main question is are we using the correct binary.

Using `uv`, specifically `uvx`, we present a way to run the code on a scientific case properly.

/// success

This is also a good method to test code on reported bugs.
With it, we can provide fix and allow the user to test them before publishing them on PyPI.
///

## Testing the code

- Development side:

    - Start your work by creating a new branch
    - Edit the code
    - Commit the changes
    - Push the branch to the forge

- In your test directory:

    - Launch the code using your branch as source.
        In the following examples, the branch `am/dev` is used.

/// tab | :fontawesome-brands-gitlab: IN2P3

```console
$ uvx git+https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus.git@am/dev#subdirectory=nautilus-astrochem
```
///

/// tab | :fontawesome-brands-gitlab: Framagit

```console
$ uvx git+ssh://git@framagit.org/Wakelam/nautilus.git@am/dev#subdirectory=nautilus-astrochem
```
///

/// info

At each execution, `uv` take care of checking if its cache is up to date, if necessary it will build the code.
Then execute it inside an isolated environment.

This allows you to execute the code without having to worry about path or cache issues.
///

/// info

In this case the git repository is your source of truth.
The output from the simulation should be tagged with the sha of the latest commit of your branch.
This allows you to easily compare the results between different versions of the code.
///

## Python tests

Both packages have a dedicated test suite implemented using `pytest`.

```console exec="1" source="console"
$ export TASK_DRY=1  # markdown-exec: hide
$ task tests:pytest
```
