---
title: Documentation
icon: lucide/book-open-text
---

## [Zensical](https://github.com/zensical/zensical)

This project uses [`zensical`](https://github.com/zensical/zensical) to provide this documentation
from the Markdown files in the `docs` directory.

You can serve the documentation locally with:

```console exec="1" source="console"
$ export TASK_DRY=1  # markdown-exec: hide
$ task docs:serve
```

## [Doxygen](https://www.doxygen.nl/index.html)

The doxygen documentation can be built using the following task:

```console exec="1" source="console"
$ export TASK_DRY=1  # markdown-exec: hide
$ task dev:meson:compile:doc
```
