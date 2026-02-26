# light-harvest

A lightweight integrity monitor for **closed-source, publicly distributed installers**.

Open-source supply chain has plenty of tooling (OSV, Sigstore, SBOM scanners), but
vendor-distributed binary installers are a blind spot: you can't read the source, so
the next best defense is to **watch the distribution channel itself**. light-harvest
periodically downloads tracked installers, fingerprints them, and alerts when an
artifact changes in a way that doesn't look like a normal release (bytes change with
no version bump, a code-signing signature disappears, the download host moves, etc.).

The reference catalog tracks the [DAEMON Tools](https://www.daemon-tools.cc/) family
of Windows disc-imaging installers as a worked example.

## How it works

```
catalog  ->  harvest  ->  fingerprint  ->  diff  ->  detect  ->  report
 (URLs)     (download)    (hash/sign)    (vs last)   (rules)    (findings)
```

Every harvest is appended to a per-package snapshot log, so you keep a verifiable,
forensic history of exactly when an artifact changed.

## Usage

```sh
# Harvest the default DAEMON Tools catalog and print a report
./light-harvest

# Use a custom catalog and working directory, emit JSON
./light-harvest --catalog catalog/daemon-tools.json --workdir .lh --json
```

Run it on a schedule (cron) and the per-package snapshot logs under
`<workdir>/snapshots/` accumulate the history the differ compares against, so the
second and later runs are the ones that surface tampering.

## Testing

```sh
bash test/run-tests.sh
```

A small, dependency-free suite covering the fingerprint, diff, and detect stages.

## Status

Early scaffold. See `catalog/` for tracked packages and `lib/` for the pipeline stages.
