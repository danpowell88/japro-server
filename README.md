# japro-server

Docker image for a Star Wars Jedi Knight: Jedi Academy server running [jaPRO](https://github.com/videoP/jaPRO) (GPL-2.0; TaystJK/OpenJK based), built from source on GitHub Actions. Plain Steam/GOG 1.01 and OpenJK clients can join; jaPRO's client add-ons are optional.

**No game data is included.** Mount your Jedi Academy `GameData/base` (with `assets0.pk3`…`assets3.pk3`) read-only at `/gamedata/base`. Files are linked into a temporary base path at start, so run with a read-only root filesystem plus an exec-enabled `/tmp` tmpfs (`--tmpfs /tmp:exec`).

- Runs as an unprivileged user and needs no capabilities.
- `/ja/japro/server.cfg` is created only if missing: duel-focused mixed rotation (duel, FFA, CTF maps). See jaPRO's [cvar docs](https://github.com/videoP/jaPRO/blob/main/docs/japro_docs.md).

```sh
docker run -d --name japro -p 29070:29070/udp \
  -v /path/to/JediAcademy/GameData/base:/gamedata/base:ro -v /path/to/japro-data:/ja \
  --read-only --tmpfs /tmp:exec --cap-drop=ALL --security-opt=no-new-privileges:true \
  -e HOSTNAME="My jaPRO server" ghcr.io/danpowell88/japro-server:latest
```

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `29070` | UDP port |
| `HOSTNAME` | `jaPRO` | Server name |
| `MAXCLIENTS` | `16` | Player slots |
| `EXTRA_ARGS` | | Extra `+set`/`+exec` arguments |
