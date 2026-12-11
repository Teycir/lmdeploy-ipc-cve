# Priority record — lmdeploy /update_weights_from_ipc pickle RCE

Citation-ready statement of authorship and first disclosure. Cite this file with
the public repository URL when it exists.

| Field | Value |
|---|---|
| Finding | Request-controlled ZMQ peer -> checkpoint-engine recv_pyobj -> RCE |
| Finding ID | LMD-IPC-01 |
| Affected | lmdeploy 0.18.0; `main` at `3ce1cb1` (verified 2026-12-11) |
| Reporter | Teycir (<https://github.com/Teycir>) |
| Verified | 2026-12-11, live against lmdeploy 0.18.0 (wheel sha256 `fcef7cf0d210d766e02e2e6df025378d2f8ae36080400b2818eb9a34ef3392dc`) |
| Public report | <https://github.com/Teycir/lmdeploy-ipc-cve> (published 2026-12-11) |
| Vendor notified | via VulnCheck submission, 2026-12-11 (InternLM/lmdeploy) |
| CVE | none assigned yet |
| GHSA | none |
| CNA | VulnCheck, case `7777bc2c-5ec1-4f0f-a8f2-89a289237b32` (submitted 2026-12-11; VulnCheck coordinates disclosure) |

## Basis for priority

- Written record of the code review, the live run and the evidence is in this
  repository with UTC dates.
- The vulnerability is in released code (0.18.0), not in a private branch.
- No public report of this route exists as of 2026-12-11: no CVE, no GHSA, no
  OSV record, no GitHub issue.

## Not claimed

- No CVE ID, no GHSA and no vendor acknowledgement.
- The severity is the reporter's own estimate.
- Credit for the finding; it is not a claim that no one else found it earlier.
