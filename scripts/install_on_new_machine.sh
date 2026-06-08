#!/usr/bin/env bash
set -euo pipefail

REPO_GITHUB="${REPO_GITHUB:-git@github.com:chenmin-git/project-release-demo.git}"
REPO_GITEE="${REPO_GITEE:-git@gitee.com:chenmin_1_2857135639/project-release-demo.git}"
INSTALL_TARGETS="${INSTALL_TARGETS:-codex,claude}"
SSH_DIR="${SSH_DIR:-$HOME/.ssh}"
GITHUB_KEY="${GITHUB_KEY:-$SSH_DIR/id_ed25519_github}"
GITEE_KEY="${GITEE_KEY:-$SSH_DIR/id_ed25519_gitee}"
EMAIL="${EMAIL:-$(git config --global --get user.email 2>/dev/null || true)}"

if [ -z "$EMAIL" ]; then
  printf "Enter the email/comment for new SSH keys: "
  read -r EMAIL
fi

mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"

generate_key() {
  local key_path="$1"
  local comment="$2"
  if [ -f "$key_path" ]; then
    echo "[skip] SSH key already exists: $key_path"
    return
  fi
  ssh-keygen -t ed25519 -C "$comment" -f "$key_path" -N ""
  chmod 600 "$key_path"
  chmod 644 "$key_path.pub"
}

ensure_ssh_config() {
  local config="$SSH_DIR/config"
  touch "$config"
  chmod 600 "$config"

  if ! grep -q "# project-release-demo github" "$config"; then
    {
      echo ""
      echo "# project-release-demo github"
      echo "Host github.com"
      echo "  HostName github.com"
      echo "  User git"
      echo "  IdentityFile $GITHUB_KEY"
      echo "  IdentitiesOnly yes"
    } >> "$config"
  fi

  if ! grep -q "# project-release-demo gitee" "$config"; then
    {
      echo ""
      echo "# project-release-demo gitee"
      echo "Host gitee.com"
      echo "  HostName gitee.com"
      echo "  User git"
      echo "  IdentityFile $GITEE_KEY"
      echo "  IdentitiesOnly yes"
    } >> "$config"
  fi
}

print_public_keys() {
  echo ""
  echo "Add this GitHub public key to GitHub SSH keys:"
  echo "https://github.com/settings/keys"
  echo "----- github public key -----"
  cat "$GITHUB_KEY.pub"
  echo "-----------------------------"
  echo ""
  echo "Add this Gitee public key to Gitee SSH keys:"
  echo "https://gitee.com/profile/sshkeys"
  echo "----- gitee public key ------"
  cat "$GITEE_KEY.pub"
  echo "-----------------------------"
  echo ""
}

test_ssh() {
  echo "[check] Testing GitHub SSH. A success message may still exit with code 1."
  ssh -T git@github.com || true
  echo "[check] Testing Gitee SSH. A success message may still exit with code 1."
  ssh -T git@gitee.com || true
}

choose_repo() {
  if git ls-remote "$REPO_GITHUB" refs/heads/main >/dev/null 2>&1; then
    echo "$REPO_GITHUB"
    return
  fi
  if git ls-remote "$REPO_GITEE" refs/heads/main >/dev/null 2>&1; then
    echo "$REPO_GITEE"
    return
  fi
  echo "Cannot access GitHub or Gitee skill repo over SSH yet." >&2
  echo "Add the printed public keys to both sites, then rerun this script." >&2
  exit 1
}

install_target() {
  local source_dir="$1"
  local target_dir="$2"
  mkdir -p "$(dirname "$target_dir")"
  if [ -d "$target_dir" ]; then
    local backup="${target_dir}.backup.$(date +%Y%m%d%H%M%S)"
    cp -a "$target_dir" "$backup"
    echo "[backup] Existing skill copied to $backup"
  fi
  if command -v rsync >/dev/null 2>&1; then
    rsync -a --delete --exclude .git "$source_dir/" "$target_dir/"
  else
    rm -rf "$target_dir"
    mkdir -p "$target_dir"
    (cd "$source_dir" && tar --exclude .git -cf - .) | (cd "$target_dir" && tar -xf -)
  fi
  echo "[ok] Installed $target_dir"
}

generate_key "$GITHUB_KEY" "$EMAIL github"
generate_key "$GITEE_KEY" "$EMAIL gitee"
ensure_ssh_config
print_public_keys

echo "If you have not added the public keys yet, add them now."
printf "Press Enter to continue with SSH checks and skill install..."
read -r _

test_ssh

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT
repo_url="$(choose_repo)"
git clone --depth 1 "$repo_url" "$tmp_dir/project-release-demo"

case ",$INSTALL_TARGETS," in
  *,codex,*) install_target "$tmp_dir/project-release-demo" "$HOME/.codex/skills/project-release-demo" ;;
esac

case ",$INSTALL_TARGETS," in
  *,claude,*) install_target "$tmp_dir/project-release-demo" "$HOME/.claude/skills/project-release-demo" ;;
esac

echo ""
echo "Done. Use \$project-release-demo in Codex or /project-release-demo in Claude Code."
