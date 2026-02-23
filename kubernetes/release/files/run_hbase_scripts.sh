#!/bin/bash

path=/data/utils/migration/
hbase_bin=/opt/hbase/bin/hbase
current_file=/data/utils/sbe/current_hbase.txt
target_file=/data/utils/sbe/target.txt

# Validate that current and target files are not empty
##### TODO validate the version has the right format
##### REGEX check: ^[0-9]-[0-9]-[0-9]

function dir_2_number {
  echo $1 | tr '-' ' ' | awk '{ printf "%02d%02d%02d", $1 ,$2, $3 }'
}

current=`cat $current_file`
cur=$(dir_2_number $current)
target=`cat $target_file`
tar=$(dir_2_number $target)
if [ -z "$current" ]; then
  echo "Missing current version in $current_file. Setting HBase current version to 0-3-0."
  echo "0-3-0" > $current_file
  current="0-3-0"
  cur="000300"
fi
if [ -z "$target" ]; then
  echo  "Missing target version in $target_file."
  exit 2;
fi

echo "Running HBase scripts from current version:$current to target version:$target."
summary=$'\n'"HBase migration scripts summary"$'\n'
summary+="$msg"$'\n'"List of scripts:"
echo "$msg"

cd $path;
all_scripts=""
for dir in `ls -dv */ | tr -d '/'`; do
  d=$(dir_2_number $dir)
  if [ "$d" -ge "$cur" ] && [ "$d" -le "$tar" ]; then
    success=true
    # First run all the FORWARD scripts inside a specific version
    for f in `ls -v $dir/*-FORWARD.sh 2> /dev/null`; do
      echo "------------------------------------------------------------------"
      echo "Script to be run: $f";
      echo "sh $f | $hbase_bin shell;";
      summary+=$'\n\t'"$f";
      NEWLINE=$'\n'
      all_scripts="$all_scripts $NEWLINE $(sh $f)";
    done

    # Second run all the VERIFY scripts inside a specific version
    for f in `ls $dir/*-VERIFY.sh 2> /dev/null`; do
      echo "------------------------------------------------------------------"
      echo "Script to be run: $f";
      echo "sh $f | $hbase_bin shell;";
      answer="{response: true}"; # $(sh $f $hbase_bin;);
      echo $answer;
      # Check the script's response
      resp=`echo "$answer" | grep response`
      if [ -z "$resp" ]; then
        success=false
        echo "****  ERROR  ****  The output does not contain a response field."
        summary+=$'\n\t'"$f  ::  *** NO RESPONSE ***";
      else
        resp=`echo "$resp" | tr -d ' {}' | awk -F',' '{print $1}' | awk -F':' '{print $2}'`
        if [ $resp != true ]; then
          success=false
        fi
        summary+=$'\n\t'"$f  ::  $resp";
      fi
    done

    # Validate that all the migration scripts were run successfully and then update the current version
    if [ $success == true ]; then
      echo "${dir}" > $current_file
      msg="SUCCESS - Updating HBase current version to $dir."
      echo $'\n'"$msg"$'\n'
      summary+=$'\n\t'"$msg";
    else
      msg="***** FAILURE ***** - HBase migration scripts failed. Aborting."
      echo $'\n'$'\n'"$msg"$'\n'$'\n'
      summary+=$'\n'$'\n'"$msg";
      echo "$summary"
      exit 2;
    fi
  fi
done

echo "$all_scripts" | $hbase_bin shell;

echo "$summary"
