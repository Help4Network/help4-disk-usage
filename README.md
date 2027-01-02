# Help4 Disk Usage

Native WHM/cPanel disk and inode reporting, with optional deployment and customer-support reporting through the separate [Help4 Disk Usage WHMCS addon](https://github.com/Help4Network/help4-disk-usage-whmcs).

This repository owns the cPanel/WHM plugin. The canonical WHMCS repository owns the addon for cPanel and Plesk; see its [cPanel integration guide](https://github.com/Help4Network/help4-disk-usage-whmcs/blob/main/docs/cpanel.md) and [installation and upgrade guide](https://github.com/Help4Network/help4-disk-usage-whmcs/blob/main/docs/install.md). The native panel plugin remains required on each managed server. Addon extraction does not establish new native-platform acceptance or change this repository's runtime, installer, uninstaller, versions, or `update.json` channel.

**Free to use and deploy, including the Help4 WHMCS addon.** No Help4 license key, activation service, subscription, per-server fee or paid feature tier is required. Hosts and vendors may customize the surrounding branding and redistribute the software while retaining the small linked **Built by [Help4 Network](https://help4network.com/)** byline at the bottom of pages and reports and the included copyright/permission notice.

The repository's `LICENSE` records redistribution permission and attribution; it is not a paid activation requirement. cPanel/WHM and WHMCS platform licenses and terms are separate from this free plugin. Free availability does not change the candidate validation and release gates described below.

**Source checkpoint: 1.0.2 candidate. Published update channel: 1.0.1.** The candidate adds install/removal preflight checks and Linux distro CI; native promotion remains gated. See the [OS installation matrix](docs/platform-support.md), including CloudLinux/CageFS requirements and vendor legacy/EOL distinctions. `sudo ./install.sh --check` checks readiness without installation writes.

See the [October 27 advisory applicability review](docs/security-advisories.md) for the browser test dependency update and separate host/vendor patch requirements. This is source maintenance, not a stable-channel update.

**1.0.1** keeps WHM actions and unavailable reports inside native navigation, preserves account filters and drill-down after rescans, prevents repeat actions on reload, and improves path search and section links. It retains the 1.0.0 file workflows: recursive directory-tree rankings, safe native File Manager navigation, search/sort, copying, and exports. It does not introduce a privileged deletion or file-content API.

Help4 Disk Usage turns the original Help4 Network [`find_large_files_and_inodes`](https://github.com/Help4Network/find_large_files_and_inodes) scanner into a public, installable product for hosting providers:

- A WHM plugin for root and reseller disk/inode audits.
- A cPanel account plugin for customer self-service visibility.
- An optional, separately distributed [WHMCS addon](https://github.com/Help4Network/help4-disk-usage-whmcs) for deployment, server sync, admin support reports, and customer-facing summaries.

The project is intentionally permissive. Hosts, agencies, cPanel, WHMCS operators, and other vendors can use it, modify it, and ship it. Keep the Help4 credit visible at the bottom.

## Why This Exists

Default WHM/cPanel disk usage tools are often slow, stale, cache-heavy, and hard to turn into a customer conversation. Hosts need to know:

- Which account is the real offender?
- Is it disk, inodes, logs, backups, cache, mail, uploads, or temp files?
- Is the data fresh?
- Can support explain the issue without asking root admins to manually dig?
- Can customers see a useful, scoped summary without seeing other account paths?

Help4 Disk Usage is designed around background scans, bounded runtime, visible timestamps, role scoping, and support-ready remediation hints.

## Repository Layout

```text
src/bin/help4-disk-usage-scan                         Scanner and JSON cache writer
src/bin/help4-disk-usage-update                       Checksum-verified release checker/updater
src/whm/index.cgi                                     WHM root/reseller dashboard
src/whm/templates/index.tmpl                          Native WHM master-template wrapper
src/cpanel/index.live.pl                              cPanel account page
src/static/                                           Shared UI assets
src/lib/Help4/DiskUsage/Report.pm                      Scoped report rendering, exports, native file navigation
packaging/                                            cPanel/WHM plugin metadata
docs/                                                 Security, validation, and marketing notes
docs/whmcs-integration.md                             Pointer to canonical WHMCS guides and migration boundaries
tests/                                                Native scanner, lifecycle, UI, and separation regressions
scripts/package.sh                                    Native cPanel/WHM release tarball builder
install.sh                                            cPanel/WHM installer
uninstall.sh                                          cPanel/WHM uninstaller
CHANGELOG.md                                          Release history
```

## Main Features

### WHM

- Root dashboard for all cPanel accounts.
- Reseller dashboard filtered to owned accounts.
- Manual refresh for all, reseller-owned, or one account.
- Actionable offender summaries:
  - largest files
  - stale large files
  - directories with many directly contained regular files
  - directories with large directly contained regular files
  - cache, log, temp, backup, mail, dependency, and upload hotspots
  - growth deltas between two complete scans
- Visible `scanned_at` timestamps and scan completeness.
- Click an account for its file/directory report, search/sort and export retained entries, or filter accounts by username/owner.
- Recursive directory-tree byte and entry rankings alongside the original direct-file rankings.
- Root-editable scan limits for WHM and cPanel refreshes.
- Shared cache-writing scan lock held through traversal and cache publication.
- Whole-run scan budgets with oldest-cache-first rotation for large fleets.
- POST-only scan, settings, and update actions protected by short-lived nonces.
- Root update panel for checking/applying configured repository or release tarball updates.

### cPanel

- Account-scoped page in Jupiter, listed under **Files** with the official H4 mark.
- Uses cPanel's LiveAPI lifecycle so the standard Jupiter navigation and authenticated session remain intact.
- Scans only the authenticated account home directory.
- Renders relative paths only.
- Shows cleanup categories and plain remediation hints.
- Does not expose other accounts or server-wide paths.
- User-triggered refreshes are rate limited by default.
- cPanel refresh limits can be overridden by cPanel package name.
- Refresh actions are POST-only and protected by an account-local nonce.
- Each file row opens its containing directory in native File Manager; directory rows open that directory. The new tab preserves the report, and relative URLs retain the authenticated cPanel session.
- Search paths, sort by size/count/date/path, page through retained entries, copy a relative path, export filtered CSV results, or download the full retained report as CSV/JSON.
- Freshness, coverage, duration, errors, growth between complete scans, and refresh policy are visible. Removed or out-of-home symlink paths fail closed.

### WHMCS

The separate [canonical addon](https://github.com/Help4Network/help4-disk-usage-whmcs) owns deployment, server health, support reports, customer summaries, and its cPanel/Plesk adapters. Its [cPanel guide](https://github.com/Help4Network/help4-disk-usage-whmcs/blob/main/docs/cpanel.md) describes the native scanner dependency and cPanel operations. This repository no longer ships, tests, or builds addon runtime files. Native cPanel File Manager navigation remains in this plugin; WHMCS does not replace the panel plugin.

## Public Usage Walkthrough

A public tutorial is available here:

https://fixitphill.com/whm-cpanel/help4-disk-usage-cpanel-whm-whmcs-disk-inode-reports/

The repository companion guide is in [`docs/usage-guide.md`](docs/usage-guide.md). Use the article for plain-language product and workflow explanation, and use this README for the current release version, install commands, and security notes.

## Requirements

### cPanel & WHM Plugin

- cPanel & WHM with the Jupiter theme.
- Root shell access for install.
- Perl with common core modules: `File::Path`, `File::Spec`, `Cwd`, `Fcntl`, `Encode`, `JSON::PP`, `POSIX`, `Sys::Hostname`.
- `/usr/local/cpanel/bin/register_appconfig`
- `/usr/local/cpanel/scripts/install_plugin`
- `/usr/local/cpanel/scripts/uninstall_plugin`

### WHMCS Addon

WHMCS/PHP/database/transport requirements belong to the [canonical installation guide](https://github.com/Help4Network/help4-disk-usage-whmcs/blob/main/docs/install.md). Install this repository's native plugin on each managed cPanel server; the separate WHMCS addon is optional and is installed on the WHMCS host. Plesk requires its own native panel extension, not this cPanel package.

## Build a Release

```bash
./scripts/package.sh
```

Output:

```text
outputs/help4-disk-usage-<version>.tar.gz
```

The tarball contains the native WHM/cPanel plugin, docs, native tests, and packaging metadata. WHMCS addon source, ZIP packaging, and addon tests are owned by the [separate repository](https://github.com/Help4Network/help4-disk-usage-whmcs); this repository does not publish WHMCS addon artifacts.

`scripts/package.sh` uses `git archive HEAD`, not the working tree. Until extraction edits are committed, its output still represents the old committed source and may contain the embedded addon; it is not the extraction candidate. Do not infer package separation from a build of an unchanged `HEAD`.

CI runs shell and Perl syntax checks, native scanner/lifecycle/security-boundary regressions, the native separation regression, synthetic browser workflows, and native release packaging on pushes and pull requests. Version-tag pushes publish only the native install tarball and its checksum to this repository's GitHub Releases. Publication and installed-system acceptance remain separate gates.

## Install on a cPanel Server

Upload the release tarball to the cPanel server and run:

```bash
tar -xzf help4-disk-usage-1.0.1.tar.gz
cd help4-disk-usage-1.0.1
sudo ./install.sh
```

The installer:

1. Verifies it is running as root on a cPanel server.
2. Installs the scanner under `/usr/local/cpanel/3rdparty/help4-disk-usage/`.
3. Installs the WHM CGI under `/usr/local/cpanel/whostmgr/docroot/cgi/help4_disk_usage/`.
4. Installs the WHM Template Toolkit wrapper under `/usr/local/cpanel/whostmgr/docroot/templates/help4_disk_usage/` so the dashboard stays inside WHM's normal navigation shell.
5. Registers WHM AppConfig from `/var/cpanel/apps/help4_disk_usage.conf`.
6. Installs the cPanel Jupiter plugin icon from `packaging/install.json`.
7. Adds `/etc/cron.d/help4-disk-usage` for background refresh every six hours.
8. Creates `/var/cpanel/help4-disk-usage/config.json` for scan limits, display-name override, footer prefix, release URL, and update manifest URL.
9. Creates `/var/cpanel/help4-disk-usage/locks/scan.lock` so foreground scans run one at a time.
10. Writes `/var/cpanel/help4-disk-usage/install.json` with the installed version and release channel.

**1.0.2 candidate only:** Keep settings edits paused during installation. Preflight and installation require an existing `config.json` to be a readable UTF-8 JSON object no larger than 2 MiB. The installer also checks the size after formatting, before replacement. If a check fails, inspect and correct the file before retrying. Only a missing file starts with fresh defaults.

Git tags and checksummed release archives are the default rollback source. The installer does not create filesystem snapshots unless `HELP4_DU_BACKUP_DIR` is explicitly set.

## Updates

Installed cPanel servers include:

```text
/usr/local/cpanel/3rdparty/help4-disk-usage/bin/help4-disk-usage-update
```

The updater reads the configured update manifest, compares the published version with the installed scanner, and avoids downloading the package when a check already proves the server is current. Apply operations require the manifest's SHA-256 digest to match the downloaded package before extraction. Roll back by reinstalling a prior immutable tag; automatic filesystem snapshots are disabled by default.

Manual check:

```bash
sudo /usr/local/cpanel/3rdparty/help4-disk-usage/bin/help4-disk-usage-update --check
```

Manual update:

```bash
sudo /usr/local/cpanel/3rdparty/help4-disk-usage/bin/help4-disk-usage-update --apply
```

WHM root users can use **Help4 Disk Usage > Repository Updates** to check or apply the configured release. The update manifest URL and fallback release URL are stored in `/var/cpanel/help4-disk-usage/config.json`.

The default update manifest is:

```text
https://raw.githubusercontent.com/Help4Network/help4-disk-usage/main/update.json
```

The manifest publishes `version`, immutable `package_url`, required `sha256`, and optional `release_notes_url`. Update URLs must use HTTPS and may not contain embedded credentials. A check reads only the small manifest when it already contains a version; it downloads the package only when an apply or fallback inspection is needed.

Multi-server rollout notes are in [`docs/rollout.md`](docs/rollout.md).

A Git pull updates a source checkout only; it is not a deployed update of installed cPanel files or the WHMCS addon. Use the appropriate verified release and installation procedure for each component. Changing the WHMCS package source does not require a native plugin update, reinstall, removal, rename, or version/channel change.

## Uninstall from a cPanel Server

```bash
sudo ./uninstall.sh --check
sudo ./uninstall.sh
```

Use a reviewed, checksum-verified release checkout and finish pending/active scans before removal. `--check` is read-only: it requires Linux/root and applies the bounded ownership/no-follow path audit to the nine managed tree/integration targets before any backup, native hook or deletion. Unsafe types, writable ancestors, foreign owners, hard links or inspection limits refuse removal without repairing permissions. Cache/log data and customer homes are not traversed by this removal audit. Unlike install readiness, removal does not require a currently supported OS or the installer dependencies; retiring an old installation still needs safe paths.

The uninstaller refuses while the default scanner mutex is busy, then holds that same advisory mutex in its parent through optional explicitly requested copies, native hooks and deletion. It neither cancels scans nor waits for an active scanner to finish. The read-only check briefly acquires/releases the mutex and labels its result as a snapshot; apply checks again. A missing mutex with any installed integration refuses; quiesce launch sources and repair through an identified reviewed installer before retrying, rather than creating an arbitrary replacement lock.

The guarded runner calls cPanel `uninstall_plugin` when available, unregisters WHM AppConfig, and removes plugin runtime files. A failing native hook stops subsequent steps instead of continuing deletion. Native hooks can have partial effects before failure; this is not atomic rollback, continuously protected paths, native registry-cleanup certification, protection from concurrent installers or parent-process death. Do not run lifecycle operations concurrently, and quiesce launch sources: a loaded process paused before mutex admission is not canceled or accounted for by this guard. Resolve failures and use an identified prior Git release for recovery before retrying.

Scan cache data in `/var/cpanel/help4-disk-usage` and the scan log are intentionally retained so operators can decide whether to retain or delete history. Cache contents are not traversed; only fixed mutex/ancestor metadata is checked. Set `HELP4_DU_BACKUP_DIR` only when an explicit filesystem snapshot is required. `perl tests/uninstall_safety.pl` checks synthetic metadata and an offline root/preflight/mutex/vendor-hook transport; only allowlisted fixture paths undergo real removal/copy. `perl tests/uninstall_lock.pl` uses real advisory locks and child processes for contention, descriptor inheritance, unsafe paths, expiry and cleanup. `perl tests/uninstall_runner.pl` executes the guarded runner against private rebased paths and real locks, with controlled native-hook probes. Its owner/anchor/OS bootstrap is not native root/cPanel verification. Linux/root native lifecycle verification remains required before stable promotion.

## Install the WHMCS Addon

Use the [canonical WHMCS installation guide](https://github.com/Help4Network/help4-disk-usage-whmcs/blob/main/docs/install.md) for release selection, checksum verification, installation on the WHMCS host, requirements, role configuration, and first-run checks. Use its [cPanel integration guide](https://github.com/Help4Network/help4-disk-usage-whmcs/blob/main/docs/cpanel.md) for cPanel server preparation, host-key pinning, and bounded syncs. The native cPanel/WHM plugin remains required on every managed cPanel server.

The existing addon identity remains `help4_disk_usage`, installed at `modules/addons/help4_disk_usage`; the client route remains `index.php?m=help4_disk_usage`. Existing reporting tables keep their names and data:

```text
mod_help4_disk_usage_servers
mod_help4_disk_usage_accounts
mod_help4_disk_usage_events
```

Do not create a second addon identity or rename/drop the `mod_help4_disk_usage_*` tables when changing the package source. The local [`docs/whmcs-integration.md`](docs/whmcs-integration.md) records the repository boundary and links to the canonical guides.

## Upgrade the WHMCS Addon

Follow the canonical [install and upgrade procedure](https://github.com/Help4Network/help4-disk-usage-whmcs/blob/main/docs/install.md) using a verified immutable addon release. Update the existing addon in place, retaining its identity, settings, role access, report history, and tables. Do not deactivate the addon or drop/rename its tables merely to switch package source. Do not uninstall, rename, or reinstall the native panel plugin for this repository separation.

Retain the previous immutable addon ZIP and checksum for rollback; do not create filesystem snapshots for this source change. A Git pull is not a deployed addon update. Confirm the installed module version, admin views/health widget, mapped client scope, and a bounded cPanel Check/Sync after an explicitly authorized installation. Extraction alone is not deployment or acceptance.

## WHMCS Deployment Workflow

The following cPanel-specific workflow is operated by the separate addon, not code shipped in this native package. Its [canonical cPanel guide](https://github.com/Help4Network/help4-disk-usage-whmcs/blob/main/docs/cpanel.md) owns current behavior and requirements for this adapter; do not apply these cPanel commands or manifest URLs to Plesk. Keep native package/manifest URLs pointed at this project's native releases and `update.json`, not an addon ZIP.

WHMCS admins also get a **Help4 Disk Usage Health** widget on the WHMCS admin home dashboard. It shows health counts, the highest-priority cPanel server rows, and a direct link to the full health page.

Open **Addons > Help4 Disk Usage > Server Health** for the full support/admin operations view.

Server Health shows:

- Healthy, attention, stale, error, not checked, not synced, and disabled server counts.
- Last scan age and scanned account coverage.
- Bad/check finding counts per server.
- Last error text from deploy/check/sync.
- Next-step guidance for each server.
- Check, Deploy, and Sync actions for eligible cPanel/WHM server records.

Open **Addons > Help4 Disk Usage > Servers & Deploy** for the install/sync workflow.

For each cPanel server, WHMCS provides:

- **Check**: verifies expected plugin files exist and compares installed/available versions from the configured update manifest.
- **Deploy**: downloads the package named by the update manifest, verifies its SHA-256 digest, and runs `install.sh`.
- **Update**: runs the cPanel-side updater when present, or falls back to the checksummed installer for older installs.
- **Sync**: runs a bounded scanner command and imports JSON summaries into WHMCS.

One-click actions require:

- PHP `ssh2` or WHMCS-bundled phpseclib 2/3 in the WHMCS PHP runtime.
- A WHMCS server record with a decryptable root/admin SSH password.
- SSH access from WHMCS to the cPanel server.
- A verified SSH host fingerprint mapped by server ID, hostname, or IP.

The addon uses its **Default SSH Port** setting for SSH. It does not use the WHMCS server record port, because cPanel server records commonly store the WHM/API port such as `2087`. Remote actions fail closed when no matching host fingerprint exists unless an administrator deliberately enables the unsafe compatibility override.

The first blocked connection reports the negotiated fingerprint without authenticating. Verify it against the server console, for example with `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub -E sha256`, then enter JSON such as:

```json
{
  "6": "SHA256:verified-fingerprint-from-server-console"
}
```

An unexpected key on an existing target is a stop condition for that target's Check/Deploy/Update/Sync actions. Preserve existing trust, leave **Allow Unpinned SSH** off, and independently verify the exact endpoint, port, host-key algorithm and authorized rotation/rebuild before changing its pin. A TLS certificate or another server's successful probe does not establish this target's SSH identity. The [rollout host-identity gate](docs/rollout.md#ssh-host-identity-gate) explains the required evidence and approval.

If SSH automation is unavailable, upload a verified release tarball and use the normal cPanel-server install steps.

## WHMCS Customer Reporting

Service mapping, customer entitlement checks, and the WHMCS client template are now owned and tested in the [canonical addon repository](https://github.com/Help4Network/help4-disk-usage-whmcs). The cPanel mapping described here is not a Plesk acceptance claim.

When WHMCS syncs scan JSON, it maps cPanel accounts to WHMCS services by:

- `tblhosting.server` = WHMCS server ID
- `tblhosting.username` = cPanel username

Mapped rows become visible to logged-in customers at:

```text
index.php?m=help4_disk_usage
```

Customers see only their own mapped services and support-safe remediation hints.

## Remove the WHMCS Addon

Removal is a separate operator decision, not a migration step. Follow the canonical [installation/removal guide](https://github.com/Help4Network/help4-disk-usage-whmcs/blob/main/docs/install.md). Removing the WHMCS addon does not uninstall the native cPanel/WHM plugin, and report tables/history must not be dropped as part of changing repositories.

## Scanner CLI

Examples:

```bash
/usr/local/cpanel/3rdparty/help4-disk-usage/bin/help4-disk-usage-scan --scope all --write-cache
/usr/local/cpanel/3rdparty/help4-disk-usage/bin/help4-disk-usage-scan --scope owner --owner reselleruser --write-cache
/usr/local/cpanel/3rdparty/help4-disk-usage/bin/help4-disk-usage-scan --scope account --account accountuser --write-cache
```

Useful environment overrides:

```bash
HELP4_DU_MAX_SECONDS=120
HELP4_DU_TOP=50
HELP4_DU_LARGE_MB=250
HELP4_DU_STALE_DAYS=365
HELP4_DU_CACHE_DIR=/var/cpanel/help4-disk-usage
HELP4_DU_LOCK_DIR=/var/cpanel/help4-disk-usage/locks
```

## Scan Limits and Anti-Spam Controls

Help4 Disk Usage is designed so refresh buttons cannot pile up expensive scans.

Defaults:

```json
{
  "whm_scan_max_seconds": 90,
  "cpanel_refreshes_per_hour": 3,
  "cpanel_min_interval_seconds": 300,
  "cpanel_scan_max_seconds": 60,
  "display_name": "Disk Usage Audit",
  "credit_prefix": "Built by",
  "scan_lock_dir": "/var/cpanel/help4-disk-usage/locks",
  "update_manifest_url": "https://raw.githubusercontent.com/Help4Network/help4-disk-usage/main/update.json",
  "package_overrides": {}
}
```

Root can edit these in WHM under **Help4 Disk Usage > Scan Limits**. The display name and footer prefix are intentionally customizable so hosts can match their support portal, but every page keeps the small linked `Help4 Network` builder byline.

Controls:

- `scan_lock_dir`: fixed at `/var/cpanel/help4-disk-usage/locks` for installed integrations. The root-owned `scan.lock` is mode `0644`: account users open it read-only to acquire an advisory lock, not to write storage outside their quota. WHM, cPanel, cron, and WHMCS use this same inode, held through cache publication. The WHM field is read-only; upgrades normalize older custom paths. Keep this lock on a local filesystem with Linux `flock` support.
- `whm_scan_max_seconds`: whole-run runtime cap for WHM-triggered scans.
- `cpanel_refreshes_per_hour`: account-level hourly refresh cap for cPanel users.
- `cpanel_min_interval_seconds`: minimum time between cPanel user refreshes.
- `cpanel_scan_max_seconds`: whole-run runtime cap for cPanel user scans.
- `package_overrides`: optional per-package cPanel limits.

Package override example:

```json
{
  "premium-hosting": {
    "cpanel_refreshes_per_hour": 6,
    "cpanel_min_interval_seconds": 120,
    "cpanel_scan_max_seconds": 90
  },
  "starter-hosting": {
    "cpanel_refreshes_per_hour": 2,
    "cpanel_min_interval_seconds": 900,
    "cpanel_scan_max_seconds": 45
  }
}
```

cPanel user throttle state is stored under the account's own `.cpanel/help4-disk-usage/rate.json`. It does not grant cross-account visibility. This is a cooperative UI control: an account with shell/code execution can alter its own state or run its own traversal. Use CloudLinux LVE, cgroups, process/I/O limits, or an equivalent hosting policy for hard resource isolation. The plugin is not an OS quota enforcement service.

Every account traversal also has memory/work safety limits, independent of refresh policy:

| Limit | Default | CLI / environment |
| --- | ---: | --- |
| Entries observed, including the home inode | 500,000 | `--max-entries` / `HELP4_DU_MAX_ENTRIES` |
| Child directories entered | 25,000 | `--max-dirs` / `HELP4_DU_MAX_DIRS` |
| Directory depth | 64 | `--max-depth` / `HELP4_DU_MAX_DEPTH` |
| Retained directory-key bytes | 8 MiB | `--max-path-bytes` / `HELP4_DU_MAX_PATH_BYTES` |
| Individual relative path | 4,096 bytes | fixed |
| Retained offender rows | 25 | `--top` / `HELP4_DU_TOP` |

These advanced scanner limits are not package overrides in the WHM UI. The scanner streams directory entries and keeps bounded top-N file candidates. On a timeout, safety limit, unreadable directory, or detected replacement race, it publishes `scan_complete=false`, `errors`, and a `limit_reason` when applicable. Disk/inode totals are lower bounds, not quota totals. Growth is suppressed unless both snapshots are complete. Direct-directory rankings count **direct regular-file children**; 1.0.0 also includes separately labeled recursive tree bytes/entries. Trees overlap, so do not sum parent and child rows. Interrupted branches and their ancestors can be absent from tree rankings. Inode totals count observed entries, not deduplicated hard links. Disk totals use logical file sizes, not allocated blocks, filesystem quotas, database storage outside the home, or a consistent snapshot of an actively changing filesystem.

The runtime alarm bounds traversal; sorting a bounded directory set and cache serialization follow afterward. Blocking kernel I/O is not an absolute wall-clock guarantee. Cron runs at reduced CPU/I/O priority, suppresses JSON on stdout, and rotates its root-only diagnostic log weekly or at the next logrotate run after exceeding 1 MiB, retaining four rotations.

When a whole-server scan reaches its budget, the scanner writes the completed account caches, reports `accounts_remaining`, and rotates the oldest or missing cache to the front on the next run. This prevents the first accounts alphabetically from monopolizing every bounded scan.

## Security Model

Native controls are tested here. WHMCS-specific controls below describe the cPanel integration and are maintained and tested in the [standalone addon repository](https://github.com/Help4Network/help4-disk-usage-whmcs); they are not native package test coverage or new Plesk acceptance.

- Root WHM users see all accounts.
- WHM resellers see only owned accounts.
- cPanel users see only their own account.
- cPanel customer output renders relative paths only.
- Scanner opens child directories relative to held directory descriptors with `O_NOFOLLOW`, checks inode/device identity, and never reads file contents.
- Scanner prunes `virtfs`, `.cagefs`, and `.trash`.
- Scanner does not cross filesystem device boundaries from account home.
- GUI-triggered scans use a shared non-blocking lock.
- cPanel user refreshes are throttled by account and can be package-specific.
- WHM and cPanel state-changing actions require POST plus a short-lived nonce.
- Cleanup is not automated.
- WHMCS stores summaries and hints, not destructive cleanup commands.
- WHMCS deploy/check/update/sync POST actions are restricted to WHMCS server records whose module type is cPanel/WHM-like.
- WHMCS SSH actions verify a configured SHA-256 host fingerprint before password authentication unless the explicit unsafe override is enabled.
- WHMCS remote commands require a verified exit marker, have a bounded execution timeout, and cap captured output at 16 MiB.
- Update apply and bootstrap deployment require HTTPS plus a manifest SHA-256 match before extraction.
- WHMCS strips absolute scanner paths before storing support summary lists.
- WHMCS client reports re-check a unique Active/Suspended service, service ID, server, username, logged-in client, and scan date versus service registration before rendering each row.
- JSON cache files should not be made web-accessible.

See [SECURITY.md](SECURITY.md) for disclosure guidance and [the October shared-hosting review](docs/shared-hosting-security-2026-10.md) for scope, regression coverage, and residual risks. No security audit establishes perfect isolation or a market-leading performance claim.

## Performance Model

Help4 Disk Usage avoids a slow, stale page-load scan pattern:

- background scans via cron
- bounded foreground refreshes
- oldest-cache-first incremental rotation
- shared scan locking
- per-account cPanel refresh throttles
- per-account JSON cache
- atomic cache writes
- explicit scan-complete flags
- explicit remaining-account and full-scope-complete metadata
- visible timestamps
- top-N offender lists
- WHMCS sync limits for staged rollout
- checksum-verified update checks before release pulls

The updater compares scanner runtime version with `install.json`, which is written only after registration and installation complete. A missing or mismatched record sets `installation_incomplete=true`; when the configured release matches that runtime, `--apply` repairs the same version without `--force`. Success requires both readbacks to agree. This detects interrupted installation, not a transaction across every plugin file or independent file-integrity verification. It does not automatically downgrade a newer runtime to an older channel.

## Screenshots

Public dummy-fixture screenshot deliverables are generated in:

```text
outputs/screenshots/
```

Expected set:

- WHM root dashboard.
- cPanel account report.
- WHMCS deployment and reporting.
- WHMCS admin-home health widget.
- WHMCS server health.
- WHMCS client report.

Public screenshots are generated entirely from dummy fixtures. Live authenticated screenshots and raw live HTML are engineering evidence only and must not be placed in public tutorial packages.

The existing WHMCS illustrations remain valid synthetic tutorial/marketing assets. They do not mean this repository still ships the addon or prove current native or standalone-addon acceptance.

With Node.js, Playwright, `zip`, and `rg` available, rebuild the privacy-checked tutorial bundle with:

```bash
./scripts/build-tutorial-pack.sh
```

## Genie Validation

The dated observations below are retained historical evidence. Repository extraction does not revalidate these deployments or establish new native, WHMCS, or Plesk acceptance.

Genie was the first live target.

The original validation used cPanel 136.0 build 24 and checked:

- WHM AppConfig registration.
- cPanel Jupiter dynamicUI registration.
- WHM root render.
- cPanel account render for a real account identity, omitted from public artifacts.
- cPanel output without raw JSON or absolute `/home/` path leakage.
- Bounded sample scans without timeout.
- Cron installed.

Earlier verification on **2026-10-06** covered release **0.3.9** on Genie, dolce01, gohoster02, and the WHMCS addon. All three cPanel nodes remained at **11.138.0.12**, with unchanged boot IDs and no automatic snapshots. Authenticated Genie browser tests confirmed native WHM/Jupiter navigation, one refresh POST, two read-only reloads, and mobile layout without overflow or console errors. The large account scan hit the 500,000-entry cap after 46 seconds with zero scan errors; it correctly showed incomplete coverage instead of implying a full quota result.

The deployed WHMCS PHP runtime rendered its five admin views and health widget; real-database checks covered seven clients and nine visible reports. Invalid CSRF input was rejected without a remote action, and anonymous client HTTP access required login. Fleet Check/Sync passed in two-account smoke batches; their health rows remain **partial**, not proof of complete account coverage. See [the dated assessment](docs/shared-hosting-security-2026-10.md) for tested boundaries and remaining risks.

The live rollout used Genie as the first validation target, followed by gohoster02 and dolce01 after the Genie and WHMCS review gates passed. Operators should still use the immutable-release, staged-limit, and verification gates in [`docs/rollout.md`](docs/rollout.md) for every environment.

### 1.0.0 Verification: 2026-10-07

- Genie authenticated cPanel browser checks proved both file-to-containing-directory and directory-to-itself File Manager navigation, preserving the native session and report tab. JSON export, recursive ranks, live search, one refresh POST, two read-only reloads and 390-pixel mobile layout passed with no relevant console or LiveAPI errors. Authenticated WHM root drill-down and return navigation passed in the native shell.
- Genie, dolce01 and gohoster02 now run 1.0.0 with consistent completed-install readback. Checksummed archives, bundled-Perl race/lock/cap/tree regressions, private cache/lock permissions, native registrations and bounded sample scans passed. cPanel remained 11.138.0.12 and boot IDs did not change; no snapshots were created. Positive reseller ownership rendering was checked on dolce01 through the trusted CLI controller, not a reseller browser session. The other nodes have no reseller owner to exercise.
- The production WHMCS addon runs 1.0.0. Its additive report migration passed twice; five admin views, account detail, the health widget and the native Smarty customer template rendered. Real-database checks covered seven clients and eleven currently entitled rows, with zero anonymous rows. Pinned Check/Sync passed for all three nodes; six detailed reports were stored. Health remains partial because validation uses two-account/15-second smoke batches, not exhaustive fleet scans. Authenticated WHMCS admin/client browser-role matrices remain outside this verification.
- Local tests plus CI/release gates cover file navigation, escaping/formula-safe exports, recursive ranks, refresh lifecycle, WHMCS entitlement, update integrity and synthetic desktop/mobile interactions. Public screenshots are dummy-data illustrations, never raw authenticated captures. This is functional/security-regression evidence, not independent certification or a comparative performance benchmark.

The operating sequence and remaining limits are in [`docs/file-workflows.md`](docs/file-workflows.md).

### 1.0.1 Verification: 2026-10-08

- Genie, dolce01 and gohoster02 run the exact checksummed 1.0.1 tagged source, with matching scanner/completed-install versions and a current public update channel. Existing policy settings and backup counts were preserved. cPanel was already **11.138.0.13** at preflight and stayed there; boot IDs did not change. Recovery packages came from verified 1.0.0 Git releases, not new filesystem snapshots.
- Authenticated Genie checks confirm Jupiter's Files launch, native header/sidebar/footer and one HTML document. File rows open their containing directory and tree rows open themselves in native File Manager, with the same authenticated session and a separate report tab. Clear-path-search restores the input focus. The final account refresh completed in **27 seconds**, with **zero scan errors**, and two reloads preserved its timestamp without another scan. The **500,000-entry cap** correctly remains visible as incomplete coverage, not a full quota result.
- Authenticated WHM root checks confirm the normal left menu and right-hand content. Account detail survives a rescan, and returning to the list retains its search/sort. The bounded 90-second account rescan correctly reported partial timeout coverage with zero scan errors. Legacy reserved-system/root-home reports are excluded. All three nodes passed native controller, account-cache, shared-lock, tenant-write-denial and bundled-Perl regressions. Positive reseller ownership rendering was checked on dolce01 through the trusted controller, not a reseller browser session.
- The installed WHMCS addon is 1.0.1. Five native admin views, account detail and the health widget rendered; real-database checks covered seven clients and eleven currently entitled rows with zero anonymous rows. Host-key-pinned Check/Sync passed for all three nodes. Their health is **partial** because this validation uses two-account/15-second smoke batches; it does not establish exhaustive fleet health or a browser-role matrix.
- Local and GitHub CI/release tests passed, including isolated desktop/390-pixel-mobile interactions and request/security boundaries. This turn's authenticated Chrome viewport override did not take effect, so native mobile revalidation is not claimed. One non-fatal `shadowRoot` exception from Jupiter's own deferred master script appeared during native navigation; no plugin parse/LiveAPI error was observed, and cPanel core scripts were not modified. These are bounded functional/regression checks, not independent security certification or a market-speed comparison.

## Marketing Notes

Positioning:

> Help4 Disk Usage gives hosting teams fast, support-ready disk and inode reports for WHM, cPanel, and WHMCS.

Primary value:

- Fewer blind quota conversations.
- Faster support triage.
- Clear customer-facing cleanup hints.
- Better visibility into cache, logs, backups, mail, uploads, temp files, and inode-heavy trees.
- Fresh timestamps instead of mystery cached data.

Audience:

- Shared hosting providers.
- Managed WordPress hosts.
- WHMCS-based hosting companies.
- cPanel server operators.
- Agencies managing many cPanel accounts.

## Compatibility Notes

This native package follows public cPanel module conventions. The separately distributed WHMCS addon follows its own module conventions:

- WHM registration uses AppConfig.
- cPanel interface registration uses `install.json`.
- cPanel Jupiter links target a `*.live.pl` page.
- WHM plugin files are installed below `whostmgr/docroot/cgi`.
- WHM output uses cPanel's bundled Perl and `master_templates/master.tmpl`, preserving the normal left navigation and right-side content area.
- Runtime code is stored below `/usr/local/cpanel/3rdparty/help4-disk-usage`.
- The [separate WHMCS integration](https://github.com/Help4Network/help4-disk-usage-whmcs) retains the addon module path `modules/addons/help4_disk_usage`.
- WHMCS admin output uses the addon module `_output` function.
- WHMCS client output uses `_clientarea`.
- WHMCS hooks live in `hooks.php`.

References:

- [WHMCS Addon Modules](https://developers.whmcs.com/addon-modules/)
- [WHMCS Addon Configuration](https://developers.whmcs.com/addon-modules/configuration/)
- [WHMCS Addon Installation & Uninstallation](https://developers.whmcs.com/addon-modules/installation-uninstallation/)
- [WHMCS Addon Upgrades](https://developers.whmcs.com/addon-modules/upgrades/)
- [WHMCS Admin Area Output](https://developers.whmcs.com/addon-modules/admin-area-output/)
- [WHMCS Client Area Output](https://developers.whmcs.com/addon-modules/client-area-output/)
- [WHMCS Module Hooks](https://developers.whmcs.com/hooks/module-hooks/)
- [cPanel WHM AppConfig Configuration](https://api.docs.cpanel.net/guides/guide-to-whm-plugins/guide-to-whm-plugins-appconfig-configuration-file)
- [cPanel WHM Plugin Interfaces](https://api.docs.cpanel.net/guides/guide-to-whm-plugins/guide-to-whm-plugins-plugin-files/guide-to-whm-plugins-interfaces/)
- [cPanel WHM Plugin Files](https://api.docs.cpanel.net/guides/guide-to-whm-plugins/guide-to-whm-plugins-plugin-files/)
- [cPanel Plugin Installation](https://api.docs.cpanel.net/guides/guide-to-cpanel-plugins/guide-to-cpanel-plugins-add-plugins)

## Tests

Run native scanner, security-boundary, backup-policy, separation, and branding/update contract regressions:

```bash
./tests/smoke_scanner.sh
perl tests/uninstall_safety.pl
perl tests/uninstall_lock.pl
perl tests/uninstall_runner.pl
./tests/security_boundaries.sh
./tests/backup_policy.sh
HELP4_DU_PREPUBLICATION_MANIFEST=1 ./tests/branding_update_contract.sh
./tests/request_security.sh
perl tests/native_separation.pl
```

`HELP4_DU_PREPUBLICATION_MANIFEST=1` allows the candidate scanner version to differ from the unchanged published update channel; native manifest digest checks still run. Omit it when checking version parity for a published release. The separation test checks working-tree files, native build/install paths, and CI/release wiring without packaging the old `HEAD`.

WHMCS tenant-isolation, SSH pin/output-cap, and addon package regressions now belong to the [canonical addon repository](https://github.com/Help4Network/help4-disk-usage-whmcs), not this native suite. Test results here do not establish the deployed WHMCS framework, database, roles, transport, or Plesk acceptance.

Run syntax checks:

```bash
perl -c src/bin/help4-disk-usage-scan
perl -c src/whm/index.cgi
PERL5LIB=tests/lib perl -c src/cpanel/index.live.pl
perl -c tests/native_separation.pl
bash -n scripts/package.sh
bash -n tests/backup_policy.sh
bash -n tests/branding_update_contract.sh
```

## License

MIT License. Use it, modify it, ship it, include it in hosting stacks, and package it with commercial products. Keep the Help4 credit visible.
