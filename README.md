# project-release-demo

End-to-end release workflow skill for local web/software projects. It helps an
agent test a project, capture role-based screenshots, create a polished Remotion
demo video, update open-source materials, commit cleanly, and publish to both
GitHub and Gitee.

## What It Covers

- Repository inspection, ignore/secret checks, and build/test discovery.
- Feature testing and focused smoke scripts.
- Screenshot capture for student/admin/manager or equivalent roles.
- Remotion demo video generation with JSON-driven scenes and `Caption[]`
  subtitle timing.
- Roughly one-minute polished demo defaults when the user asks for a full demo.
- README/release-material updates, including third-party API setup guidance and
  top-of-title author intro and companion drawing assistant placement when
  relevant.
- Token-safe GitHub/Gitee publishing.

## Install On A New Machine

From a shell on the new machine:

```bash
curl -fsSL https://raw.githubusercontent.com/chenmin-git/project-release-demo/main/scripts/install_on_new_machine.sh | bash
```

If GitHub raw access is unavailable, clone from Gitee first and run the local
installer:

```bash
git clone https://gitee.com/chenmin_1_2857135639/project-release-demo.git /tmp/project-release-demo
bash /tmp/project-release-demo/scripts/install_on_new_machine.sh
```

The installer:

1. Generates separate SSH keys for GitHub and Gitee if they do not already exist.
2. Prints only public keys and tells you where to add them.
3. Clones this skill repository after SSH is ready.
4. Installs the skill into `~/.codex/skills/project-release-demo` and
   `~/.claude/skills/project-release-demo` by default.

Private keys and tokens are never written into this repository or the installer.

## Manual Install

```bash
git clone git@github.com:chenmin-git/project-release-demo.git /tmp/project-release-demo
mkdir -p ~/.codex/skills ~/.claude/skills
rsync -a --delete --exclude .git /tmp/project-release-demo/ ~/.codex/skills/project-release-demo/
rsync -a --delete --exclude .git /tmp/project-release-demo/ ~/.claude/skills/project-release-demo/
```

## Usage

In Codex, ask to use `$project-release-demo`.

In Claude Code, invoke:

```text
/project-release-demo
```

When publishing a project, keep GitHub/Gitee tokens in environment variables or
the system credential manager. Do not paste tokens into remotes, README files,
scripts, or generated logs.
