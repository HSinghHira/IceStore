alias d := deploy

# The IceStore checker runs in GitHub Actions only (validate.yml): on every pull
# request, and before every publish of the store (release-store.yml needs it).
# Nothing runs it on this machine by itself; `just check` / `just check-all`
# are optional manual runs.

# commit everything and push: `just deploy "Add Immich"` (GitHub Actions checks it)
deploy msg="Building": platforms
    git add -A && (git diff --cached --quiet || git commit -m "{{msg}}") && git push

# optional: run the IceStore checker on new or changed apps only; stops on the first app with an ERROR
check:
    python .github/scripts/check_changed.py

# optional: run the IceStore checker on every app (all errors, not just the first)
check-all:
    python .github/scripts/check_changed.py --all --keep-going

# let the daily bumper keep a plain third-party app current: writes docker/<app>/VERSION
track app:
    python .github/scripts/track_app.py {{app}}

# `just track` every app that has no docker/<app>/ yet; lists the ones it skips and why
track-all:
    python .github/scripts/track_app.py --all

# trial run of an all-in-one app's start-up, no Docker needed: `just test k7`
test app:
    bash .github/scripts/dry_run.sh {{app}}

dev:
    python site/serve.py

# make the MOS Hub templates from Apps/ and update them in the repo root (deploy runs this)
platforms:
    python platforms/generate.py --check --write-repo

# try the generator without touching the repo: `just platforms-preview --app ntfy` -> _platforms/
platforms-preview *args:
    python platforms/generate.py --check {{args}}
