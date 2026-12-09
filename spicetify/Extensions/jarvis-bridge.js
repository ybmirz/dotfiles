// Jarvis bridge: lets Jarvis (127.0.0.1:8974) play and control this Spotify app.
// Installed with: spotify/install.sh (copies this into Spicetify's Extensions and applies).
(async function jarvisBridge() {
  const S = window.Spicetify;
  if (!S || !S.Player || !S.Platform || !S.CosmosAsync) { setTimeout(jarvisBridge, 500); return; }
  const URL = "http://127.0.0.1:8974";
  const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
  const connect = () => S.Platform.ConnectAPI;

  function devices() {
    const st = connect()?.state || {};
    return st.devices || st.connectDevices || [];
  }

  async function toDevice(name) {
    const c = connect();
    if (!c) return "no Connect API";
    const want = (name || "").toLowerCase();
    const st = c.state || {};
    const active = st.activeDevice || {};
    if ((active.name || "").toLowerCase() === want) return "ok";
    let d = devices().find((x) => (x.name || "").toLowerCase() === want);
    if (!d) {
      try { c.initiateLocalDiscovery?.(); await c.updateListOfDevices?.(); } catch (e) {}
      for (let i = 0; i < 12 && !d; i++) {
        await sleep(500);
        d = devices().find((x) => (x.name || "").toLowerCase() === want);
      }
    }
    if (!d) return "not found";
    await c.transferPlayback(d.id, { playOnTransfer: false });
    for (let i = 0; i < 20; i++) {
      await sleep(300);
      if (((c.state?.activeDevice || {}).name || "").toLowerCase() === want) return "ok";
    }
    return "ok?";
  }

  // The app's own search (the Web API search answers 429). install.sh fills in the query hash
  // from this Spotify version's xpui-routes-search.js.
  const SEARCH = { name: "searchDesktop", operation: "query", sha256Hash: "2ae11a661a59c58695ad9b8bd6605dce6e3876f900555e21543c19f7a0a0ea6a", value: null };

  async function search(kind, q) {
    const r = await S.GraphQL.Request(SEARCH, {
      searchTerm: q, offset: 0, limit: 5, numberOfTopResults: 5, includeAudiobooks: false,
      includeArtistHasConcertsField: false, includePreReleases: false, includeLocalConcertsField: false,
      includeAuthors: false });
    const v = r?.data?.searchV2;
    if (!v) throw new Error("search failed " + JSON.stringify(r?.errors || r).slice(0, 120));
    const pick = {
      track: () => (v.tracksV2?.items || []).map((x) => x.item?.data).find((d) => d?.uri),
      album: () => (v.albumsV2?.items || []).map((x) => x.data).find((d) => d?.uri),
      artist: () => (v.artists?.items || []).map((x) => x.data).find((d) => d?.uri),
      playlist: () => (v.playlists?.items || []).map((x) => x.data).find((d) => d?.uri),
    }[kind] || (() => null);
    const d = pick();
    if (!d) return null;
    const artists = (d.artists?.items || []).map((a) => ({ name: a.profile?.name })).filter((a) => a.name);
    return { uri: d.uri, name: d.name || d.profile?.name || "that", artists };
  }

  function nowPlaying() {
    const it = S.Player.data?.item;
    if (!it) return "Nothing is playing.";
    const by = (it.artists || []).map((a) => a.name).slice(0, 2).join(" and ");
    return `${it.name}${by ? " by " + by : ""}.`;
  }

  async function run(c) {
    switch (c.op) {
      case "probe":
        return { ok: true, text: "probe", state: {
          connect: Object.keys(connect() || {}),
          methods: Object.getOwnPropertyNames(Object.getPrototypeOf(connect() || {})),
          gql: Object.keys(S.GraphQL?.Definitions || {}).filter((k) => /search/i.test(k)), stateKeys: Object.keys(connect()?.state || {}),
          devices: devices().map((d) => d.name), active: connect()?.state?.activeDevice?.name,
          playing: !!S.Player.isPlaying(), item: S.Player.data?.item?.name || null } };
      case "play": {
        const dev = await toDevice(c.device);
        let uri, label;
        if (c.kind === "liked") {
          uri = "spotify:user:" + (S.Platform.username || "") + ":collection";
          label = "your liked songs";
          await S.Player.playUri("spotify:collection:tracks").catch(() => S.Player.playUri(uri));
        } else {
          const hit = await search(c.kind, c.query);
          if (!hit) return { ok: false, text: `I couldn't find ${c.query} on Spotify.` };
          uri = hit.uri;
          const by = (hit.artists || []).map((a) => a.name).slice(0, 1).join("");
          label = hit.name + (by && c.kind !== "artist" ? " by " + by : "");
          await S.Player.playUri(uri);
        }
        const where = dev.startsWith("ok") ? "" : ` I couldn't switch to the TV (${dev}), so it's playing here.`;
        return { ok: true, text: `Playing ${label}.${where}`, device: dev };
      }
      case "find": {
        const hit = await search(c.kind || "track", c.query || "");
        return { ok: !!hit, text: hit ? hit.name + " | " + hit.uri : "nothing" };
      }
      case "save": return { ok: true, uri: S.Player.data?.item?.uri, ctx: S.Player.data?.context?.uri,
                            pos: S.Player.getProgress(), playing: S.Player.isPlaying(),
                            device: connect()?.state?.activeDevice?.name };
      case "restore":
        if (c.ctx && c.uri) await S.Player.playUri(c.ctx, {}, { skipTo: { uri: c.uri } }).catch(() => S.Player.playUri(c.uri));
        else if (c.uri) await S.Player.playUri(c.uri);
        await sleep(1500);
        if (c.pos && c.pos < (S.Player.getDuration() || 0)) S.Player.seek(c.pos);
        if (!c.playing) S.Player.pause();
        return { ok: true, text: "Restored. " + nowPlaying() };
      case "pause": S.Player.pause(); return { ok: true, text: "Paused." };
      case "resume": S.Player.play(); return { ok: true, text: "Carrying on." };
      case "next": S.Player.next(); await sleep(800); return { ok: true, text: "Next. " + nowPlaying() };
      case "previous": S.Player.back(); await sleep(800); return { ok: true, text: "Back one. " + nowPlaying() };
      case "now_playing": return { ok: true, text: nowPlaying() };
      case "duck": {
        const was = S.Player.isPlaying();
        if (was) { await S.Player.pause(); }
        await sleep(400);
        return { ok: true, paused: was, now: S.Player.isPlaying() };
      }
      default: return { ok: false, text: "Unknown command." };
    }
  }

  while (true) {
    try {
      const r = await fetch(URL + "/next", { cache: "no-store" });
      if (r.status === 200) {
        const c = await r.json();
        let rep;
        try { rep = await run(c); } catch (e) { rep = { ok: false, text: "Spotify error: " + (e?.message || e) }; }
        rep.id = c.id;
        await fetch(URL + "/reply", { method: "POST", body: JSON.stringify(rep) });
      } else if (r.status !== 204) {
        await sleep(5000);
      }
    } catch (e) {
      await sleep(3000);                     // Jarvis is off: try again quietly
    }
  }
})();
