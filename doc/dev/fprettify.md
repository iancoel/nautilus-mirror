# [fprettify](https://github.com/fortran-lang/fprettify)

`fprettify is an auto-formatter for modern Fortran code that imposes strict whitespace formatting, written in Python.`

## Apply

```shell
fprettify -c /workspaces/nautilus/.gitlab/linters/.fprettify.yaml -r src
```

## Diff

```shell
fprettify -c /workspaces/nautilus/.gitlab/linters/.fprettify.yaml -d -r src
```

## Apply

```shell
fprettify -c /workspaces/nautilus/.gitlab/linters/.fprettify.yaml -d -r src
```

## Disable formatting localy

```fortran
A = [-1,   10, 0, & !&
      0, 1000, 0, & !&
      0,   -1, 1]   !&
```

or,

```fortran
!&<
A = [-1,   10, 0, &
      0, 1000, 0, &
      0,   -1, 1]
!&>
```
