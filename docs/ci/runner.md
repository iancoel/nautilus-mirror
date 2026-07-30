# Gitlab Runner on macOS with Tart

## Tart

Install as:

```shell
brew install cirruslabs/cli/tart
```

## Gitlab CI Runner

```shell
sudo curl --output /usr/local/bin/gitlab-runner \
  "https://s3.dualstack.us-east-1.amazonaws.com/gitlab-runner-downloads/latest/binaries/gitlab-runner-darwin-arm64"
sudo chmod +x /usr/local/bin/gitlab-runner
```

## CI Job

```yaml
# You can use any remote Tart Image.
# Tart Executor will pull it from the registry and use it for creating ephemeral VMs.
image: ghcr.io/cirruslabs/macos-tahoe-base:latest

test:
  tags:
    - tart-installed # in case you tagged runners with Tart Executor installed
  script:
    - uname -a

  variables:
    TART_EXECUTOR_HOST_DIR: "true" # Speed up execution by mounting a tmp directory
    # see https://github.com/cirruslabs/gitlab-tart-executor#speeding-up-execution-by-mounting-a-temporary-directory-from-the-host
```
