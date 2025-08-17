#! /bin/bash

USER_HOME="$HOME"
BACKUP_SERVER="stas@192.168.2.5"
REMOTE_DIR="/home/stas/backup/"$(hostname)""
SSH_KEY=""$HOME"/.ssh/claster_key"
MAX_BACKUPS=5
DATE=$(date +'%Y-%m-%d_%H-%M-%S')
BACKUP_NAME="backup_"$DATE""

echo "Создаем резеврную копию: "$BACKUP_NAME""


# Создаем директорию и копирование с помощью rsync
ssh -i "$SSH_KEY" "$BACKUP_SERVER" "mkdir -p "$REMOTE_DIR""
rsync -avz --delete --link-dest=""$REMOTE_DIR"/latest" -e "ssh -i "$SSH_KEY"" ""$USER_HOME"/" ""$BACKUP_SERVER":"$REMOTE_DIR"/"$BACKUP_NAME"/"

# Обновляем ссылку на последнюю резервную копию
ssh -i "$SSH_KEY" "$BACKUP_SERVER" "rm -f $REMOTE_DIR/latest && ln -s $REMOTE_DIR/$BACKUP_NAME $REMOTE_DIR/latest"

# Удаление старых резервных копий, оставляем только последние 5
echo "Проверяем старые резервные копии..."
BACKUPS=$(ssh -i "$KEY" user@server "ls -1dt $DEST/backup-*")
COUNT=$(echo "$BACKUPS" | wc -l)

if [ "$COUNT" -gt "$MAX_BACKUPS" ]; then
    REMOVE=$(echo "$BACKUPS" | tail -n +$((MAX_BACKUPS+1)))
    echo "Удаляем старые резервные копии:"
    echo "$REMOVE"
    for b in $REMOVE; do
        ssh -i "$KEY" user@server "rm -rf '$b'"
    done
fi


# Удаляем старые резервные копии, оставляем только последние 5
ssh -i "$SSH_KEY" "$BACKUP_SERVER" "
cd $REMOTE_DIR
ls -1dt backup_* | head -n -$MAX_BACKUPS | xargs -r rm -rf
"

echo "Резервное копирование завершено."
