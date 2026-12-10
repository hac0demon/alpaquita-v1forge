#!/usr/bin/env python3
"""Create the APK filename to GitHub Release URL map consumed by the Worker."""

import json
import os
import urllib.error
import urllib.request

repository = os.environ["GITHUB_REPOSITORY"]
tag = os.environ["RELEASE_TAG"]
token = os.environ["GITHUB_TOKEN"]
endpoint = f"https://api.github.com/repos/{repository}/releases/tags/{tag}"
request = urllib.request.Request(
	endpoint,
	headers={
		"Accept": "application/vnd.github+json",
		"Authorization": f"Bearer {token}",
		"X-GitHub-Api-Version": "2022-11-28",
	},
)

try:
	with urllib.request.urlopen(request, timeout=30) as response:
		release = json.load(response)
except (urllib.error.URLError, json.JSONDecodeError) as error:
	raise SystemExit(f"Could not read GitHub Release {tag}: {error}")

prefix = f"https://github.com/{repository}/releases/download/{tag}/"
pool = {
	"portable/x86_64/" + asset["name"]: asset["browser_download_url"]
	for asset in release.get("assets", [])
	if asset["name"].endswith(".apk") and asset["browser_download_url"].startswith(prefix)
}
if not pool:
	raise SystemExit(f"Release {tag} contains no APK assets")

with open("_site/pool-map.json", "w", encoding="utf-8") as output:
	json.dump(pool, output, indent=2, sort_keys=True)
	output.write("\n")

print(f"Mapped {len(pool)} APK assets from release {tag}")
