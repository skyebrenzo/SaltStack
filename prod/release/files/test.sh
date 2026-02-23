#!/bin/bash/

str="0-3-5/AC-2122-AC-2190-AC-2261-AC-2341-AC-2342-role-entitlement-changes-ROLLBACK.js"

shopt -s nocasematch;

if [[ $str =~ "rollback" ]]; then
  echo "Is a rollback script."
fi

shopt -u nocasematch;



if echo $str | grep -iq rollback; then
  echo "Rollback using grep";
fi
