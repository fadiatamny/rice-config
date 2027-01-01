# rice-config
Rice configurations for cross platform dev environment

### The terminal config
Emulator of choice is [Wezterm](https://wezfurlong.org/wezterm)

The .zshrc provided should handle installing all needed configurations

# VS CODE
Chosen Theme for IDE is [Tokyo Night](enkia.tokyo-night)
### Shortcuts
- `Ctrl + Shift + \`    Fold all
- `Ctrl + Alt + \`      Unfold all
- `Ctrl + Shift + R`    reload window
- `Ctrl + Alt + -`      Go back
- `Ctrl + Shift + -`    Go forward
- `Ctrl + Shift + I`    Format document

# Managed shell dependencies

`rice.sh` installs:

- git
- fzf
- zoxide
- eza
- lazygit

# Optional additions
- Conda
    - check [this](https://stackoverflow.com/questions/67380286/anaconda-channel-for-installing-python-2-7) for conda 2.7 on apple silicon
    - conda config --set changeps1 false
- NVM
- Go Version Manager gvm


### Install: copies or GNU Stow

For a copy-based setup, use `./rice.sh` to deploy the rice configs and
`./ai.sh` for the optional AI environment. For a Stow-based shell setup, leave
both AI trees out of Stow and use `./ai.sh` separately. Ensure `~/.config` is a
real directory, not a symlink, before Stowing (see migration below if linked).

```sh
git clone https://github.com/fadiatamny/rice-config.git
cd rice-config
mkdir -p "$HOME/.config"
stow --target="$HOME" --no-folding \
  --ignore='(^|/)\.ai-development($|/)' \
  --ignore='(^|/)\.config/opencode($|/)' .
```

Do not run `rice.sh --update` over Stow-managed rice configs. Update Stowed
files through the checkout and use `ai.sh --update` only for the copied AI
configs. The AI installer rejects linked roots or linked managed entries
instead of copying through them.

**Migrating an older Stow setup:** Before changing any links, locate the
actual task records behind `~/.ai-development/tasks/` (they may be in the
checkout). Back them up outside any checkout and verify the copy. Back up
any local configuration you want to keep as well. Preview unstowing with
`stow --simulate --delete` using the original package directory and target;
review the affected links first. Undo only verified Stow links, leaving
original checkout files and task records intact. If a folded `~/.config` was
linked, preserve its other contents before replacing that link. Restore any
needed local contents to real directories at `~/.config/opencode` and
`~/.ai-development`, then restore the saved task records to a real
`~/.ai-development/tasks/` outside any checkout. Do not overwrite existing
records when restoring. Verify the resolved paths before running `ai.sh` or
resuming work. To keep Stow for non-AI files, use the exclusions above.

### AI environment

Run `./ai.sh` to install the optional AI tools.

`ai.sh` loads the repository's [`.env`](.env) file on a full setup, and
`rice.sh` deploys it to `~/.config/rice-config/.env` for login shells to load.
Keep API-key fields empty and provide real secrets only through an untracked
local source.

On a first run, `ai.sh` adds only missing repository-managed OpenCode and
AI-development entries, preserving files already present in their destination
directories. `ai.sh --update` overwrites matching managed files in
`~/.ai-development` and updates repository-managed OpenCode files. Unmatched
AI-development files are kept, and `~/.ai-development/tasks/` is left alone.
Removed repository definitions are not deleted from existing installations.
In particular, old `~/.ai-development/agents/summarizer/` files are preserved
but no longer referenced by the direct OpenCode configuration; inspect and
remove them manually if no longer needed. Separately inspect other local
configurations and file-based OpenCode agents that might still register that role.

`ai.sh --update` requires interactive confirmation. `rice.sh --update` asks
first about replacing managed rice configs, then runs `ai.sh --update` for its
own confirmation. Both approvals are required before any deployment. If the
AI update does not succeed, rice configs are not deployed. Before writing,
the AI update checks for readable, nonempty configuration and policy files,
all configured personas, and every shipped skill's `SKILL.md`. It also checks
copy paths and permissions in both trees and the
legacy cleanup path. These checks catch predictable problems; the update is
not atomic and may still stop partway if files or permissions change, the
filesystem runs out of space, or an I/O error occurs.

Existing files in `~/.config/opencode/agents` are not deleted:
review them for conflicts with the configured agents and remove any unwanted
files manually. File-based definitions can merge with direct configuration.

`orchestrator` is the default primary agent and owns general, daily, repository,
and implementation work. It researches directly or delegates focused,
independent investigation to `explorer`, which returns compact research
handovers for the next decision. Explorer can fan out only to focused Explorer
subagents, does not own the implementation pipeline, and cannot be selected as
a primary chat agent.
After implementation, the agent performs a short, proportionate self-check and
flags serious risks. Independent deep review by `janitor` happens only when
explicitly requested by the user; milestone handovers are prepared directly.

[Development Flow](.ai-development/FLOW.md) is a human-only workflow reference,
not an agent instruction. `.ai-development/POLICY.md` is the portable,
always-loaded baseline for every runner. Agent personas and skills are loaded
only when that role or protocol is needed. OpenCode registers agents directly
in `.config/opencode/opencode.jsonc` and loads each portable
`.ai-development/agents/<name>/PERSONA.md` as its system prompt. The retained
`AGENT.md` files also contain agent metadata and permissions;
keep those definitions aligned with the configuration until their separate removal
is authorized. The installer no longer generates combined agent files.

Only `orchestrator` and `developer` keep Code Mode (`execute`), because the
native worktree and session tools live there. Research, planning, and review
agents deny it, which also keeps their tool catalogs small.
Subagents other than `explorer` also deny `question`, so they report blockers
through `handover` instead of prompting the user directly.

See [browser-use guidance](.ai-development/skills/web-deep-search/SKILL.md#browser-use)
for headless browsing and approval for visible Playwright.
