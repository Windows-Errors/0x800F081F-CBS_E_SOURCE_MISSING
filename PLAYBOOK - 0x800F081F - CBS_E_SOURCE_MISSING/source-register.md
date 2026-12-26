# Source register

Vendor and platform guidance used to build the general workflow. Recheck current documentation before publishing plugin changes because both Windows servicing behavior and plugin packaging conventions can change.

| Topic | Primary source | Applied guidance |
|---|---|---|
| DISM image repair | [Repair a Windows Image - Microsoft Learn](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/repair-a-windows-image?view=windows-11) | Use CheckHealth/ScanHealth/RestoreHealth appropriately; a repair source must match the target; `/Source` and `/LimitAccess` control source use. |
| Package servicing | [DISM Operating System Package Servicing Command-Line Options - Microsoft Learn](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/dism-operating-system-package-servicing-command-line-options?view=windows-11) | Windows 11 MSU support and Add-Package usage; package dependencies and package-specific instructions still need attention. |
| Features on Demand | [Features on Demand v2: Capabilities - Microsoft Learn](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/features-on-demand-v2--capabilities?view=windows-11) | Use a correctly formed FOD source repository; satellite package source handling and Add-Capability differ from arbitrary CAB copying. |
| curl transfer and resume options | [curl command-line options](https://curl.se/docs/manpage.html) | `--continue-at -` resumes an existing output; `--silent --show-error` suppresses the progress meter; broad retry flags do not replace size/hash verification. |
| curl TLS verification | [curl FAQ](https://curl.se/docs/faq.html) | Certificate verification errors require hostname/chain diagnosis; `--insecure` bypasses verification and is not an acceptable recovery. |
| Restart control | [DISM Global Options - Microsoft Learn](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/dism-global-options-for-command-line-syntax?view=windows-11) | `/NoRestart` suppresses restart; it does not eliminate the need to complete a pending reboot. |
| Codex plugin package | [Package your plugin - OpenAI Developers](https://developers.openai.com/plugins/build/plugins) | Portable plugin manifest lives at plugin root; `.codex-plugin/plugin.json` remains a compatibility fallback; skill directories are packaged under `skills/`. |
| Codex skill packaging | [Build skills - OpenAI Developers](https://developers.openai.com/plugins/build/skills) | Skills use a directory with a `SKILL.md` entry point and optional references/scripts. |
| Codex skill format | [Agent Skills - OpenAI API](https://developers.openai.com/api/docs/guides/tools-skills) | Skills are reusable instructions plus supporting files in a directory with a `SKILL.md` manifest. |

These sources support general workflow statements. They do not endorse the incident's direct MUM copy into the live servicing store. The private incident demonstrates that this exact operation occurred and what followed; Microsoft's public guidance cited here does not turn it into a generally supported method.



