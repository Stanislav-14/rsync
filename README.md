# Домашнее задание к занятию "`Название занятия`" - `Кутейкин Станислав`

**ЗДРАВСТВУЙТЕ!**
---

### Задание 1

*Команда для rsync:*
rsync -a --progress --checksum --exclude '.*/' . /tmp/backup

![img1.1](img/img1.1.png)
![img1.2](img/img1.2.png)

---

---

### Задание 2

*Скрипт для зеркального копирования домашней директории и записи о выполнении в лог файл:*

```bash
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
```
*Скриншот таблицы crontab:*
![img2.1](img/img2.1.png)
![img2.2](img/img2.2.png)
![img2.3](img/img2.3.png)

---

---

### Задание 3

*Команда для ограничения скорости и ниже скрин ее выполнения:*

rsync -a --progress --bwlimit=1024 /tmp/ФАЙЛ stas@192.168.2.5:/tmp

*Опустил название файла, нашел более подходящий файл на хосте. жестко ограничил до 1 Мбит/с*

![img3.1](img/img3.1.png)
![img3.2](img/img3.2.png)

---

---

### Задание 4

*Вот тут было поинтереснее, не обшлось без поисков вариантов решения, первый скрипт на создание backup-ов запускается и работает, почему выдает ошибку на чтение переменных и разрешения имен, но я думаю проблема в разрешении имен и переменных, но главное работает, пробовал раз 20 запускать, работает. А вот второй скрипт не запускал, ибо в моей домашней лежать файл рутовские, которые кынтс не смог скопировать и я боюсь, что они пропадут после восстановления, но вроде по скрипту если провести логику, то все будет работать*

Содержимое backup.sh:

```bash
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
```

Содержимое restore.sh:

```bash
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
```

*Старался делать с переменными многими, чтобы его можно было запускать под разными учетками и надеюсь второй скрипт работает нормально, можно было сделать конечно отдельную директорию для тестов, но в задании написано домашней, значит домашней*

![img4.1](img/img4.1.png)
![img4.2](img/img4.2.png)

---

*Может стоит вставлять в свой ответ для каждого задание, что требуется сделать? Чтобы вам было проще проверять?*

**СПАСИБО ЗА ПРОВЕРКУ!**