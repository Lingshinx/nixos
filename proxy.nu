#!/usr/bin/env -S nu -n

use std-rfc str
const self = path self

def main [on: bool --proxy: string] {
  let proxy = $proxy | default $env.https_proxy?
  if not (is-admin) {
    sudo $self $on ...(if ($proxy | is-not-empty) { ["--proxy" $proxy] } else [])
    exit $env.LAST_EXIT_CODE
  }
  if ($on) {
    $'
    [Service]
    Environment="http_proxy=($proxy)"
    Environment="https_proxy=($proxy)"
    Environment="all_proxy=($proxy)"
    ' | str dedent
  } else {
    ""
  } | save --force /run/systemd/system/nix-daemon.service.d/proxy-override.conf
  ^systemctl daemon-reload
  ^systemctl restart nix-daemon
}
