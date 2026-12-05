#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Select checked-in module sources in a disposable CI checkout."""

import re
import subprocess
from pathlib import Path

SOURCES = re.compile(
    r'^(?P<indent>[ \t]*)source[ \t]*=[ \t]*'
    r'"git::ssh://git@github\.com/hanyouqing/terraform-aws-modules\.git//[^"\n]+"\n'
    r'(?P=indent)# source = "(?P<local>\.\.?/[^"\n]+)"$',
    re.MULTILINE,
)


def main() -> None:
    tracked = subprocess.check_output(
        ["git", "ls-files", "-z", "--", "*.tf"], text=True
    )
    for filename in tracked.split("\0"):
        if not filename:
            continue

        path = Path(filename)
        original = path.read_text(encoding="utf-8")
        updated = SOURCES.sub(r'\g<indent>source = "\g<local>"', original)
        if updated != original:
            path.write_text(updated, encoding="utf-8")


if __name__ == "__main__":
    main()
