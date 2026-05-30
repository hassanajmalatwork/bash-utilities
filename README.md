# bash-utilities

A small collection of Bash scripts I keep reaching for. Each one solves a
single, very common problem and tries to do it cleanly - real argument
handling, real error messages, sensible defaults.

Nothing here is particularly clever. The point is that they're polished
enough to drop into a server, a `~/bin`, or a cron job without surprising
you.

---

## What's in here

| Script                   | What it does                                                                |
|--------------------------|-----------------------------------------------------------------------------|
| `cleanup_temp.sh`        | Delete files older than N days from a directory (with a confirmation step). |
| `backup_folder.sh`       | Tar+gzip a folder into a timestamped archive.                               |
| `log_analyzer.sh`        | Pull top IPs, endpoints and status codes out of a web access log.           |
| `system_info.sh`         | Print a clean one-screen summary of the machine.                            |
| `git_quick_commit.sh`    | Stage, commit with a timestamped message, and push - for personal repos.    |

Sample output for each lives in [`examples/`](examples/).

---

## Getting started

Clone and make them executable:

```bash
git clone https://github.com/<you>/bash-utilities.git
cd bash-utilities
chmod +x scripts/*.sh
```

Then call them directly:

```bash
./scripts/system_info.sh
./scripts/backup_folder.sh ~/projects/notes
```

If you use them often, drop them on your PATH:

```bash
ln -s "$PWD/scripts/system_info.sh"      ~/bin/sysinfo
ln -s "$PWD/scripts/git_quick_commit.sh" ~/bin/qcommit
```

---

## The scripts

### `cleanup_temp.sh`

Deletes regular files older than N days from a directory. Prompts before
doing anything destructive; pass `-y` to skip the prompt if you're calling
it from cron.

```
./scripts/cleanup_temp.sh <directory> [days]
./scripts/cleanup_temp.sh -y /var/cache/myapp 90
```

- Default age threshold: 30 days.
- Only touches regular files - directories, symlinks, and special files
  are left alone.
- Shows the first 5 candidates plus a count before deleting.

See [`examples/cleanup_temp.output.txt`](examples/cleanup_temp.output.txt).

### `backup_folder.sh`

Creates a `tar.gz` archive of a folder, named with an ISO-style timestamp.

```
./scripts/backup_folder.sh <source-dir> [dest-dir]
```

- Default destination is the parent of the source folder.
- Creates the destination if it doesn't exist.
- Output filename: `<basename>_YYYY-MM-DD_HHMMSS.tar.gz`.

See [`examples/backup_folder.output.txt`](examples/backup_folder.output.txt).

### `log_analyzer.sh`

Pulls quick stats out of a Combined / Common-format web access log (nginx,
apache, etc.):

- total request count
- top N client IPs
- top N requested endpoints
- status-code breakdown

```
./scripts/log_analyzer.sh <log-file> [top-n]
```

For gzipped logs:

```bash
zcat access.log.gz | ./scripts/log_analyzer.sh /dev/stdin
```

See [`examples/log_analyzer.output.txt`](examples/log_analyzer.output.txt).

### `system_info.sh`

Prints OS, kernel, CPU, memory, disk, and network info in a readable
layout. Designed for the "I just SSH'd into a box - what is this?" moment.

```
./scripts/system_info.sh
```

Linux is the primary target. Most fields work on macOS but the memory and
disk sections rely on Linux-style `/proc` and `/sys`.

See [`examples/system_info.output.txt`](examples/system_info.output.txt).

### `git_quick_commit.sh`

Stages every change, commits with a timestamped message, and pushes.
Strictly for personal / feature-branch work where the message doesn't
matter much - it explicitly refuses to run on `main` or `master`.

```
./scripts/git_quick_commit.sh [message]
./scripts/git_quick_commit.sh --no-push "wip: still debugging"
```

- Won't make empty commits.
- Sets `-u origin <branch>` automatically if the branch has no upstream.

See [`examples/git_quick_commit.output.txt`](examples/git_quick_commit.output.txt).

---

## Conventions

Every script in this repo follows the same shape:

- `#!/bin/bash` shebang.
- Header comment block: purpose, usage, arguments, examples, gotchas.
- `set -e` so an unexpected failure halts the script instead of plowing on.
- A usage message printed to `stderr` when required arguments are missing,
  with exit code `2`.
- `-h` / `--help` prints the header block.
- Informational output to `stdout`, errors to `stderr`.

If you add a script, copy that pattern.

---

## License

Public domain. Use it however you like.
