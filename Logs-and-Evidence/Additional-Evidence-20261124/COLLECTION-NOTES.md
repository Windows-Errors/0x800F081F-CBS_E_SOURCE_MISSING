# Additional Windows Update evidence collected 2026-11-24

This is an additive collection under `Logs-and-Evidence`. The 111 files already in the destination root were left untouched. `MANIFEST.csv` records source paths and SHA-256 values for copied files; transcript copies have URL query strings redacted. Originals were not modified. One active Windows Update ETL was held open, so its source SHA-256 could not be read; the copied byte length and destination SHA-256 are recorded in the manifest.

- `01-Windows-Servicing`: current CBS/CbsPersist and DISM logs.
- `02-Windows-Update-ETL`: Windows Update ETLs retained from 2026-11-18 through 2026-11-24.
- `03-Windows-Setup`: Panther setup/migration logs, including full setupact and MigLog records plus UnattendGC completion logs.
- `04-G-Drive-Source-Hunt`: text/log/index files from Nov 19 folders 32-45; package payloads were excluded.
- `05-Codex-Memories`: Windows Update/DISM/profile migration notes only. The global memory registry and unrelated memories were not copied.
- `06-Codex-Session-Transcripts-URL-Queries-Redacted`: four relevant Nov 18/20 transcripts. URL query strings are redacted in the copies to avoid sharing expiring signed URLs.
- `07-Documentation`: compact documentation-only bundle.
- `08-Event-Exports`: WindowsUpdateClient, Setup, and selected System events since 2026-11-18, with full event XML.

The original 35.66 GB dossier remains at `H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19`; it was not copied here. `H:\_working\WindowsUpdate` was not present at collection time. The live `$WINDOWS.~BT\Sources\Panther` path was also not present; historical notes preserve those references. No evidence files were skipped. The live ETL source-hash limitation is documented above and in `MANIFEST.csv`.


