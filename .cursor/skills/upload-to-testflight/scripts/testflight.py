#!/usr/bin/env python3
"""Builds EgyAkin for iOS and sends it to TestFlight.

    testflight.py plan  [--new-version | --version X.Y.Z]   read only
    testflight.py build [--new-version | --version X.Y.Z]   build, sign, validate
    testflight.py upload                                    send, wait, check testers
    testflight.py check                                     wait and check only

Needs only the Python and openssl that come with macOS.
"""
import argparse
import base64
import json
import os
import plistlib
import re
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import zipfile
from pathlib import Path

APP_ID = "6738606085"
BUNDLE_ID = "com.incodeco.EgyAkin"
TEAM_ID = "6APNQLFHF7"
GROUP = "EgyAkin Testers"
API = "https://api.appstoreconnect.apple.com"

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "pubspec.yaml").exists())
PLIST = ROOT / "ios/Runner/Info.plist"
ENDPOINTS = ROOT / "lib/app/constants/api_end_point.dart"
IPA_DIR = ROOT / "build/ios/ipa"
WORK = ROOT / "build/testflight"
STATE = WORK / "state.json"
KEYS = Path.home() / "keys"

# A version in one of these states still takes builds. Any other state, such as
# approved or live, closes it for good.
OPEN_STATES = {
    "PREPARE_FOR_SUBMISSION", "READY_FOR_REVIEW", "WAITING_FOR_REVIEW", "IN_REVIEW",
    "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED", "INVALID_BINARY",
}
MIN_FREE_GB = 5
WAIT_MINUTES = 60
# An older build may miss what was changed since.
MAX_AGE_HOURS = 6


def stop(message):
    sys.exit("STOPPED: " + message)


def say(message):
    print(message, flush=True)


# -- App Store Connect -------------------------------------------------------

def credentials():
    path = KEYS / "egyakin-asc.json"
    if not path.exists():
        stop(f"{path} is missing. It needs key_id and issuer_id.")
    data = json.loads(path.read_text())
    key = KEYS / f"AuthKey_{data['key_id']}.p8"
    if not key.exists():
        stop(f"{key} is missing.")
    return data["key_id"], data["issuer_id"], key


def token():
    key_id, issuer, key = credentials()

    def b64(raw):
        return base64.urlsafe_b64encode(raw).rstrip(b"=")

    now = int(time.time())
    head = {"alg": "ES256", "kid": key_id, "typ": "JWT"}
    body = {"iss": issuer, "iat": now, "exp": now + 600, "aud": "appstoreconnect-v1"}
    text = b64(json.dumps(head).encode()) + b"." + b64(json.dumps(body).encode())
    der = subprocess.run(
        ["openssl", "dgst", "-sha256", "-sign", str(key)],
        input=text, capture_output=True, check=True,
    ).stdout
    # openssl answers in DER; a JWT wants the two numbers in 32 bytes each.
    raw, at = b"", 2
    for _ in range(2):
        size = der[at + 1]
        raw += int.from_bytes(der[at + 2:at + 2 + size], "big").to_bytes(32, "big")
        at += 2 + size
    return (text + b"." + b64(raw)).decode()


