#!/usr/bin/expect -f

set TTL_DURATION [lindex $argv 0];

set timeout -1

spawn /data/utils/sbin/keystoreScripts/ltc.sh --enable-ttl

expect "*Continue? \(Y/N\):*" { send -- "Y\r" }
expect -exact "Y\r
How many days back from now should we keep data for? Enter number of days and press \[ENTER\]: " { send -- "$TTL_DURATION\r" }
expect eof
