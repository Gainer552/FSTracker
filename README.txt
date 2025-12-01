                             FSTracker - README

INTRODUCTION

FSTracker is a lightweight, zero-dependency, real-time file system monitoring tool 
written entirely in Bash. It monitors a target directory (default: current 
directory) for any file creation, modification, or deletion events and displays 
detailed metadata in a live, color-coded, tabular format directly in the terminal.

This script is designed for cybersecurity professionals, incident responders, or sysadmins who require visibility into file system activity 
on machines where no external tooling can be used — such as airgapped, hardened, 
or constrained environments.

FEATURES

- Pure Bash — no dependencies beyond standard Linux tools (stat, sha256sum, file).
- Monitors for file creation, modification, deletion.
- Tracks and displays:
     - Timestamp of event.
     - Event type (CREATE, MODIFY, DELETE).
     - User responsible (file owner).
     - Permissions
     - File size.
     - MIME type (from file).
     - SHA256 hash (first 12 characters).
     - Full path.
- Color-coded terminal output for rapid human parsing.
- Works on any Linux system with coreutils.
- Supports recursive monitoring of entire directories.

USAGE

1. Make the script executable: chmod +x fstracker.txt

2. Run the script (replace /target/dir with the path you want to watch): ./fstracker.txt /target/dir

   If no directory is provided, it defaults to the current directory.

3. Output will stream live to your terminal in a clean, labeled format.

4. Press Ctrl+C to exit monitoring.

EXAMPLE OUTPUT

Time     | Event   | User      | Perms     | Size   | Type               | SHA256 (12)     | Path
--------------------------------------------------------------------------------------------------------------
14:27:01 | CREATE  | alice     | -rw-r--r-- | 0      | empty              | d41d8cd98f00    | /tmp/test.sh
14:27:03 | MODIFY  | alice     | -rw-r--r-- | 72     | ASCII text         | a1b2c3d4e5f6    | /tmp/test.sh
14:27:06 | DELETE  | alice     | --------- | -----  | [DELETED]          | ------------     | /tmp/test.sh

LIMITATIONS

- Since this is a pure Bash polling implementation, it checks for changes every
  few seconds (configurable in script). It does not detect microsecond-level events.
- The “User” displayed is inferred from the file's owner at time of change.
  Exact user attribution requires kernel-level auditing tools (e.g. auditd).
- Symlink traversal is not performed.
- No exclusion rules are implemented (e.g. skipping /proc, /sys, etc.)

MODIFICATION

To change the polling interval, open the script and modify the value of:
   INTERVAL=3

To limit the depth of directories or skip noisy system paths, apply find
filters in the main scanning loop.

RECOMMENDED USE CASES

- Tracking web shell drops in /var/www.
- Detecting persistence files in /etc, /lib/systemd.
- Monitoring sensitive config changes on embedded systems.
- Lightweight forensic acquisition prep (file hash logging).
- Security testing and behavioral observation in clean rooms.

LEGAL DISCLAIMER

This software is provided for educational and legitimate system monitoring 
purposes only. Unauthorized use of this tool to monitor, alter, or interfere 
with systems you do not own or have explicit permission to analyze may be 
illegal and subject to civil and/or criminal penalties in your jurisdiction.

By using this software, you agree that:

- You are operating it on systems you have legal access to
- You are solely responsible for any misuse or consequences
- The authors assume no liability for damage, data loss, or legal violations.