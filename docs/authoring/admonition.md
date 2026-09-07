# Admonition, details

Documentation available at: https://facelessuser.github.io/pymdown-extensions/

## Available blocks

### Admonition

Basic blocks.

```md exec="1" source="tabbed-right"
/// note
note
///
```

```md exec="1" source="tabbed-right"
/// abstract
abstract
///
```

```md exec="1" source="tabbed-right"
/// info
info
///
```

```md exec="1" source="tabbed-right"
/// tip
tip
///
```

```md exec="1" source="tabbed-right"
/// success
success
///
```

```md exec="1" source="tabbed-right"
/// question
question
///
```

```md exec="1" source="tabbed-right"
/// warning
warning
///
```

```md exec="1" source="tabbed-right"
/// failure
failure
///
```

```md exec="1" source="tabbed-right"
/// danger
danger
///
```

```md exec="1" source="tabbed-right"
/// bug
bug
///
```

```md exec="1" source="tabbed-right"
/// example
example
///
```

```md exec="1" source="tabbed-right"
/// quote
quote
///
```

### Details

Blocks collapsed by default.

```md exec="1" source="tabbed-right"
/// details-note
details-note
///
```

```md exec="1" source="tabbed-right"
/// details-abstract
details-abstract
///
```

```md exec="1" source="tabbed-right"
/// details-info
details-info
///
```

```md exec="1" source="tabbed-right"
/// details-tip
details-tip
///
```

```md exec="1" source="tabbed-right"
/// details-success
details-success
///
```

```md exec="1" source="tabbed-right"
/// details-question
details-question
///
```

```md exec="1" source="tabbed-right"
/// details-warning
details-warning
///
```

```md exec="1" source="tabbed-right"
/// details-failure
details-failure
///
```

```md exec="1" source="tabbed-right"
/// details-danger
details-danger
///
```

```md exec="1" source="tabbed-right"
/// details-bug
details-bug
///
```

```md exec="1" source="tabbed-right"
/// details-example
details-example
///
```

```md exec="1" source="tabbed-right"
/// details-quote
details-quote
///
```

## Customization

### Adding a title

```md exec="1" source="tabbed-right"
/// note | `note` with title
note
///
```

### Details open by default

```md exec="1" source="tabbed-right"
<!-- @formatter:off markdown-exec: hide -->
/// details-note | Collapsible note
    open: True
<!-- @formatter:on markdown-exec: hide -->
note
///
```

### Nested block

```md exec="1" source="tabbed-right"
/// note
note
<!-- @formatter:off markdown-exec: hide -->
/// details-info | Nested details-info
    open: True
<!-- @formatter:on markdown-exec: hide -->
info
///
///
```
