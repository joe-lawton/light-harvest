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

## Status

Early scaffold. See `catalog/` for tracked packages and `lib/` for the pipeline stages.
