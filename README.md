Disk Space Monitor

A Bash script that checks disk usage on every mounted filesystem, logs the result, and flags warnings or critical levels. It can optionally clean up old compressed logs when the root filesystem is critically full.

Features:

Checks all real filesystems (skips tmpfs, devtmpfs, and squashfs)
Configurable warning and critical thresholds
Timestamped log file
Optional cleanup of old .gz logs when / is critical
Safe to run from cron

Requirements:

Standard tools: df, awk, find
Root access (writes to /var/log)
Optional: mailutils and a configured mail relay for email alerts

Usage:

Sudo /usr/local/bin/filename.sh

