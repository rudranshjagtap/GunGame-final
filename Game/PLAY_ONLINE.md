# Play online with friends (playit.gg)

playit.gg gives the host's PC a public address, so friends anywhere can join.
No router setup or port forwarding needed. The game uses **UDP port 7777**.

Only the **host** installs playit. Friends just need the game.

## Host: one-time setup (Windows)
1. Download playit from https://playit.gg/download (Windows installer) and run it.
2. playit opens a page in your browser. Create an account (or sign in) and let it
   link this PC. If it shows a claim code, approve it on the website.
3. On the playit website, open **Tunnels** > **Create Tunnel** (or **Add Tunnel**).
4. Pick tunnel type **UDP** (custom UDP, free plan is fine).
   - Local address: `127.0.0.1`
   - Local port: `7777`
   Then click **Add / Create Tunnel**.
5. The tunnel page shows your public address, something like
   `word-word.gl.at.ply.gg:12345` (or a number IP and a port). Copy it, **with** the
   port after the colon. It stays the same every time, so you can save it.

## Every time you play
1. Start playit (it can stay in the tray). The tunnel only works while it runs.
2. Open GunGame > **Host Lobby**. If Windows asks about the firewall, click **Allow**.
3. Send your friends the playit address, e.g. `word-word.gl.at.ply.gg:12345`.

## Friends
1. Open GunGame > **Join**.
2. Type (or paste with Ctrl+V) the host's playit address, including `:port`.
3. Press **Join**. Same-Wi-Fi friends can still use the 6-letter lobby code.

## If it doesn't connect
- Check playit shows the tunnel as online, and the local port is `7777`.
- Make sure the host is in the lobby (Host Lobby pressed) before friends join.
- Use the playit address and port, not the "LAN address" shown in the lobby.
- The host can test it themselves: run a second copy of the game and join the
  playit address.
