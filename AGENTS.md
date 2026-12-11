# AGENTS.md

Entry point for agents working with `lmdeploy-ipc-cve`. Machine-readable facts
are in [`advisory.json`](advisory.json). Facts come from this repository's own
files and are current as of 2026-12-11.

## Summary

- **Title:** lmdeploy: unauthenticated RCE through POST /update_weights_from_ipc (LMD-IPC-01)
- **Product:** InternLM LMDeploy 0.18.0, PyTorch backend
- **Issue:** the route takes a ZMQ address from the request, connects to it, and
  calls `recv_pyobj()` (pickle) on the first message.
- **Affected:** 0.18.0 and `main` at `3ce1cb114fb24ba0c591fc8264f6d3e66c50f3f2`
  (verified 2026-12-11). Route absent in <=0.17.0.
- **Fix status:** no fix; PR #4964 covers only `/update_weights`.
- **CVE:** none. Do not invent one.
- **Disclosure:** submitted to VulnCheck 2026-12-11 (case
  `7777bc2c-5ec1-4f0f-a8f2-89a289237b32`); VulnCheck coordinates vendor
  disclosure. Public: github.com/Teycir/lmdeploy-ipc-cve.

## Findings

| ID | Finding | Severity | CVSS 3.1 | Status |
|---|---|---|---|---|
| LMD-IPC-01 | Request-controlled ZMQ peer -> checkpoint-engine `recv_pyobj` -> RCE | Critical | 9.8 `AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:H/A:H` | Live repro 2026-12-11; no CVE |

- 8.8 (PR:L) when `--api-keys` is set and the attacker holds a key.
- Preconditions: pytorch backend, CUDA, checkpoint-engine installed
  (0.4.0-0.4.2 and the 0.4.3rc0 pre-release all still use recv_pyobj).
- First affected: PR #4913 merged 2026-09-11 (`309d2b5`), release 0.18.0.
- `GET` returns `ready=False` on a warm server; that flag gates only the weight
  update, not the socket read. See README, "The readiness flag does not block
  the attack".
- CVE-2026-76850 is a different file (`engine_conn.py`, fixed in `f05b4ad8`).
  This path calls `checkpoint-engine` and is not changed by that fix.

## Where to look

Read in this order: `advisory.json`, `README.md`, `PRIORITY.md`.

| Path | Contents |
|---|---|
| `README.md` | Overview, attack path, reproduce steps, evidence index |
| `PRIORITY.md` | Authorship and first-disclosure record |
| `cve-submission/` | Paste-ready advisory, narrative, manifest, range notes, cost |
| `pocs/` | setup, run, attack, model build |
| `evidence/` | Local run log, remote two-container run, dependency wheel check, marker, trace, source excerpts, checksums |

## Integrity

- `evidence/SHA256SUMS.txt` is checked from the repo root with
  `sha256sum -c evidence/SHA256SUMS.txt`.
- Do not edit files covered by the checksum manifest; regenerate the manifest
  only when you intentionally add evidence.
- Do not invent a CVE ID, a GHSA ID or a vendor statement.
- PoCs are for systems you own or may test. Do not run them against third
  parties.
