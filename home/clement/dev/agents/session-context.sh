#!/usr/bin/env bash

echo "== Host (hostname)"
hostname

if jj root &>/dev/null; then
    jj workspace update-stale &>/dev/null

    echo "== Recent changes (jj log -r 'ancestors(@, 10)')"
    jj log -r 'ancestors(@, 10)' --no-pager

    echo "== Current changes (jj diff --stat)"
    jj diff --stat --no-pager
fi
