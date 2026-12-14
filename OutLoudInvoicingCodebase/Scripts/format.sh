#!/bin/sh
# Rewrites Swift sources in the house style checked by Scripts/lint.sh.
set -eu
cd "$(dirname "$0")/.."
xcrun swift-format format --in-place --recursive --configuration .swift-format \
    OutLoud OutLoudUITests Packages/*/Sources Packages/*/Tests Packages/*/Package.swift
