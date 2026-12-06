# SQL Server Infrastructure Performance Optimization: companion scripts

Scripts from the book *SQL Server Infrastructure Performance Optimization: Server Configuration, Resource Tuning, and Diagnostic Mastery* by Greg White.

Every file is a script exactly as it is printed in the book. Each chapter folder holds that chapter's scripts in the order they appear, and each file is named after the section it comes from. The first lines of every file name the chapter and section.

| Folder | Files |
|---|---|
| `appendices/` | 8 |
| `chapter-01-performance-gap/` | 7 |
| `chapter-02-baseline/` | 8 |
| `chapter-03-spConfigure/` | 9 |
| `chapter-04-memory/` | 10 |
| `chapter-05-cpu/` | 8 |
| `chapter-06-storage/` | 10 |
| `chapter-07-network-security/` | 10 |
| `chapter-08-os/` | 7 |
| `chapter-09-database/` | 8 |
| `chapter-10-wait-stats/` | 6 |
| `chapter-11-dmvs/` | 6 |
| `chapter-12-troubleshooting/` | 7 |
| `chapter-13-powershell-framework/` | 4 |
| `chapter-14-proactive/` | 3 |
| `chapter-15-ag/` | 3 |
| `chapter-16-containers/` | 2 |
| `chapter-17-cloud/` | 2 |
| `chapter-18-versions/` | 4 |
| `chapter-19-security/` | 4 |
| `chapter-20-assessment/` | 1 |

## Where to start

- **Configuration Scorecard:** the file whose name starts with `configuration-scorecard` (or `the-configuration-scorecard`) in each of the folders for Chapters 1 to 12.
- **DMV diagnostic queries:** `chapter-11-dmvs/`.
- **Health check framework (PowerShell):** `chapter-13-powershell-framework/`.
- **Master assessment script (PowerShell):** `chapter-20-assessment/01-the-master-assessment-script.ps1`.

## Before you run anything

- Read the script first. Run it on a non-production server before you rely on it.
- The diagnostic queries only read. Scripts that change a setting (`sp_configure`, `ALTER DATABASE`, `ALTER SERVER CONFIGURATION`) are examples: put your own values in and go through your change process.
- Many queries need `VIEW SERVER STATE` (SQL Server 2019 and earlier) or `VIEW SERVER PERFORMANCE STATE` (SQL Server 2022 and later).
- The PowerShell scripts use `Invoke-Sqlcmd` from the `SqlServer` module. Scripts that use `ForEach-Object -Parallel` need PowerShell 7.

## Using the scripts with an AI assistant

Collect the evidence with the chapter's queries, brief the assistant with the output and the chapter's decision rules, and verify what it tells you before you change anything.

## Problems and corrections

See `CONTRIBUTING.md`.
