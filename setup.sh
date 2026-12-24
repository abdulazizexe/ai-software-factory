#!/usr/bin/env bash
# Создаёт команду ботов в Orca. Запускать из чата первого бота (координатора):
#   bash setup.sh offer      карточки для разработчика и ревьюера
#   bash setup.sh offer all  карточки для всех ролей
#   bash setup.sh roles      записать роли уже созданным ботам
set -euo pipefail
cd "$(dirname "$0")"
bots="$HOME/.orca/bots"
orca="${ORCA_CLI_COMMAND:-orca}"

offer() {
  for name in "$@"; do
    if [ -d "$bots/$name" ]; then
      echo "$name: бот уже есть, пропускаю"
      continue
    fi
    # Третья строка файла роли - одно предложение о том, зачем нужен бот.
    "$orca" bot create --offer --name "$name" --purpose "$(sed -n 3p "roles/$name.md")"
  done
}

roles() {
  for file in roles/*.md; do
    name=$(basename "$file" .md)
    home="$bots/$name"
    if [ ! -d "$home" ]; then
      echo "$name: бота нет, пропускаю"
    elif [ -e "$home/SOUL.md.bak" ]; then
      echo "$name: роль уже записана, не трогаю"
    else
      cp "$home/SOUL.md" "$home/SOUL.md.bak"
      cp "$file" "$home/SOUL.md"
      echo "$name: роль записана, прежний текст в SOUL.md.bak"
    fi
  done
}

case "${1:-} ${2:-}" in
  "offer ") offer developer reviewer ;;
  "offer all") offer developer reviewer deployer project-manager librarian designer advisor operator ;;
  "roles ") roles ;;
  *) sed -n '2,5p' "$0"; exit 1 ;;
esac
