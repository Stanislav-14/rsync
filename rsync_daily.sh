#! /bin/bash
log_file="/var/log/rsync.log"
date=$(date +"%Y-%m-%d %H:%M:%S")

if ! [[ -e "$log_file" ]]; then
  $(touch "$log_file")
fi

if rsync -ac --delete /home/stas/ /tmp/backup &> /dev/null; then
  echo ""$date": Complete sucsessful!" >> "$log_file"
else
  echo ""$date": Error" >> "$log_file"
fi
