# ⚠️ ARCHIVED - Replaced by Chezmoi Dotfiles

> **This repo has been superseded by [chezmoi](https://www.chezmoi.io/) for dotfile management.**
>
> **New repo:** [CyberBrown/dotfiles](https://github.com/CyberBrown/dotfiles)

## Migration

The `get-started` and `wrap-up` scripts are now managed via chezmoi:

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply git@github.com:CyberBrown/dotfiles.git -b ~/.local/bin
source ~/.bashrc
```

Scripts are installed to `~/.local/bin/` and work exactly the same way.

---

# project-scripts (Legacy)

CLI tools for managing development project workflows - clone, develop, backup, and cleanup.

## Quick Install

```bash
# One-liner install
curl -sSL https://raw.githubusercontent.com/CyberBrown/project-scripts/main/install.sh | bash

# Or clone and install
git clone git@github.com:CyberBrown/project-scripts.git
cd project-scripts && ./install.sh
```

Then reload your shell:
```bash
source ~/.bashrc
```

## Commands

### `get-started <git-url>`

Clone a project and restore environment files.

```bash
get-started git@github.com:CyberBrown/my-project.git
```

**What it does:**
1. Clones repo to `~/projects/`
2. Restores `.env` files from `~/projects/.env-backups/` (if previously backed up)
3. Checks Cloudflare secrets against `.env.example`
4. Warns about stale/placeholder values
5. Opens a shell in the project directory

### `wrap-up [-pr <branch>] [-y]`

Commit changes, create PR, backup secrets, and cleanup.

```bash
wrap-up                  # PR to main, prompt before delete
wrap-up -pr develop      # PR to develop branch
wrap-up -y               # Skip delete confirmation
```

**What it does:**
1. Updates `.env.example` from current `.env` (keys only, not values)
2. Creates backup branch if on main/master
3. Commits all changes
4. Pushes and creates PR
5. Backs up sensitive files to `~/projects/.env-backups/`
6. Deletes local project folder (with confirmation)

**Files backed up:**
- `.env`, `.env.*`, `.dev.vars`
- `*.pem`, `*.key`
- `credentials.json`, `service-account*.json`
- `.wrangler/` directory

## Configuration

### Backup Location
All sensitive files are backed up to:
```
~/projects/.env-backups/
```

Backup naming format:
```
{project}__{relative-path}__{date}
```

### Dependencies

**Required:**
- `git`

**Optional:**
- `gh` (GitHub CLI) - for PR creation
- `wrangler` (Cloudflare) - for secrets checking

## Workflow Example

```bash
# Start working on a project
get-started git@github.com:CyberBrown/awesome-api.git

# ... do your work ...

# Done for now - backup and cleanup
wrap-up

# Later, start again
get-started git@github.com:CyberBrown/awesome-api.git
# Your .env files are automatically restored!
```

## Uninstall

```bash
rm ~/bin/get-started ~/bin/wrap-up
# Optionally remove PATH addition from ~/.bashrc
```

## License

MIT
