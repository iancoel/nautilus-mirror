## References

- https://github.com/scikit-build/ninja-python-distributions/blob/master/pyproject.toml

## Python

Take care of installing the right version of Python.

```shell
PY_VERSIONS=(3.11.9 3.12.10 3.13.14 3.14.6)

for PY_VERSION in "${PY_VERSIONS[@]}"; do
    echo "=== Installing Python ${PY_VERSION} ==="
    curl -o python.pkg "https://www.python.org/ftp/python/${PY_VERSION}/python-${PY_VERSION}-macos11.pkg"
    sudo installer -pkg python.pkg -target /
    rm -f python.pkg
done
```

```zsh
PY_VERSION=3.14.6
curl -o python.pkg "https://www.python.org/ftp/python/${PY_VERSION}/python-${PY_VERSION}-macos11.pkg"

cat > ./choicechanges.plist <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<array>
        <dict>
                <key>attributeSetting</key>
                <integer>1</integer>
                <key>choiceAttribute</key>
                <string>selected</string>
                <key>choiceIdentifier</key>
                <string>org.python.Python.PythonTFramework-3.14</string>
        </dict>
</array>
</plist>
EOF

sudo installer -pkg ./python.pkg -applyChoiceChangesXML ./choicechanges.plist -target /
rm -f python.pkg
```

## Brew: both architectures

Source: [gist/jamesmurdza](https://gist.github.com/jamesmurdza/6500c256353fb2bbd4046e1c4c0488dc)

```shell
# Setup dual-architecture Homebrew on a M1 Mac.

# 1. Install Homebrew for M1:
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 2. Install Homebrew for Rosetta:
arch -x86_64 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 3. Alias brew_x86 to the ARM version of Rosetta.
echo 'alias brew_x86="arch -x86_64 /usr/local/bin/brew"' >> ~/.zshrc

# 4. Verify that everything worked:
which brew        # Should be: /opt/homebrew/bin/brew
brew --prefix     # Should be: /opt/homebrew
which brew_x86    # Should be: arch -x86_64 /usr/local/bin/brew
brew_x86 --prefix # Should be: /usr/local

# Uninstall Homebrew:
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/uninstall.sh)" # Uninstall Rosetta brew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/uninstall.sh)" # Uninstall M1 brew
```

```shell
NONINTERACTIVE=1 arch -x86_64 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

## Gfortran

Maybe this https://github.com/pypa/cibuildwheel/discussions/1051,
with https://github.com/MacPython/gfortran-install/tree/master

## cibuildwheel

```shell
uvx cibuildwheel --platform linux nautilus-astrochem-code
uvx cibuildwheel --archs arm64 nautilus-astrochem-code
uvx cibuildwheel --archs x86_64 nautilus-astrochem-code
```

```
tart clone ghcr.io/cirruslabs/macos-runner:sonoma sonoma-runner
```

## runner

brew services start gitlab-runner

/opt/homebrew/opt/gitlab-runner/bin/gitlab-runner run --syslog

## podman

https://docs.gitlab.com/runner/executors/kubernetes/use_podman_with_kubernetes/
