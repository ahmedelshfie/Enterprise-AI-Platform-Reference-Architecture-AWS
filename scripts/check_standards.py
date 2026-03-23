#!/usr/bin/env python3
from __future__ import annotations

import argparse
import re
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Iterable

import hcl2
import yaml


DEFAULT_TAG_REFERENCE_HINTS = [
    "var.tags",
    "var.common_tags",
    "local.tags",
    "local.common_tags",
    "module.tags",
]

ACCOUNT_KEYS = {
    "account_id",
    "aws_account_id",
    "target_account_id",
    "management_account_id",
    "audit_account_id",
    "log_archive_account_id",
    "account_ids",
    "allowed_account_ids",
}

REGION_KEYS = {"region", "aws_region", "primary_region", "dr_region"}


@dataclass
class Violation:
    file: str
    rule: str
    message: str

    def __str__(self) -> str:
        return f"[{self.rule}] {self.file}: {self.message}"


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


def normalize_to_list(value: Any) -> list[Any]:
    if value is None:
        return []
    if isinstance(value, list):
        return value
    return [value]


def is_dynamic_string(value: str) -> bool:
    dynamic_markers = ("${", "var.", "local.", "module.", "each.", "count.", "data.")
    return any(marker in value for marker in dynamic_markers)


def as_string_list(value: Any) -> list[str]:
    if isinstance(value, str):
        return [value]
    if isinstance(value, list):
        return [item for item in value if isinstance(item, str)]
    return []


def matches_identifier(name: str, pattern: str) -> bool:
    return bool(re.fullmatch(pattern, name))


def collect_labels(blocks: list[dict[str, Any]], block_kind: str) -> Iterable[tuple[str, dict[str, Any]]]:
    for block in blocks:
        if not isinstance(block, dict):
            continue
        if block_kind in {"module", "variable", "output", "locals"}:
            for label, body in block.items():
                if isinstance(body, dict):
                    yield label, body
        elif block_kind in {"resource", "data"}:
            for block_type, named_blocks in block.items():
                if not isinstance(named_blocks, dict):
                    continue
                for label, body in named_blocks.items():
                    if isinstance(body, dict):
                        yield f"{block_type}.{label}", body
        elif block_kind == "provider":
            for provider_name, body in block.items():
                if isinstance(body, dict):
                    yield provider_name, body


def detect_tag_presence(block: dict[str, Any], hints: list[str]) -> tuple[bool, list[str]]:
    missing: list[str] = []
    tags_value = None

    if "tags" in block:
        tags_value = block.get("tags")
    elif "default_tags" in block:
        default_tags = block.get("default_tags")
        if isinstance(default_tags, dict) and isinstance(default_tags.get("tags"), dict):
            tags_value = default_tags.get("tags")
        else:
            tags_value = default_tags
    elif "common_tags" in block:
        tags_value = block.get("common_tags")

    if tags_value is None:
        return False, missing

    if isinstance(tags_value, dict):
        present = set(tags_value.keys())
        return True, sorted(present)

    if isinstance(tags_value, str):
        if any(hint in tags_value for hint in hints):
            return True, ["<dynamic-reference>"]
        return True, []

    return True, []


def flatten_named_values(obj: Any, interesting_keys: set[str], path: str = "") -> Iterable[tuple[str, Any]]:
    if isinstance(obj, dict):
        for key, value in obj.items():
            next_path = f"{path}.{key}" if path else key
            if key in interesting_keys:
                yield next_path, value
            yield from flatten_named_values(value, interesting_keys, next_path)
    elif isinstance(obj, list):
        for idx, item in enumerate(obj):
            yield from flatten_named_values(item, interesting_keys, f"{path}[{idx}]")


def check_required_tags(
    parsed: dict[str, Any],
    rel_file: Path,
    required_tags: list[str],
    tag_reference_hints: list[str],
    enforce_presence: bool,
) -> list[Violation]:
    violations: list[Violation] = []
    if not required_tags:
        return violations

    for block_kind in ("resource", "module"):
        blocks = normalize_to_list(parsed.get(block_kind))
        for label, body in collect_labels(blocks, block_kind):
            has_tags, present_keys = detect_tag_presence(body, tag_reference_hints)
            if not has_tags:
                if enforce_presence:
                    violations.append(
                        Violation(
                            rel_file.as_posix(),
                            "tags-presence",
                            f"{block_kind} '{label}' does not expose tags/default_tags/common_tags.",
                        )
                    )
                continue

            if "<dynamic-reference>" in present_keys:
                continue

            missing_tags = [tag for tag in required_tags if tag not in present_keys]
            if missing_tags:
                violations.append(
                    Violation(
                        rel_file.as_posix(),
                        "required-tags",
                        f"{block_kind} '{label}' is missing required tags: {', '.join(missing_tags)}.",
                    )
                )
    return violations


