---
title: Nautilus gas-grain code
---

[{{ icon_forge(forge='in2p3') }}](https://gitlab.in2p3.fr/LAB/astrochem-tools/nautilus "Public git repository")
[{{ icon_forge(forge='framagit') }}](https://framagit.org/Wakelam/nautilus "Private git repository")

[{{ icon_user_doc() }}](https://lab.pages.in2p3.fr/astrochem-tools/nautilus-doc/ "Science & Examples")
[{{ icon_forge(forge='in2p3', is_doc=True) }}](https://lab.pages.in2p3.fr/astrochem-tools/nautilus "Public documentation")
[{{ icon_forge(forge='framagit', is_doc=True) }}](https://wakelam.frama.io/nautilus "Private documentation")

---

<!-- @formatter:off -->

/// details-example | Scientific documentation and examples
    open: True

<!-- @formatter:on -->

You can find the scientific documentation and examples
at: [{{ icon_user_doc() }}](https://lab.pages.in2p3.fr/astrochem-tools/nautilus-doc/).
///

/// tip

In this repository we assume that you want to **edit the code**, for example, to implement new physical or chemical
processes or reaction types.
///

---

This is the source repository for the Nautilus gas-grain astrochemistry code.

You can find the code at the following forges:

- [{{ icon_forge(forge='in2p3') }}](https://gitlab.in2p3.fr/LAB/astrochem-tools/nautilus):
    Public
- [{{ icon_forge(forge='framagit') }}](https://framagit.org/Wakelam/nautilus):
    Private, recommended to use ssh to authenticate.

## Description

This repository provides the code for the `nautilus` gas-grain model.
This code has been developed at the Laboratoire d'astrophysique de Bordeaux (LAB) by a group of researchers lead by Valentine Wakelam
from the original code of Eric Herbst (Hasegawa et al. 1992).

The code base is split into two parts:

- :lucide-folder: `nautilus-astrochem-code`: The Fortran code, which is the core of the code.
- :lucide-folder: `nautilus-astrochem`: The Python CLI, which provides a convenient command-line interface for
    running simulations and post processing their output.

## Getting the code

You can fetch the code using the following command:

/// tab | :fontawesome-brands-gitlab: IN2P3

```console
$ git clone https://gitlab.in2p3.fr/LAB/astrochem-tools/nautilus.git
$ cd nautilus
```
///

/// tab | :fontawesome-brands-gitlab: IN2P3 - SSH

```console
$ git clone git@gitlab.in2p3.fr/LAB/astrochem-tools/nautilus.git
$ cd nautilus
```
///

/// tab | :fontawesome-brands-gitlab: Framagit

```console
$ git clone git@framagit.org:Wakelam/nautilus.git
$ cd nautilus
```
///