def call(path, params=None, method="GET", body=None):
    url = API + path + ("?" + urllib.parse.urlencode(params) if params else "")
    request = urllib.request.Request(
        url, method=method, data=json.dumps(body).encode() if body else None,
        headers={"Authorization": "Bearer " + token(), "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(request, timeout=40) as answer:
            text = answer.read()
            return json.loads(text) if text else {}
    except urllib.error.HTTPError as error:
        stop(f"App Store Connect answered {error.code} to {method} {path}: "
             f"{error.read().decode(errors='replace')[:600]}")


def versions_on_testflight():
    """{version: highest build number}, with uploads still being processed."""
    found = {}

    def add(version, build):
        if not re.fullmatch(r"\d+(\.\d+){0,2}", version or ""):
            return
        number = int(build) if (build or "").isdigit() else None
        if number is None:
            stop(f"Build {version} ({build}) has no plain number. Choose the next one by hand.")
        found[version] = max(found.get(version, 0), number)

    params = {
        "filter[app]": APP_ID, "filter[preReleaseVersion.platform]": "IOS",
        "sort": "-uploadedDate", "limit": 200, "include": "preReleaseVersion",
    }
    builds = call("/v1/builds", params)
    names = {x["id"]: x["attributes"]["version"] for x in builds.get("included", [])}
    for build in builds["data"]:
        version = (build["relationships"]["preReleaseVersion"].get("data") or {}).get("id")
        add(names.get(version), build["attributes"]["version"])
    for sent in call(f"/v1/apps/{APP_ID}/buildUploads", {"limit": 50})["data"]:
        at = sent["attributes"]
        # Validating leaves an entry that waits for a file; its number is free.
        waiting = (at.get("state") or {}).get("state") == "AWAITING_UPLOAD"
        if at.get("platform") == "IOS" and not waiting:
            add(at.get("cfBundleShortVersionString"), at.get("cfBundleVersion"))
    return found


def store_states():
    data = call(f"/v1/apps/{APP_ID}/appStoreVersions",
                {"filter[platform]": "IOS", "limit": 200})["data"]
    return {x["attributes"]["versionString"]: x["attributes"]["appVersionState"] for x in data}


def parts(version):
    numbers = [int(x) for x in version.split(".")]
    return tuple(numbers + [0] * (3 - len(numbers)))


def next_number(on_testflight, states, new_version=False, version=None):
    """The (version, build) to upload next."""
    known = sorted(set(on_testflight) | set(states), key=parts)
    if not known:
        return version or "1.0.0", 1
    closed = [v for v, state in states.items() if state not in OPEN_STATES]
    last_closed = max(closed, key=parts) if closed else None
    newest = known[-1]
    after = "{}.{}.{}".format(*parts(newest)[:2], parts(newest)[2] + 1)

    if version:
        if not re.fullmatch(r"\d+\.\d+\.\d+", version):
            stop(f"{version} is not a version like 1.0.20.")
        if last_closed and parts(version) <= parts(last_closed):
            stop(f"{version} is not higher than {last_closed}, which is approved or live.")
        chosen = version
    elif new_version or (last_closed and parts(newest) <= parts(last_closed)):
        chosen = after
    else:
        chosen = newest
    return chosen, on_testflight.get(chosen, 0) + 1


# -- The project -------------------------------------------------------------

def plist_numbers():
    data = plistlib.loads(PLIST.read_bytes())
    return data["CFBundleShortVersionString"], data["CFBundleVersion"]


def write_plist(version, build):
    """Changes the two values and nothing else in the file."""
    text = PLIST.read_text()
    for key, value in (("CFBundleShortVersionString", version), ("CFBundleVersion", str(build))):
        text, count = re.subn(
            rf"(<key>{key}</key>\s*<string>)[^<]*(</string>)", rf"\g<1>{value}\g<2>", text)
        if count != 1:
            stop(f"{key} was not found once in {PLIST}.")
    PLIST.write_text(text)


def server():
    """The server the app is set to; stops when it lacks the API version."""
    lines = [l for l in ENDPOINTS.read_text().splitlines() if not l.strip().startswith("//")]
    text = "\n".join(lines)
    base = re.findall(r"\bbaseUrl\s*=\s*'([^']+)'", text)
    api = re.findall(r"\bversioning\s*=\s*'([^']+)'", text)
    if len(base) != 1 or len(api) != 1:
        stop(f"baseUrl or versioning could not be read from {ENDPOINTS}.")
    url = f"{base[0]}/api/{api[0]}/homeNew"
    try:
        code = urllib.request.urlopen(urllib.request.Request(
            url, headers={"Accept": "application/json", "User-Agent": "EgyAkin-release"}),
            timeout=20).status
    except urllib.error.HTTPError as error:
        code = error.code
    except OSError as error:
        stop(f"{base[0]} does not answer: {error}")
    # Signed out, the address answers 401 when it exists.
    if code == 404 or code >= 500:
        stop(f"{url} answers {code}. A build for this server would not work.")
    return base[0], api[0]


def output(*command):
    return subprocess.run(command, cwd=ROOT, capture_output=True, text=True).stdout.strip()


def plan(args):
    on_testflight, states = versions_on_testflight(), store_states()
    version, build = next_number(on_testflight, states, args.new_version, args.version)
    base, api = server()
    newest = max(on_testflight, key=parts) if on_testflight else None
    changes = output("git", "status", "--short").splitlines()
    if newest:
        say(f"Last on TestFlight : {newest} ({on_testflight[newest]})"
            f"  App Store: {states.get(newest, 'not there yet')}")
    say("In Info.plist now  : {} ({})".format(*plist_numbers()))
    say(f"Next upload        : {version} ({build})")
    say(f"Server             : {base} ({api})")
    say(f"Code               : {output('git', 'branch', '--show-current')} "
        f"{output('git', 'log', '-1', '--format=%h %s')}")
    say(f"Uncommitted files  : {len(changes)}")
    for line in changes:
        say("  " + line)
    return version, build, base


def flutter():
    found = shutil.which("flutter") or str(Path.home() / "FlutterDev/flutter/bin/flutter")
    if not os.access(found, os.X_OK):
        stop("flutter was not found.")
    return found


def altool(action, ipa):
    key_id, issuer, key = credentials()
    running = subprocess.Popen(
        ["xcrun", "altool", action, "-f", str(ipa), "-t", "ios",
         "--api-key", key_id, "--api-issuer", issuer],
        env={**os.environ, "API_PRIVATE_KEYS_DIR": str(key.parent)},
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    succeeded = False
    for line in running.stdout:
        say("  " + line.rstrip())
        # Only its verdict counts: altool also prints ERROR lines for things that
        # do no harm, and can end with 0 after a real failure.
        succeeded |= bool(re.search(r"(VERIFY|UPLOAD) SUCCEEDED", line))
    return running.wait() == 0 and succeeded


def check_ipa(ipa, version, build, base):
    with zipfile.ZipFile(ipa) as archive:
        names = archive.namelist()
        infos = [n for n in names if re.fullmatch(
            r"Payload/[^/]+\.app/(PlugIns/[^/]+\.appex/)?Info\.plist", n)]
        for name in infos:
            info = plistlib.loads(archive.read(name))
            got = info["CFBundleShortVersionString"], info["CFBundleVersion"]
            if got != (version, str(build)):
                stop(f"{name} has {got[0]} ({got[1]}), not {version} ({build}).")
            if not info["CFBundleIdentifier"].startswith(BUNDLE_ID):
                stop(f"{name} is {info['CFBundleIdentifier']}.")
        code = next((n for n in names if n.endswith("App.framework/App")), None)
        if not infos or not code:
            stop("The IPA is not complete.")
        if base.encode() not in archive.read(code):
            stop(f"The built app does not have {base} in it.")
    say(f"IPA checked: {version} ({build}), {len(infos)} parts, {base}")


def build(args):
    free = shutil.disk_usage(ROOT).free / 1e9
    if free < MIN_FREE_GB:
        stop(f"Only {free:.1f} GB free on the disk; a build needs about {MIN_FREE_GB}.")
    if "Apple Distribution" not in "".join(
            l for l in output("security", "find-identity", "-v", "-p", "codesigning").splitlines(True)
            if TEAM_ID in l):
        stop(f"No Apple Distribution certificate for team {TEAM_ID} on this Mac.")
    version, number, base = plan(args)

    WORK.mkdir(parents=True, exist_ok=True)
    STATE.unlink(missing_ok=True)
    shutil.rmtree(IPA_DIR, ignore_errors=True)
    options = WORK / "ExportOptions.plist"
    options.write_bytes(plistlib.dumps({
        "method": "app-store-connect", "destination": "export", "teamID": TEAM_ID,
        "signingStyle": "automatic", "uploadSymbols": True,
        # Xcode would otherwise choose a build number of its own.
        "manageAppVersionAndBuildNumber": False,
    }))

    before = PLIST.read_bytes()
    finished = False
    try:
        write_plist(version, number)
        say(f"\nBuilding {version} ({number})...")
        code = subprocess.run(
            [flutter(), "build", "ipa", "--release", f"--export-options-plist={options}"],
            cwd=ROOT).returncode
        made = list(IPA_DIR.glob("*.ipa"))
        if code != 0 or len(made) != 1:
            stop("The build failed. Nothing was sent.")
        check_ipa(made[0], version, number, base)
        say("Asking Apple to validate it...")
        if not altool("--validate-app", made[0]):
            stop("Apple did not accept the build. Nothing was sent.")
        STATE.write_text(json.dumps({
            "version": version, "build": number, "server": base, "ipa": str(made[0]),
            "built": time.time()}))
        finished = True
    finally:
        if not finished:
            PLIST.write_bytes(before)
            say("Info.plist has its old number again.")
    say(f"\nREADY: {version} ({number}). Nothing was sent yet. Next: upload")


def made():
    if not STATE.exists():
        stop("There is no finished build. Run build first.")
    return json.loads(STATE.read_text())


def upload(_):
    state = made()
    version, number, ipa = state["version"], state["build"], Path(state["ipa"])
    if state.get("sent"):
        stop(f"{version} ({number}) was sent already. Run check.")
    if time.time() - state.get("built", 0) > MAX_AGE_HOURS * 3600:
        stop(f"{version} ({number}) was built over {MAX_AGE_HOURS} hours ago. Run build again.")
    if not ipa.exists():
        stop(f"{ipa} is gone. Run build again.")
    if versions_on_testflight().get(version, 0) >= number:
        stop(f"{version} ({number}) is already used on App Store Connect. Run build again.")
    check_ipa(ipa, version, number, state["server"])
    # Kept before sending: a break in the middle must not lead to a second try.
    STATE.write_text(json.dumps({**state, "sent": True}))
    say(f"Sending {version} ({number})...")
    if not altool("--upload-app", ipa):
        STATE.write_text(json.dumps(state))
        stop("The upload failed. Look for the build on App Store Connect before trying again.")
    check(_)


def find_build(version, number):
    answer = call("/v1/builds", {
        "filter[app]": APP_ID, "filter[version]": number,
        # Build 3 of an older version must not be taken for this one.
        "filter[preReleaseVersion.version]": version,
        "filter[preReleaseVersion.platform]": "IOS", "include": "buildBetaDetail",
    })
    if not answer["data"]:
        return None
    detail = next((x["attributes"] for x in answer.get("included", [])
                   if x["type"] == "buildBetaDetails"), {})
    return {"id": answer["data"][0]["id"], **answer["data"][0]["attributes"],
            "internal": detail.get("internalBuildState")}


def check(_):
    state = made()
    version, number = state["version"], state["build"]
    label = f"{version} ({number})"
    groups = [g for g in call(f"/v1/apps/{APP_ID}/betaGroups", {"limit": 200})["data"]
              if g["attributes"]["name"] == GROUP]
    if len(groups) != 1:
        stop(f"There are {len(groups)} groups named {GROUP}.")
    group, asked, shown = groups[0], False, None
    end = time.time() + WAIT_MINUTES * 60
    while time.time() < end:
        try:
            found = find_build(version, number)
        except OSError as error:
            say(f"No answer, trying again: {error}")
            time.sleep(30)
            continue
        now = (found["processingState"], found["internal"]) if found else "not listed yet"
        if now != shown:
            say(f"{time.strftime('%H:%M')} {label}: {now}")
            shown = now
        if found and found["processingState"] in ("FAILED", "INVALID"):
            stop(f"Apple refused {label}: {found['processingState']}.")
        if found and found["processingState"] == "VALID":
            if found["usesNonExemptEncryption"] is None:
                # The answer every earlier build has: only standard encryption.
                call(f"/v1/builds/{found['id']}", method="PATCH", body={"data": {
                    "type": "builds", "id": found["id"],
                    "attributes": {"usesNonExemptEncryption": False}}})
                say("Export compliance answered as for the earlier builds.")
            elif not asked and not group["attributes"]["hasAccessToAllBuilds"]:
                call(f"/v1/betaGroups/{group['id']}/relationships/builds", method="POST",
                     body={"data": [{"type": "builds", "id": found["id"]}]})
                asked = True
            elif found["internal"] == "IN_BETA_TESTING":
                testers = call(f"/v1/betaGroups/{group['id']}/betaTesters", {"limit": 200})["data"]
                say(f"\nDONE: {label} is with {GROUP} ({len(testers)} testers). "
                    f"Server: {state['server']}")
                return
        time.sleep(30)
    stop(f"{label} is not ready after {WAIT_MINUTES} minutes. It was sent; run check again later.")


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    for name, action in (("plan", plan), ("build", build), ("upload", upload), ("check", check)):
        command = commands.add_parser(name)
        command.set_defaults(action=action)
        if name in ("plan", "build"):
            choice = command.add_mutually_exclusive_group()
            choice.add_argument("--new-version", action="store_true")
            choice.add_argument("--version")
    args = parser.parse_args()
    args.action(args)


if __name__ == "__main__":
    main()
