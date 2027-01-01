"""Keeps the names of writing tools out of a pull request.

Usage: pr_text.py OWNER/REPO NUMBER   (needs `gh` with GH_TOKEN)

First takes signature lines off the end of the description, then fails if a
name is left in the description, the title, the branch, a commit or a file.
"""

import json
import re
import subprocess
import sys

# The only files that may hold the names: they are the check itself.
OWN_FILES = {"tool/pr_text.py", "tool/pr_text_test.py"}

# "cursor" and "gemini" alone are ordinary words, so only what signs is listed.
NAMES = re.compile(
    r"claude|anthropic|chatgpt|openai|copilot|\bcodex\b|gemini[- ](?:cli|code)|cursoragent"
    r"|co-authored-by:|generated (?:by|with) \[",
    re.IGNORECASE,
)

SIGNATURE = re.compile(
    r"^[^A-Za-z0-9]*(?:generated (?:by|with) \[[^\]]+\]\(https?://[^)\s]+\)"
    r"|co-authored-by:.*"
    r"|https?://(?:www\.)?claude\.ai/\S*)[^A-Za-z0-9]*$",
    re.IGNORECASE,
)
RULE = re.compile(r"^\s*-{3,}\s*$")


def clean(body):
    """The description without the signature lines at its end."""
    lines = body.replace("\r\n", "\n").split("\n")
    end = len(lines)
    signed = False
    while end:
        line = lines[end - 1]
        if SIGNATURE.match(line):
            signed = True
        elif line.strip() and not (signed and RULE.match(line)):
            break
        end -= 1
    return "\n".join(lines[:end]) + "\n" if signed else body


def faults(texts):
    """One line for each (place, text) that holds a name."""
    return [f'{place}: "{m[0]}"' for place, text in texts if (m := NAMES.search(text or ""))]


def gh(*args, data=None):
    done = subprocess.run(
        ["gh", "api", *args], input=data, capture_output=True, text=True, check=False
    )
    if done.returncode:
        raise SystemExit(f"gh api {args[0]} failed: {done.stderr.strip()}")
    return json.loads(done.stdout)


def file_texts():
    listed = subprocess.run(["git", "ls-files", "-z"], capture_output=True, check=True).stdout
    for name in filter(None, listed.decode().split("\0")):
        yield f"the name of {name}", "" if name in OWN_FILES else name
        if name in OWN_FILES:
            continue
        with open(name, "rb") as file:
            data = file.read()
        if b"\0" not in data:
            yield name, data.decode("utf-8", "replace")


def main(repo, number):
    path = f"repos/{repo}/pulls/{int(number)}"
    # The text as it is now, and not the event's copy, so a later edit is kept.
    pull = gh(path)
    body = pull["body"] or ""
    cleaned = clean(body)
    if cleaned != body:
        # A fork's token may not write: then the check below names the line.
        if pull["head"]["repo"] and pull["head"]["repo"]["full_name"] == repo:
            gh("-X", "PATCH", path, "--input", "-", data=json.dumps({"body": cleaned}))
            body = cleaned
            print("Took a signature line off the description.")
    texts = [("the description", body), ("the title", pull["title"]), ("the branch", pull["head"]["ref"])]
    for page in gh(f"{path}/commits?per_page=100", "--paginate", "--slurp"):
        for item in page:
            commit = item["commit"]
            people = " ".join(
                commit[who][key] or "" for who in ("author", "committer") for key in ("name", "email")
            )
            texts.append((f"commit {item['sha']}", f"{commit['message']}\n{people}"))
    texts.extend(file_texts())
    found = faults(texts)
    for fault in found:
        print(f"::error::A tool's name is in {fault}")
    print(f"Checked {len(texts)} texts, {len(found)} with a name.")
    return 1 if found else 0


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    sys.exit(main(sys.argv[1], sys.argv[2]))
