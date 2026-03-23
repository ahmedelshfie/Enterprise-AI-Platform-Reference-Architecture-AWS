#!/usr/bin/env python3
from __future__ import annotations

import argparse
import fnmatch
import re
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import hcl2
import yaml


@dataclass
class ModuleViolation:
    file: str
    module_name: str
    message: str

    def __str__(self) -> str:
        return f"{self.file} :: module '{self.module_name}' :: {self.message}"


@dataclass
class ApprovedRule:
    source: str
    require_version: bool | None = None
    allowed_versions: list[str] | None = None


def load_yaml(path: Path) -> dict[str, Any]:
    with path.open("r", encoding="utf-8") as fh:
        data = yaml.safe_load(fh) or {}
    if not isinstance(data, dict):
        raise ValueError(f"Config file must contain a YAML object: {path}")
    return data


def load_hcl(path: Path) -> dict[str, Any]:
    with path.open("r", encoding="utf-8") as fh:
        return hcl2.load(fh)


def should_ignore(path: Path, ignore_paths: list[str]) -> bool:
    path_str = path.as_posix()
    for ignored in ignore_paths:
        ignored = ignored.rstrip("/")
        if path_str == ignored or path_str.startswith(f"{ignored}/"):
            return True
    return False


def find_tf_files(root: Path, ignore_paths: list[str]) -> list[Path]:
    files: list[Path] = []
    for path in root.rglob("*.tf"):
        rel = path.relative_to(root)
        if any(part in {".terraform", ".git"} for part in rel.parts):
            continue
        if should_ignore(rel, ignore_paths):
            continue
        files.append(path)
    return sorted(files)


def parse_version(version: str) -> tuple[int, ...]:
    base = version.strip().lstrip("=").strip()
    match = re.match(r"^(\d+(?:\.\d+)*)", base)
    if not match:
        raise ValueError(f"Unsupported version format: {version}")
    return tuple(int(part) for part in match.group(1).split("."))


def compare_versions(left: tuple[int, ...], right: tuple[int, ...]) -> int:
    max_len = max(len(left), len(right))
    padded_left = left + (0,) * (max_len - len(left))
    padded_right = right + (0,) * (max_len - len(right))
    if padded_left < padded_right:
        return -1
    if padded_left > padded_right:
        return 1
    return 0


def satisfies_single_constraint(version: str, constraint: str) -> bool:
    version_tuple = parse_version(version)
    constraint = constraint.strip()

    if not constraint:
        return True

    if constraint.startswith("~>"):
        raw = constraint[2:].strip()
        lower = parse_version(raw)
        if len(lower) >= 3:
            upper = lower[:-1] + (lower[-1] + 1,)
        else:
            upper = (lower[0] + 1,)
        return compare_versions(version_tuple, lower) >= 0 and compare_versions(version_tuple, upper) < 0

    for operator in (">=", "<=", ">", "<", "="):
        if constraint.startswith(operator):
            rhs = parse_version(constraint[len(operator):].strip())
            cmp = compare_versions(version_tuple, rhs)
            return {
                ">=": cmp >= 0,
                "<=": cmp <= 0,
                ">": cmp > 0,
                "<": cmp < 0,
                "=": cmp == 0,
            }[operator]

    if constraint.endswith(".x") or constraint.endswith(".*"):
        prefix = tuple(int(part) for part in constraint[:-2].split("."))
        return version_tuple[: len(prefix)] == prefix

    return compare_versions(version_tuple, parse_version(constraint)) == 0


def satisfies_all_constraints(version: str, constraint_expression: str) -> bool:
    parts = [part.strip() for part in constraint_expression.split(",") if part.strip()]
    return all(satisfies_single_constraint(version, part) for part in parts)


def is_local_source(source: str) -> bool:
    return source.startswith("./") or source.startswith("../") or source.startswith("/")


def is_git_source(source: str) -> bool:
    return source.startswith("git::") or "github.com" in source or "?ref=" in source


def is_dynamic(value: str) -> bool:
    return any(token in value for token in ("${", "var.", "local.", "module.", "data."))


def collect_modules(parsed: dict[str, Any]) -> list[tuple[str, dict[str, Any]]]:
    modules = parsed.get("module", [])
    if not isinstance(modules, list):
        return []
    results: list[tuple[str, dict[str, Any]]] = []
    for block in modules:
        if not isinstance(block, dict):
            continue
        for label, body in block.items():
            if isinstance(body, dict):
                results.append((label, body))
    return results


def rule_from_config(item: dict[str, Any]) -> ApprovedRule:
    allowed_versions = item.get("allowed_versions")
    if allowed_versions is not None and not isinstance(allowed_versions, list):
        raise ValueError("allowed_versions must be a list when provided")
    return ApprovedRule(
        source=str(item["source"]),
        require_version=item.get("require_version"),
        allowed_versions=[str(v) for v in (allowed_versions or [])] or None,
    )


