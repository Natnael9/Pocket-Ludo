# Pocket Ludo

Play [Pocket Ludo](mobile/) offline against a bot, share a screen with friends, or host a game from a PC or phone on the same Wi-Fi or hotspot.

## Deploy Pocket Ludo on Vercel

1. Import the repository root in Vercel and use the **Other** framework preset. Keep the build settings from `vercel.json`. The repository includes the Flutter client in `public/` and the compiled shared rules in `server/engine.cjs`. Vercel needs Node.js 22 or newer and no Flutter installation.
2. For online rooms, connect [Upstash Redis through the Vercel Marketplace](https://vercel.com/docs/redis). Provide the server environment variables `UPSTASH_REDIS_REST_URL` and `UPSTASH_REDIS_REST_TOKEN` or `KV_REST_API_URL` and `KV_REST_API_TOKEN`. Use a writable token. Keep it out of Git and browser code. Use separate databases for previews and production.
3. Deploy again after adding credentials. Open the same deployment on two devices. Pick names and colors, host on one, then choose the named game and an available color on the other. Enter the code if requested and start from the host.

Solo and shared-screen games work without Redis. Online play requires internet and polls the room service during play. Monitor usage and configure request limits for public deployments. Room names are public, including locked rooms. Use a nickname. A code controls entry. Closing the game ends the session and inactive rooms expire. Names and preferred colors are saved per browser and site or app installation. Clearing storage resets them.

Run `node server/verify.cjs` to check the web bundle and multiplayer rules with an in-memory store. After changing the Flutter sources, run `./tool/build.sh` in `mobile/` and commit the regenerated web files and server engine. See [offline hosting and development](mobile/README.md) for phone hotspot games.

## Credits

Pocket Ludo by Natnael Ashenafi, based on the [original Ludo game](https://github.com/yashksaini/Ludo) by Yash Kumar Saini.
