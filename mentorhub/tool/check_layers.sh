#!/usr/bin/env bash
set -e

VIOLATIONS=""

if grep -rn "features/" lib/core/ 2>/dev/null; then
  VIOLATIONS="${VIOLATIONS}core imports features\n"
fi

if grep -rnE "(data/|presentation/|package:flutter/material\.dart)" lib/features/*/domain/ 2>/dev/null; then
  VIOLATIONS="${VIOLATIONS}domain imports outer layer or material\n"
fi

if grep -rn "presentation/" lib/features/*/data/ 2>/dev/null; then
  VIOLATIONS="${VIOLATIONS}data imports presentation\n"
fi

if [ -n "$VIOLATIONS" ]; then
  printf "%b" "$VIOLATIONS"
  exit 1
fi