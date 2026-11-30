#!/usr/bin/env python3
"""Tests for the version comparison in bump_report.py:  python3 scripts/test_bump_report.py"""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bump_report import classify, parse, versions  # noqa: E402


class Classify(unittest.TestCase):
    def check(self, old, new, kind):
        self.assertEqual(classify(old, new), kind, f"{old} -> {new}")

    def test_minor_and_patch(self):
        self.check("4.10.2", "4.10.3", "minor/patch")
        self.check("2.17.5", "2.18.0", "minor/patch")
        self.check("1.2", "1.3", "minor/patch")

    def test_major(self):
        self.check("1.9.0", "2.0.0", "major")
        self.check("v1.31.4", "v2.0.0", "major")

    def test_v_prefix(self):
        self.check("v3.247.0", "v3.248.1", "minor/patch")
        self.check("v1.2.3", "1.2.4", "minor/patch")

    def test_suffixes(self):
        self.check("24.21.0-bookworm-slim", "24.22.3-bookworm-slim", "minor/patch")
        self.check("3.19.1-alpine", "4.0.0-alpine", "major")
        self.check("1.2.2-BETA", "1.2.3-BETA", "minor/patch")
        self.check("20.0-20261015", "20.0-20261101", "minor/patch")
        self.check("3.19-alpine", "3.19-bookworm", "unknown")  # tag style changed

    def test_zero_x(self):
        self.check("0.54.0", "0.55.0", "major")
        self.check("0.80.0", "0.80.1", "minor/patch")
        self.check("0.9.5", "1.0.0", "major")

    def test_unknown(self):
        self.check("2026.10.09", "2026.11.02", "unknown")  # dates
        self.check("2026.1126.202147", "2026.1128.25912", "unknown")
        self.check("RELEASE.2025-09-07T16-13-09Z", "RELEASE.2025-10-15T17-29-55Z", "unknown")
        self.check("ea4f9091ca723347e798abdf3c3019154d385bf8",
                   "66294005d715611729e574ad5de4227cc3703935", "unknown")  # hashes
        self.check("sha-1a2b3c4", "sha-5d6e7f8", "unknown")
        self.check("latest", "1.0.0", "unknown")
        self.check("1.2.3", "1.2.3.4", "unknown")

    def test_downgrade(self):
        self.check("1.2.3", "1.2.2", "downgrade")
        self.check("v2.0.0", "v1.9.9", "downgrade")
        self.check("0.55.0", "0.54.0", "downgrade")
        self.check("20.0-20261101", "20.0-20261015", "downgrade")

    def test_parse(self):
        self.assertEqual(parse("v1.2.3-alpine"), ((1, 2, 3), "-alpine"))
        self.assertIsNone(parse("latest"))
        self.assertIsNone(parse("2026.10.09"))


class Versions(unittest.TestCase):
    def test_repeated_image(self):
        df = "FROM debian:bookworm-slim AS build\nFROM node:24\nFROM debian:trixie-slim\n"
        self.assertEqual(versions("docker/x/Dockerfile", df), {
            "Dockerfile FROM debian": "bookworm-slim",
            "Dockerfile FROM node": "24",
            "Dockerfile FROM debian #2": "trixie-slim"})

    def test_compose_repeated_image(self):
        yml = "services:\n  a: {image: postgres:16}\n  b: {image: 'postgres:17'}\n"
        self.assertEqual(versions("Apps/x/docker-compose.yml", yml), {
            "compose image postgres": "16", "compose image postgres #2": "17"})


if __name__ == "__main__":
    unittest.main(verbosity=2)
