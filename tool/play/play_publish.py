#!/usr/bin/env python3
"""Google Play Developer API client used by .github/workflows/play-publish.yml.

  check [--package]         Lists the tracks of one app, or of every app;
                            changes nothing.
  release --package --aab --track --status --notes
                            Uploads the bundle and assigns it to a track.
                            With --listing the store listing goes in the
                            same review.
  listing --package --listing [--dry-run]
                            Sends only the store listing.

Needs PLAY_ACCESS_TOKEN (scope: androidpublisher). Standard library only.
"""
import argparse
import hashlib
import json
import os
import pathlib
import re
import sys
import urllib.error
import urllib.request

# The apps the service account has access to in Play Console.
PACKAGES = (
    "com.yerdema.globsi",
    "com.yerdema.dijitaldunyam",
    "com.yerdema.kabaca",
    "com.yerdema.siyer",
    "com.exparter.app",
    "com.hamamcan",
)
HOST = "https://androidpublisher.googleapis.com"
# Production is left out on purpose: that release is made in Play Console.
TRACKS = ("internal", "alpha")
MAX_NOTE = 500
LISTING_LANGUAGES = {"tr": "tr-TR", "en": "en-US"}
# The order of the code blocks in listing_*.md, with Google Play's limits.
LISTING_TEXTS = (("title", 30), ("shortDescription", 80), ("fullDescription", 4000))
FEATURE_GRAPHICS = {"tr": "feature-graphic.png", "en": "feature-graphic-en.png"}


class PlayError(Exception):
    """An answer from Google Play that is not a success."""


def app_path(package):
    return f"/androidpublisher/v3/applications/{package}"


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
        raise PlayError(
            f"{method} {path}: HTTP {error.code}\n{error.read().decode()}"
        ) from error
    return json.loads(text) if text else {}


def check(package):
    app = app_path(package)
    edit = call("POST", f"{app}/edits", body={})["id"]
    print(package)
    for track in call("GET", f"{app}/edits/{edit}/tracks").get("tracks", []):
        print(f"  {track['track']}")
        for release in track.get("releases", []):
            codes = ",".join(release.get("versionCodes", [])) or "-"
            print(f"    {release.get('name', '-')} [{codes}] {release['status']}")
    call("DELETE", f"{app}/edits/{edit}")


def read_notes(path):
    """Reads {"tr-TR": "...", "en-US": "..."}."""
    with open(path, encoding="utf-8") as file:
        notes = json.load(file)
    for language, text in notes.items():
        if len(text) > MAX_NOTE:
            sys.exit(f"{language} release note is longer than {MAX_NOTE} characters")
    return [{"language": key, "text": text} for key, text in notes.items()]


def read_listing(folder):
    """Reads docs/store: texts and images per Google Play language."""
    folder = pathlib.Path(folder)
    listing = {}
    for short, language in LISTING_LANGUAGES.items():
        source = (folder / f"listing_{short}.md").read_text(encoding="utf-8")
        blocks = re.findall(r"^```\n(.*?)\n```$", source, re.S | re.M)
        if len(blocks) != len(LISTING_TEXTS):
            sys.exit(f"listing_{short}.md must have {len(LISTING_TEXTS)} code blocks")
        texts = {}
        for (field, limit), text in zip(LISTING_TEXTS, blocks):
            if len(text) > limit:
                sys.exit(f"{language} {field} is longer than {limit} characters")
            texts[field] = text
        phone = sorted((folder / "screenshots" / short).glob("*.png"))
        tablet = sorted((folder / "screenshots-tablet" / short).glob("*.png"))
        images = {
            "phoneScreenshots": phone,
            "sevenInchScreenshots": tablet,
            "tenInchScreenshots": tablet,
            "featureGraphic": [folder / FEATURE_GRAPHICS[short]],
            "icon": [folder / "icon-512.png"],
        }
        for kind, files in images.items():
            if not files or len(files) > 8:
                sys.exit(f"{language} {kind}: {len(files)} images, expected 1 to 8")
        listing[language] = (texts, images)
    return listing


