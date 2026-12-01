#!/usr/bin/env bash
# PreToolUse(Bash): bloquea `git push` y comandos destructivos de git.
# exit 2 = bloquear y devolver el motivo a Claude por stderr.
# Excepciones (las fija el usuario en el entorno del proceso, no en el comando):
#   MP_ALLOW_GIT_PUSH=1         permite `git push`
#   MP_ALLOW_GIT_DESTRUCTIVE=1  permite los comandos destructivos
set -uo pipefail
command -v jq >/dev/null || exit 0

cmd=$(jq -r '.tool_input.command // empty' 2>/dev/null)
[ -n "$cmd" ] || exit 0
echo "$cmd" | grep -qE '(^|[^[:alnum:]_-])git([[:space:]]|$)' || exit 0

push=0
destructive=()

# un segmento por línea: separa por ; && || | y saltos de línea
segments=$(echo "$cmd" | sed -E 's/(&&|\|\||[;|&])/\n/g')

while IFS= read -r seg; do
  # quita espacios iniciales, subshell/llaves y asignaciones de entorno (VAR=valor)
  seg=$(echo "$seg" | sed -E 's/^[[:space:]({]+//; s/^([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)+//')
  echo "$seg" | grep -qE '^git([[:space:]]|$)' || continue

  # quita opciones globales: -C dir, -c k=v, --git-dir=…, --work-tree=…, --no-pager, -p, etc.
  rest=$(echo "$seg" | sed -E 's/^git[[:space:]]*//')
  while echo "$rest" | grep -qE '^-'; do
    rest=$(echo "$rest" | sed -E 's/^(-C|-c|--git-dir|--work-tree|--namespace)[[:space:]]+[^[:space:]]+[[:space:]]*//; t; s/^-[^[:space:]]*[[:space:]]*//')
  done
  sub=$(echo "$rest" | awk '{print $1}')
  args=$(echo "$rest" | sed -E 's/^[^[:space:]]+[[:space:]]*//')

  has() { echo " $args " | grep -qE "$1"; }

  case "$sub" in
    push) push=1 ;;
    reset) has '[[:space:]]--(hard|merge|keep)([[:space:]]|$)' && destructive+=("git reset --hard/--merge/--keep") ;;
    clean) has '[[:space:]]-[a-zA-Z]*[fdx]|[[:space:]]--force' && destructive+=("git clean") ;;
    checkout|switch)
      has '[[:space:]]--[[:space:]]|[[:space:]]\.[[:space:]]|[[:space:]]-f([[:space:]]|$)|[[:space:]]--force|[[:space:]]--discard-changes' \
        && destructive+=("git $sub que descarta cambios") ;;
    restore) has '[[:space:]]--staged([[:space:]]|$)' && ! has '[[:space:]]--worktree|[[:space:]]-W' || destructive+=("git restore (descarta cambios del árbol)") ;;
    rm) has '[[:space:]]--cached([[:space:]]|$)' || destructive+=("git rm (borra archivos del árbol)") ;;
    branch) has '[[:space:]]-D([[:space:]]|$)|[[:space:]]--delete[[:space:]]+--force|[[:space:]]-d[[:space:]]+--force|[[:space:]]--force[[:space:]]+--delete|[[:space:]]-[a-zA-Z]*f' && destructive+=("git branch -D/--force") ;;
    tag) has '[[:space:]]-d([[:space:]]|$)|[[:space:]]--delete' && destructive+=("git tag -d") ;;
    stash) has '^[[:space:]]*(drop|clear)([[:space:]]|$)' && destructive+=("git stash drop/clear") ;;
    rebase|filter-branch|filter-repo) destructive+=("git $sub (reescribe historia)") ;;
    reflog) has '^[[:space:]]*(expire|delete)([[:space:]]|$)' && destructive+=("git reflog expire/delete") ;;
    gc|prune) has '[[:space:]]--prune|^[[:space:]]*$' && [ "$sub" = "gc" ] && has '[[:space:]]--prune' && destructive+=("git gc --prune") ; [ "$sub" = "prune" ] && destructive+=("git prune") ;;
    update-ref) has '[[:space:]]-d([[:space:]]|$)' && destructive+=("git update-ref -d") ;;
    worktree) has '^[[:space:]]*(remove|prune)([[:space:]]|$)' && has '[[:space:]]--force|[[:space:]]-f([[:space:]]|$)|prune' && destructive+=("git worktree remove --force/prune") ;;
  esac

  # push forzado también cuenta como destructivo
  if [ "$sub" = "push" ] && has '[[:space:]]--force|[[:space:]]-f([[:space:]]|$)|[[:space:]]--force-with-lease|[[:space:]]--delete|[[:space:]]:[^[:space:]]'; then
    destructive+=("git push --force/--delete")
  fi
done <<< "$segments"

msgs=()
[ "$push" = 1 ] && [ "${MP_ALLOW_GIT_PUSH:-}" != "1" ] && msgs+=("git push (nada se sube sin que el usuario lo ejecute)")
if [ "${#destructive[@]}" -gt 0 ] && [ "${MP_ALLOW_GIT_DESTRUCTIVE:-}" != "1" ]; then
  msgs+=("comando destructivo: $(IFS=', '; echo "${destructive[*]}")")
fi

if [ "${#msgs[@]}" -gt 0 ]; then
  {
    echo "✖ Comando git bloqueado: ${msgs[*]}."
    echo "No lo reintentes ni lo disfraces. Dile al usuario qué querías hacer y por qué; si procede, que lo ejecute él con \`! <comando>\`."
  } >&2
  exit 2
fi
exit 0
