---
icon: lucide/pen-tool
---

# Authoring

This section aims to regroup useful information to write the documentation.
Most of them are how to do specific things in Markdown.

/// info

[`markdown-exec`](https://github.com/pawamoy/markdown-exec) is used to show both the
markdown source and the rendered output (literate Markdown).
///

## Links

### Link to a page

```md exec="1" source="block"
[text](../authoring/index.md)
```

### Link to a page with a specific anchor {id="authoring_specific_anchor"}

The current section have the following attributes: `{id="authoring_specific_anchor"}`

```md
### Link to a page with a specific anchor {id="authoring_specific_anchor"}
```

```md exec="1" source="block"
[text](../authoring/index.md#authoring_specific_anchor)
```

### Tooltip

```md exec="1" source="block"
[text](../authoring/index.md "Tooltip")
```

### Preview

```md exec="1" source="block"
[text](../authoring/index.md){ data-preview }
```
