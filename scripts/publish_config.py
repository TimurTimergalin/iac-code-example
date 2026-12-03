#!/usr/bin/env python3
"""Copy the desired state into the config repo and set the image tag."""

import pathlib
import shutil
import sys


def copy_tree(src: pathlib.Path, dest: pathlib.Path) -> None:
    if dest.exists():
        shutil.rmtree(dest)
    shutil.copytree(
        src,
        dest,
        ignore=shutil.ignore_patterns(
            ".terraform",
            "*.tfstate",
            "*.tfstate.*",
            "*.tfvars",
            "yc-sa-key.json",
            "backend_override.tf",
            "crash.log",
        ),
    )


def set_image(values: pathlib.Path, repository: str, tag: str) -> None:
    lines = []
    for line in values.read_text().splitlines():
        if line.startswith("  repository:"):
            lines.append(f"  repository: {repository}")
        elif line.startswith("  tag:"):
            lines.append(f"  tag: {tag}")
        else:
            lines.append(line)
    values.write_text("\n".join(lines) + "\n")


def main() -> None:
    if len(sys.argv) != 4:
        raise SystemExit("usage: publish_config.py DEST IMAGE_REPOSITORY IMAGE_TAG")
    root = pathlib.Path(__file__).resolve().parents[1]
    dest = pathlib.Path(sys.argv[1])
    repository, tag = sys.argv[2], sys.argv[3]
    for name in ("infra", "charts", "gitops"):
        copy_tree(root / name, dest / name)
    set_image(dest / "charts" / "web" / "values.yaml", repository, tag)


if __name__ == "__main__":
    main()