def check_identifier_names(parsed: dict[str, Any], rel_file: Path, identifier_regex: str) -> list[Violation]:
    violations: list[Violation] = []
    for block_kind in ("module", "variable", "output", "resource", "data"):
        blocks = normalize_to_list(parsed.get(block_kind))
        for label, _ in collect_labels(blocks, block_kind):
            logical_name = label.split(".")[-1]
            if not matches_identifier(logical_name, identifier_regex):
                violations.append(
                    Violation(
                        rel_file.as_posix(),
                        "identifier-regex",
                        f"{block_kind} '{label}' does not match identifier_regex '{identifier_regex}'.",
                    )
                )
    return violations


def check_allowed_regions(parsed: dict[str, Any], rel_file: Path, allowed_regions: list[str]) -> list[Violation]:
    violations: list[Violation] = []
    if not allowed_regions:
        return violations
    allowed = set(allowed_regions)
    for path, value in flatten_named_values(parsed, REGION_KEYS):
        for entry in as_string_list(value):
            if is_dynamic_string(entry):
                continue
            if entry not in allowed:
                violations.append(
                    Violation(
                        rel_file.as_posix(),
                        "allowed-regions",
                        f"Value '{entry}' at '{path}' is not in allowed_regions: {', '.join(allowed_regions)}.",
                    )
                )
    return violations


def looks_like_account_id(value: str) -> bool:
    return bool(re.fullmatch(r"\d{12}", value))


def check_allowed_accounts(parsed: dict[str, Any], rel_file: Path, allowed_accounts: list[str]) -> list[Violation]:
    violations: list[Violation] = []
    if not allowed_accounts:
        return violations
    allowed = set(allowed_accounts)
    for path, value in flatten_named_values(parsed, ACCOUNT_KEYS):
        for entry in as_string_list(value):
            if is_dynamic_string(entry):
                continue
            if looks_like_account_id(entry) and entry not in allowed:
                violations.append(
                    Violation(
                        rel_file.as_posix(),
                        "allowed-accounts",
                        f"Account '{entry}' at '{path}' is not in allowed_accounts.",
                    )
                )
    return violations


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate Terraform source against CCoE standards.")
    parser.add_argument("--config", default="governance/standards.yaml", help="Path to standards YAML file.")
    parser.add_argument("--root", default=".", help="Repository root to scan.")
    args = parser.parse_args()

    root = Path(args.root).resolve()
    config_path = Path(args.config).resolve()

    if not config_path.exists():
        print(f"ERROR: standards config not found: {config_path}", file=sys.stderr)
        return 2

    config = load_yaml(config_path)
    required_tags = [str(tag) for tag in config.get("required_tags", [])]
    allowed_regions = [str(region) for region in config.get("allowed_regions", [])]
    allowed_accounts = [str(acct) for acct in config.get("allowed_accounts", [])]
    identifier_regex = str(config.get("identifier_regex", r"^[a-z0-9_-]+$"))
    ignore_paths = [str(item) for item in config.get("ignore_paths", [])]
    tag_reference_hints = [str(item) for item in config.get("tag_reference_hints", DEFAULT_TAG_REFERENCE_HINTS)]
    enforce_tag_presence = bool(config.get("enforce_tag_presence", False))

    tf_files = find_tf_files(root, ignore_paths)
    if not tf_files:
        print("No Terraform files found. Nothing to validate.")
        return 0

    violations: list[Violation] = []
    parse_errors: list[str] = []

    for tf_file in tf_files:
        rel_file = tf_file.relative_to(root)
        try:
            parsed = load_hcl(tf_file)
        except Exception as exc:  # pragma: no cover - defensive parsing path
            parse_errors.append(f"Failed to parse {rel_file.as_posix()}: {exc}")
            continue

        violations.extend(check_identifier_names(parsed, rel_file, identifier_regex))
        violations.extend(check_required_tags(parsed, rel_file, required_tags, tag_reference_hints, enforce_tag_presence))
        violations.extend(check_allowed_regions(parsed, rel_file, allowed_regions))
        violations.extend(check_allowed_accounts(parsed, rel_file, allowed_accounts))

    if parse_errors:
        for error in parse_errors:
            print(error, file=sys.stderr)
        return 2

    if violations:
        print("CCoE standards check failed:\n")
        for violation in violations:
            print(f" - {violation}")
        print(f"\nTotal violations: {len(violations)}")
        return 1

    print(f"CCoE standards check passed for {len(tf_files)} Terraform files.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