def find_matching_rules(source: str, rules: list[ApprovedRule]) -> list[ApprovedRule]:
    return [rule for rule in rules if fnmatch.fnmatch(source, rule.source)]


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate Terraform module sources against approved module catalog.")
    parser.add_argument("--config", default="governance/approved-modules.yaml", help="Path to approved modules YAML file.")
    parser.add_argument("--root", default=".", help="Repository root to scan.")
    args = parser.parse_args()

    root = Path(args.root).resolve()
    config_path = Path(args.config).resolve()

    if not config_path.exists():
        print(f"ERROR: approved modules config not found: {config_path}", file=sys.stderr)
        return 2

    config = load_yaml(config_path)
    ignore_paths = [str(item) for item in config.get("ignore_paths", [])]
    allow_local_modules = bool(config.get("allow_local_modules", True))
    allow_git_modules = bool(config.get("allow_git_modules", False))
    allow_unlisted_sources = bool(config.get("allow_unlisted_sources", False))
    require_version_for_registry_modules = bool(config.get("require_version_for_registry_modules", True))
    require_version_for_git_modules = bool(config.get("require_version_for_git_modules", True))
    deny_unpinned_git_ref = bool(config.get("deny_unpinned_git_ref", True))

    rules = [rule_from_config(item) for item in config.get("approved_modules", [])]
    tf_files = find_tf_files(root, ignore_paths)
    if not tf_files:
        print("No Terraform files found. Nothing to validate.")
        return 0

    violations: list[ModuleViolation] = []
    parse_errors: list[str] = []

    for tf_file in tf_files:
        rel_file = tf_file.relative_to(root)
        try:
            parsed = load_hcl(tf_file)
        except Exception as exc:
            parse_errors.append(f"Failed to parse {rel_file.as_posix()}: {exc}")
            continue

        for module_name, body in collect_modules(parsed):
            source = body.get("source")
            version = body.get("version")

            if not isinstance(source, str):
                violations.append(ModuleViolation(rel_file.as_posix(), module_name, "module source is missing or not a string"))
                continue

            if is_dynamic(source):
                violations.append(ModuleViolation(rel_file.as_posix(), module_name, "dynamic module sources are not allowed"))
                continue

            local_source = is_local_source(source)
            git_source = is_git_source(source)
            registry_source = not local_source and not git_source

            if local_source and not allow_local_modules:
                violations.append(ModuleViolation(rel_file.as_posix(), module_name, f"local module source '{source}' is not allowed"))

            if git_source and not allow_git_modules:
                violations.append(ModuleViolation(rel_file.as_posix(), module_name, f"git module source '{source}' is not allowed"))

            if git_source and deny_unpinned_git_ref and "?ref=" not in source:
                violations.append(ModuleViolation(rel_file.as_posix(), module_name, f"git module source '{source}' must pin a ref using ?ref="))

            if registry_source and require_version_for_registry_modules and not isinstance(version, str):
                violations.append(ModuleViolation(rel_file.as_posix(), module_name, f"registry module '{source}' must pin a version"))

            if git_source and require_version_for_git_modules and not isinstance(version, str):
                violations.append(ModuleViolation(rel_file.as_posix(), module_name, f"git module '{source}' must also declare a version"))

            matching_rules = find_matching_rules(source, rules)
            if not matching_rules and not allow_unlisted_sources:
                violations.append(ModuleViolation(rel_file.as_posix(), module_name, f"module source '{source}' is not in governance/approved-modules.yaml"))
                continue

            for rule in matching_rules:
                effective_require_version = rule.require_version
                if effective_require_version is None:
                    effective_require_version = (registry_source and require_version_for_registry_modules) or (
                        git_source and require_version_for_git_modules
                    )

                if effective_require_version and not isinstance(version, str):
                    violations.append(ModuleViolation(rel_file.as_posix(), module_name, f"module source '{source}' requires a version but none is set"))
                    continue

                if isinstance(version, str) and rule.allowed_versions:
                    if not any(satisfies_all_constraints(version, constraint) for constraint in rule.allowed_versions):
                        allowed = ", ".join(rule.allowed_versions)
                        violations.append(
                            ModuleViolation(
                                rel_file.as_posix(),
                                module_name,
                                f"version '{version}' for source '{source}' does not satisfy approved constraints: {allowed}",
                            )
                        )

    if parse_errors:
        for error in parse_errors:
            print(error, file=sys.stderr)
        return 2

    if violations:
        print("Approved module check failed:\n")
        for violation in violations:
            print(f" - {violation}")
        print(f"\nTotal violations: {len(violations)}")
        return 1

    print(f"Approved module check passed for {len(tf_files)} Terraform files.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
