# Luraph Deobfuscator Discord Bot

Discord bot for inspecting Lua/Luau source and running the bundled Luraph engines.

## Commands

- `/deob` — upload a Lua/Luau file, paste source, or provide a loader URL; choose v14.7, v14.8, v14.9, or v15.
- `/vipdeob` — run Luraph v15.1. This command is restricted to the configured owner user ID.
- `/detect` — identify a Luraph version when the source header or layout makes that possible.
- `/get` — fetch source from a public HTTP/HTTPS URL.
- `/supported` — list the bundled engines.
- `/help` — show command usage.

Commands are synced only to the configured Discord server and work only in the configured channel or a thread under that channel. No custom-status check, presence intent, members intent, or Discord role ID is required. The configured owner user ID is used only to authorize `/vipdeob` and Luraph v15.1.

## Deploy on Railway

1. Create a Railway project and add a service from this GitHub repository.
2. Railway detects the root `Dockerfile` automatically. The image build installs the Linux build tools, compiles the two Luau runtime executables, installs Python requirements, and starts the bot.
3. In the service's **Variables** tab, add `DISCORD_TOKEN` with your Discord bot token. Do not put the token in GitHub or commit a `.env` file.
4. Deploy the service. No custom start command is required; the Dockerfile starts `python -u bot.py`.
5. In the service's **Settings → Deploy** section, set the healthcheck path to `/health`. The bot listens on Railway's injected `PORT` value.
6. To use UptimeRobot, generate a public domain under **Settings → Networking**, then monitor `https://YOUR-DOMAIN/health`.

This is a Discord gateway worker with a small HTTP health endpoint; it does not need a database or a Railway volume. Keep a single running replica for this bot token.

## Local setup

1. Use Python 3.12 or newer.
2. Install dependencies with `pip install -r requirements.txt`.
3. Set `DISCORD_TOKEN` in your environment (or in a local, untracked `.env` file).
4. On Linux, build the runtime tools with `python build_luau.py --portable` after installing git, CMake, and a C++ compiler.
5. Run `python bot.py`.

Enable the **Message Content Intent** only if you later add prefix/message-content features. This build uses slash commands and does not require Presence or Server Members intents. Invite the bot with the `bot` and `applications.commands` OAuth2 scopes and grant it permission to view the configured channel, send messages, embed links, and attach files.

## Limits and notes

- Input limit: 25 MiB by default. Set `MAX_SOURCE_MB` to a value from 1 to 100 to change it; the platform's own upload cap still applies.
- Engine time limit: 14 minutes. Larger inputs need sufficient CPU and memory, and host limits may stop a run earlier.
- The engine may use up to 48 trace runs and 2,000 devirtualization rounds, stopping early when it reaches a fixed point.
- Failed recovery is reported as a deobfuscation failure rather than successful output.
- A loader URL may need authentication or game/runtime state; plain HTTP fetching cannot supply that context.
- Only use the bot on code you are authorized to inspect.