def put_listing(edit_path, listing, dry_run=False):
    """Writes what differs from Google Play into the edit; returns if any did."""
    current = {
        item["language"]: item
        for item in call("GET", f"{edit_path}/listings").get("listings", [])
    }
    print("Listing languages on Google Play: " + ", ".join(sorted(current)))
    changed = False
    for language, (texts, images) in listing.items():
        path = f"{edit_path}/listings/{language}"
        old = current.get(language, {})
        fields = [key for key, text in texts.items() if old.get(key) != text]
        print(f"  {language} texts: {', '.join(fields) or 'same'}")
        if fields:
            changed = True
            if not dry_run:
                # PUT replaces the whole listing, so the video is passed along.
                body = {"language": language, "video": old.get("video", ""), **texts}
                call("PUT", path, body=body)
        for kind, files in images.items():
            data = [file.read_bytes() for file in files]
            online = []
            if language in current:
                online = call("GET", f"{path}/{kind}").get("images", [])
            same = [image["sha256"] for image in online] == [
                hashlib.sha256(image).hexdigest() for image in data
            ]
            status = "same" if same else f"{len(online)} -> {len(data)}"
            print(f"  {language} {kind}: {status}")
            if same:
                continue
            changed = True
            if dry_run:
                continue
            if online:
                call("DELETE", f"{path}/{kind}")
            for image in data:
                call(
                    "POST",
                    f"/upload{path}/{kind}?uploadType=media",
                    data=image,
                    content_type="image/png",
                )
    return changed


def commit(edit_path, cancel_review):
    # Unless asked, fails instead of cancelling a review that is running.
    behavior = "CANCEL_IN_REVIEW_AND_SUBMIT" if cancel_review else "ERROR_IF_IN_REVIEW"
    call("POST", f"{edit_path}:commit?changesInReviewBehavior={behavior}")


def send_listing(args):
    listing = read_listing(args.listing)
    app = app_path(args.package)
    edit = call("POST", f"{app}/edits", body={})["id"]
    changed = put_listing(f"{app}/edits/{edit}", listing, args.dry_run)
    if args.dry_run or not changed:
        call("DELETE", f"{app}/edits/{edit}")
        print("Nothing was changed.")
        return
    commit(f"{app}/edits/{edit}", args.cancel_review)
    print("Store listing committed")


def release(args):
    listing = read_listing(args.listing) if args.listing else None
    app = app_path(args.package)
    edit = call("POST", f"{app}/edits", body={})["id"]
    with open(args.aab, "rb") as file:
        data = file.read()
    digest = hashlib.sha256(data).hexdigest()
    # Play refuses the same version code twice, so publishing a draft reuses
    # the bundle that was uploaded with it.
    uploaded = call("GET", f"{app}/edits/{edit}/bundles").get("bundles", [])
    bundle = next((b for b in uploaded if b["sha256"] == digest), None)
    if bundle is None:
        bundle = call(
            "POST",
            f"/upload{app}/edits/{edit}/bundles?uploadType=media",
            data=data,
            content_type="application/octet-stream",
        )
    code = str(bundle["versionCode"])
    print(f"Version code {code}, sha256 {digest}")
    call(
        "PUT",
        f"{app}/edits/{edit}/tracks/{args.track}",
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
    if listing:
        put_listing(f"{app}/edits/{edit}", listing)
    commit(f"{app}/edits/{edit}", args.cancel_review)
    print(f"Committed to {args.track} as {args.status}")


def main():
    parser = argparse.ArgumentParser()
    commands = parser.add_subparsers(dest="command", required=True)
    checker = commands.add_parser("check")
    checker.add_argument("--package", choices=PACKAGES)
    upload = commands.add_parser("release")
    upload.add_argument("--package", choices=PACKAGES, required=True)
    upload.add_argument("--aab", required=True)
    upload.add_argument("--track", choices=TRACKS, required=True)
    upload.add_argument("--status", choices=("draft", "completed"), required=True)
    upload.add_argument("--notes", required=True)
    upload.add_argument("--listing", help="folder laid out like docs/store")
    upload.add_argument("--cancel-review", action="store_true")
    store = commands.add_parser("listing")
    store.add_argument("--package", choices=PACKAGES, required=True)
    store.add_argument("--listing", required=True)
    store.add_argument("--dry-run", action="store_true")
    store.add_argument("--cancel-review", action="store_true")
    args = parser.parse_args()

    if args.command != "check":
        try:
            release(args) if args.command == "release" else send_listing(args)
        except PlayError as error:
            sys.exit(str(error))
        return

    failed = []
    for package in [args.package] if args.package else PACKAGES:
        try:
            check(package)
        except PlayError as error:
            print(error)
            failed.append(package)
    if failed:
        sys.exit("No access: " + ", ".join(failed))
    print("Connection works; nothing was changed.")


if __name__ == "__main__":
    main()
