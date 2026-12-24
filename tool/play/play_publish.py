#!/usr/bin/env python3
"""Google Play Developer API client used by .github/workflows/play-publish.yml.

  check                     Lists the tracks; changes nothing.
  release --aab --track --status --notes
                            Uploads the bundle and assigns it to a track.

Needs PLAY_ACCESS_TOKEN (scope: androidpublisher). Standard library only.
"""
import argparse
import hashlib
import json
import os
import sys
import urllib.error
import urllib.request

PACKAGE = "com.yerdema.globsi"
HOST = "https://androidpublisher.googleapis.com"
APP = f"/androidpublisher/v3/applications/{PACKAGE}"
# Production is left out on purpose: that release is made in Play Console.
TRACKS = ("internal", "alpha")
MAX_NOTE = 500


def call(method, path, body=None, data=None, content_type="application/json"):
    if body is not None:
        data = json.dumps(body).encode()
    request = urllib.request.Request(HOST + path, data=data, method=method)
    request.add_header("Authorization", "Bearer " + os.environ["PLAY_ACCESS_TOKEN"])
    if data is not None:
        request.add_header("Content-Type", content_type)
    try:
        with urllib.request.urlopen(request, timeout=600) as response:
            text = response.read()
    except urllib.error.HTTPError as error:
        sys.exit(f"{method} {path}: HTTP {error.code}\n{error.read().decode()}")
    return json.loads(text) if text else {}


def print_tracks(edit):
    for track in call("GET", f"{APP}/edits/{edit}/tracks").get("tracks", []):
        print(track["track"])
        for release in track.get("releases", []):
            codes = ",".join(release.get("versionCodes", [])) or "-"
            print(f"  {release.get('name', '-')} [{codes}] {release['status']}")


def read_notes(path):
    """Reads {"tr-TR": "...", "en-US": "..."}."""
    with open(path, encoding="utf-8") as file:
        notes = json.load(file)
    for language, text in notes.items():
        if len(text) > MAX_NOTE:
            sys.exit(f"{language} release note is longer than {MAX_NOTE} characters")
    return [{"language": key, "text": text} for key, text in notes.items()]


def release(edit, args):
    with open(args.aab, "rb") as file:
        data = file.read()
    digest = hashlib.sha256(data).hexdigest()
    # Play refuses the same version code twice, so publishing a draft reuses
    # the bundle that was uploaded with it.
    uploaded = call("GET", f"{APP}/edits/{edit}/bundles").get("bundles", [])
    bundle = next((b for b in uploaded if b["sha256"] == digest), None)
    if bundle is None:
        bundle = call(
            "POST",
            f"/upload{APP}/edits/{edit}/bundles?uploadType=media",
            data=data,
            content_type="application/octet-stream",
        )
    code = str(bundle["versionCode"])
    print(f"Version code {code}, sha256 {digest}")
    call(
        "PUT",
        f"{APP}/edits/{edit}/tracks/{args.track}",
        body={
            "track": args.track,
            "releases": [
                {
                    "versionCodes": [code],
                    "status": args.status,
                    "releaseNotes": read_notes(args.notes),
                }
            ],
        },
    )
    # Fails instead of cancelling a review that is already running.
    call(
        "POST",
        f"{APP}/edits/{edit}:commit?changesInReviewBehavior=ERROR_IF_IN_REVIEW",
    )
    print(f"Committed to {args.track} as {args.status}")


def main():
    parser = argparse.ArgumentParser()
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("check")
    upload = commands.add_parser("release")
    upload.add_argument("--aab", required=True)
    upload.add_argument("--track", choices=TRACKS, required=True)
    upload.add_argument("--status", choices=("draft", "completed"), required=True)
    upload.add_argument("--notes", required=True)
    args = parser.parse_args()

    edit = call("POST", f"{APP}/edits", body={})["id"]
    if args.command == "check":
        print_tracks(edit)
        call("DELETE", f"{APP}/edits/{edit}")
        print("Connection works; nothing was changed.")
    else:
        release(edit, args)


if __name__ == "__main__":
    main()
