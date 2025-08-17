#! /bin/bash

BACKUP_SERVER="stas@192.168.2.5"
REMOTE_DIR="/home/stas/backup/$(hostname)"
SSH_KEY="$HOME/.ssh/claster_key"

# Получаем список резервных копий
echo "Список доступных резервных копий:"
ssh -i "$SSH_KEY" "$BACKUP_SERVER" "ls -1tr $REMOTE_DIR/backup_*"

read -p "Введите название резервной копии для восстановления: " BACKUP_NAME

# Подтверждение
read -p "Вы уверены, что хотите восстановить данные из "$BACKUP_NAME"? Это перезапишет ваши текущие файлы! (y/n): " CONFIRM
if [[ "$CONFIRM" != "y" ]]; then
    echo "Восстановление отменено."
    exit 1
fi

# Восстановление через rsync
rsync -avz -e "ssh -i "$SSH_KEY"" ""$BACKUP_SERVER":"$REMOTE_DIR"/"$BACKUP_NAME"/" ""$HOME"/"

echo "Восстановление завершено."
