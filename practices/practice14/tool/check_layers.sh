#!/usr/bin/env bash

violations=$(
  grep -rlF 'package:http' lib/ | grep -vE '^lib/core/api/|_repository\.dart$'
  grep -rlF 'package:flutter/material' lib/ | grep -E '^lib/core/api/|_(model|repository)\.dart$'
)

if [[ -n "$violations" ]]; then
  printf '%s\n' "$violations"
  exit 1
fi
