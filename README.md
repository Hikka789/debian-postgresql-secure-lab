# Debian 13 & PostgreSQL 17 Secure Administration Lab

A hands-on educational cybersecurity lab focused on deploying, configuring, monitoring, and recovering a database-backed Linux system in an isolated virtual environment.

**Author:** Karina Farzudinova  
**Course module:** PM.01 — Operation of automated (information) systems in a protected environment  
**Lab platform:** VMware Workstation, Debian 13, PostgreSQL 17.12

> **Scope:** This is a training lab using test data and controlled failure scenarios. It is not a production security baseline or a formal security audit.

## Project overview

The project documents an end-to-end lab workflow: build the environment, create a PostgreSQL database, apply least-privilege access controls, review network exposure, test security monitoring, detect file changes, simulate a configuration failure, restore service, and validate encrypted backups.

The central idea was to verify each control with a test or recorded result rather than treating configuration alone as proof of success.

## Lab environment

| Component | Configuration |
|---|---|
| Hypervisor | VMware Workstation |
| Operating system | Debian 13 |
| Database | PostgreSQL 17.12 |
| PostgreSQL data directory | `/data/pgdata` |
| PostgreSQL port | TCP 5432 |
| Firewall | UFW |
| Authentication | SCRAM-SHA-256 |
| File access control | POSIX ACL |
| Monitoring and audit | auditd, PAM, PostgreSQL logs |
| Antivirus test | ClamAV with the safe EICAR test file |
| Integrity check | SHA-256 and Bash |
| Backup automation | Bash and cron |
| Archive protection | tar/gzip and GPG AES-256 |

## Work performed

### 1. Environment deployment

- Reviewed the Debian 13 and PostgreSQL requirements.
- Created a VMware virtual machine and installed Debian 13.
- Installed PostgreSQL 17.12 and client tools.
- Configured a separate PostgreSQL data directory at `/data/pgdata`.
- Verified that the PostgreSQL 17 cluster was online and listening on port 5432.

### 2. Database setup and access control

- Created the `company_db` training database.
- Created the `departments`, `employees`, and `projects` tables and inserted test data.
- Prepared four roles for distinct duties: `secadmin`, `dboperator`, `appuser`, and `auditor`.
- Applied PostgreSQL permissions with `GRANT` and `REVOKE`.
- Configured client authentication with SCRAM-SHA-256.
- Used POSIX ACL to manage access to operating-system directories.
- Checked permitted and denied operations for the different roles.

### 3. Operating-system and network hardening

- Reviewed running services and disabled services not required by the lab.
- Configured UFW rules.
- Compared the service and port state before and after the review.
- Confirmed that PostgreSQL remained reachable on the required port.

### 4. Security monitoring and antivirus validation

- Reviewed authentication and access events through auditd, PAM, and PostgreSQL logs.
- Tested failed authentication and denied-access scenarios.
- Installed ClamAV and updated its signature database.
- Used the safe EICAR test file to confirm antivirus detection; no real malware was used.

### 5. File-integrity monitoring

- Created baseline checksums for selected critical files.
- Wrote a Bash script that checks files with `sha256sum` and records the results.
- Modified a test configuration file and confirmed that the check reported a mismatch (`FAILED`).

### 6. Update, failure simulation, and recovery

- Inventoried software versions and created a VM snapshot before maintenance.
- Simulated a PostgreSQL configuration error by adding an unsupported test parameter.
- Used the service journal to identify why PostgreSQL failed to start.
- Corrected the configuration and verified that the PostgreSQL cluster returned to an online/running state.
- Restored a test table from a backup and checked its three test records.

### 7. Backup, validation, and encrypted archiving

- Prepared a Bash backup script for the `company_db` database, PostgreSQL global objects, and configuration files.
- Scheduled recurring backup execution with cron.
- Validated generated backup files and stored SHA-256 checksums.
- Applied a 14-day retention period in the backup script.
- Packaged backup material and logs with tar/gzip and encrypted the archive using GPG AES-256.
- Decrypted and extracted a test archive to verify that the protected backup could be read.

## Repository structure

```text
.
├── README.md
├── docs/
│   ├── practice-report.docx
│   ├── practice-presentation.pptx
│   ├── supporting-records/    # Six supporting DOCX records
│   └── worksheets/            # Three XLSX workbooks
├── scripts/
│   ├── integrity-check.sh
│   └── postgresql-backup.sh
├── logs/                      # Four text-based logs and test records
├── evidence/
│   ├── 01-installation/
│   ├── 02-database-and-access/
│   ├── 03-network-security/
│   ├── 04-monitoring-and-antivirus/
│   ├── 05-integrity-monitoring/
│   ├── 06-update-and-recovery/
│   └── 07-backup-and-encryption/
└── vm/
    └── README.md
```

## Scripts

| Script | Purpose |
|---|---|
| `scripts/integrity-check.sh` | Checks files against a saved checksum baseline and appends results to a log. |
| `scripts/postgresql-backup.sh` | Creates a custom-format database dump, exports PostgreSQL global objects, archives configuration files, validates outputs, calculates checksums, applies permissions, and removes backups older than the configured retention period. |

**Before running either script:** review its absolute paths, permissions, user context, and assumptions. The scripts were prepared for the described lab environment and should not be run unchanged on a production host.

## Evidence and supporting materials

- `evidence/` contains selected screenshots grouped by the stage they demonstrate.
- `logs/` contains the checksum baseline, PostgreSQL failure log, authentication/audit output, and GPG extraction test.
- `docs/supporting-records/` contains six supporting practice records and protocols.
- `docs/worksheets/` contains three workbooks: compatibility information, the role/ACL matrix, and the update/recovery log.
- `docs/practice-report.docx` and `docs/practice-presentation.pptx` contain the main practice report and its presentation.

## Reproducing the lab

The repository documents the configuration and evidence from the lab. To reproduce it, prepare a Debian 13 virtual machine in VMware Workstation, install PostgreSQL 17, and follow the configuration stages above. Review the scripts and update their paths and credentials for the local environment before execution.

A distributable OVA is **not included in this repository package**. If a sanitized VM export is published later, it should be provided as a separate release asset together with its SHA-256 checksum and import instructions.

## Skills demonstrated

- Debian Linux administration
- PostgreSQL installation and configuration
- Database roles and least-privilege access control
- SCRAM-SHA-256 authentication and POSIX ACL
- UFW and network-service review
- Linux audit logs and authentication troubleshooting
- ClamAV validation with EICAR
- SHA-256 file-integrity monitoring
- Bash scripting and cron automation
- PostgreSQL backup, restore, and GPG-encrypted archiving

## Safety and privacy notes

This repository is intended for educational review. It uses test data and controlled lab scenarios. Do not publish passwords, private keys, database dumps, unredacted personal information, or other secrets. Review the report, presentation, screenshots, and logs before making the repository public.
