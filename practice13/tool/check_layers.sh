#!/usr/bin/env bash
set -e

HTTP_VIOLATIONS=$(grep -rl "package:http" lib/ | grep -v -e "core/api" -e "_repository.dart" || true)
UI_VIOLATIONS=$(grep -rl "package:flutter/material" lib/ | grep -e "_model.dart" -e "_repository.dart" -e "core/api" || true)

if [ -n "$HTTP_VIOLATIONS" ]; then
  echo "Layer violation (package:http outside core/api or *_repository.dart):"
  echo "$HTTP_VIOLATIONS"
  exit 1
fi

if [ -n "$UI_VIOLATIONS" ]; then
  echo "Layer violation (package:flutter/material in model/repository/core/api):"
  echo "$UI_VIOLATIONS"
  exit 1
fi
