# Scripts

These scripts are in `bin/`, which is on the `PATH`.

| Script | What it does |
| --- | --- |
| `dotfiles` | Links the configuration and updates the computer: [install.md](install.md), [update.md](update.md). |
| `docker_clean` | Removes **all** the containers and images of podman, then of docker. |
| `btrfs_subvolume_diff` | Shows most of the files that changed between two btrfs snapshots. Linux only. |

`docker_clean` asks nothing before it removes. The volumes stay. It skips the engine that is
not installed.

```bash
btrfs_subvolume_diff <older-snapshot> <newer-snapshot>
```
