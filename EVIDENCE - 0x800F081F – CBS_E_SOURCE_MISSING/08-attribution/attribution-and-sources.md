# Attribution and source separation

This file separates what came from the user, Microsoft/UUP payloads, local Windows tooling, and Codex actions. It is intentionally not a redaction statement.

## User-provided machine and source material

* The affected Windows installation and its complete local diagnostic state.
* `E:\LanguagesAndOptionalFeatures` from `D:\26100.1.240331-1435.ge_release_amd64fre_CLIENT_LOF_PACKAGES_OEM.iso`.
* The mounted 26340.10013 ISO at `E:\`.
* The mapping CSV/XLSX in `C:\Users\Owner\Downloads\Windows11_26100_26H2_KB_Mapping_2026-11-19.csv` and adjacent workbook.
* The requested profile-migration focus, no-reboot constraint, and authorization to inspect/copy complete local logs.

## Microsoft/UUP payload provenance

* KB5127842 / 26340.9750 full MSU: `Windows11.0-KB5127842-x64.msu`; local clean copy and UUP metadata are preserved under `H:\_working\WindowsUpdate\UUP-26340.10013-EnterpriseClientSync` and summarized in `09-large-payload-references\payload-reference.txt`.
* KB5132193 / 26340.10013 target MSU: `Windows11.0-KB5132193-x64.msu`; local copy is under `H:\_working\WindowsUpdate\UUP-26340.10013-EnterpriseClientSync`.
* Official internal WIM extraction and package metadata: `04-package-evidence\WIM-inspections` and `04-package-evidence\official-9750-metadata`.
* UUP API records copied into `01-servicing-logs\workbench-logs\uup-api-5127842.json`, `uup-api-5127842-refresh.json`, and `uup-api-26100.9725.json`.

Reference links:

* [Comss KB5127842 download page](https://www.comss.ru/download/page.php?id=22455)
* [UUP Dump API record for the 26340.9750 package](https://api.uupdump.net/get.php?id=b7cbe624-ae0e-43a7-93e4-b56e624489ee&pack=en-us)
* [BetaWiki 26340.9750](https://betawiki.net/wiki/Windows_11_build_26340.9750)
* [BetaWiki 26340.10013](https://betawiki.net/wiki/Windows_11_build_26340.10013)
* [OpenAI Codex issue 36235](https://github.com/openai/codex/issues/36235)

## Windows components and local tools

The servicing transaction used the operating system's `DISM.exe`, CBS/TrustedInstaller servicing stack, `sfc.exe /verifyonly`, `wevtutil`, PowerShell, and the existing Windows Update monitor. The UUP payload was downloaded with the locally installed aria2/aria2-next tooling. The user-provided cURL path was available for direct downloads but is not being treated as the source of the official package unless a specific command record says so.

## Codex actions

Codex read and correlated CBS, DISM, DPX, Windows Update, Panther/Setup, ProfileList, User Profile Service, AppX/service, and process evidence. Codex inspected the official internal WIM, extracted and hash-verified the four required `.9750` MUM files, staged those exact files into `C:\Windows\Servicing\Packages`, reran the target MSU online with `/NoRestart`, exported logs/events/state, and assembled this dossier. The staging action was explicitly authorized during the troubleshooting session. No reboot was performed.

## Important provenance limitation

The four staged `.9750` MUMs are official copies extracted from the internal WIM in the KB5127842 full update container. The normal loose FOD CABs from the same UUP build were only base `.6` payloads and are not the source of the staged metadata. The WIM source, hashes, backup path, and target transaction log are all preserved for independent review.
