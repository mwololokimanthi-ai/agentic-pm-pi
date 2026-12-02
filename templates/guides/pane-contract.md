# Ledger pane contract

This guide applies only when the tmux session is `ledger`. In any other workspace it does not
apply and can be ignored.

Read this before starting or placing any APM role when the tmux session is `ledger`.

The ledger manager owns the layout of the `ledger` tmux session. A grid is one
window with one to four role panes ("slots"), tiled evenly. A subagent split is
local to its parent's slot; it must never change another pane.

## Rules

1. **Never create or change layout.** Do not run `tmux new-window`,
   `tmux new-session`, `tmux split-window`, `tmux select-layout`, or
   `tmux resize-pane` in the `ledger` session. That is what produced lone
   full-width role panes and flattened a 2x2 grid into one row.
2. **One project, one grid.** All roles for a project stay in the same grid:
   Manager, Worker(s), Planner, Scribe. Do not scatter them across windows.
3. **Start a role only through the ledger CLI:**
   ```
   ledger slot --auto --cwd <project> -- pi --cname <role>
   ```
   It reuses the project's grid when a cell is free; if none is available it
   creates a new 2x2 grid. Do not pass a grid or slot yourself. `ledger slot
   --list` is for inspection only. If the role is already running, do not start
   a second copy; resume its session instead.

   **Nothing follows `--cname <role>`.** Never add `--bash-guard-disabled` or
   any other flag that removes a guard. In interactive mode `analyzeBashCommand`
   gates nothing and the Run/Abort dialog is the only thing standing before
   `rm -r` and `sudo`, so a launch that disables it hands a Worker the power to
   delete the User's tree without a prompt, for the whole life of that role. The
   flag is unreliable in both directions anyway: pi reports `resume` when a
   session is reopened with `--session <path>`, and `extensions/bash-guard/`
   enables disabled mode only on `startup`, so the flag is silently dropped
   where you most expect it to work. If a role stalls on the dialog, get it
   idle and type `/bash-guard` in its pane; never relaunch it with the flag.
4. **No grid yet?** `--auto` creates one. Never create a grid or a window
   yourself.
5. **Subagents are the ledger's job.** When pi spawns a subagent, the ledger
   shows it as a subsection inside the parent role's slot. Do not give a
   subagent a pane, a window, or a tmux command.
6. **Exiting is enough.** When a role finishes, let the process exit. The
   ledger clears the slot's binding and leaves the cell as a shell, so a 2x2
   stays 2x2 and the slot is free for the next role. Do not run `tmux kill-pane`
   or `tmux kill-window`. A resumed role re-registers its recorded cname; if
   another live agent already holds that name, coms appends a suffix.
7. **Do not hand-place panes.** To move a role between grid slots, use the
   ledger manager (`m` on a slot). To bring a pane from outside the grids, drop
   it on a slot: the manager swaps the pane and keeps its `--cname`. It never
   starts a second copy; if the transcript is already live, it refuses and names
   the pane. Never run `tmux swap-pane` or `tmux join-pane` by hand.

## Watching a role

Tell the User: `tmux attach -t ledger` (detach: Ctrl-b d) and the grid number.
Do not open a new tmux session for tracking.

## Why

- `interactive-subagents` used to apply `select-layout even-horizontal` to the
  whole window after every subagent split, turning a 2x2 grid into 1x4.
- APM Managers used to run `tmux new-window ... "pi --cname worker"`, leaving
  each role in a single full-width pane instead of the project grid.
- An empty slot used to keep a bash pane forever, so a closed role still took
  a quarter of the grid.

The ledger now owns the grid: it tags slots, tiles them, renumbers after a
delete, and keeps subagent splits inside their slot.

One launch did pass `--bash-guard-disabled`, for a reviewer that then needed
supervision nobody was giving. The flag is not a convenience: it is the removal
of the only interactive gate.
