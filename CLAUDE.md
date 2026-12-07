# Hold And Rent House — context for Claude Code

Live at https://www.rentedhouse.xyz (Vercel project `hodl-house`, deploy with `npx vercel deploy --prod` from the repo root; old URL hodl-house.vercel.app still works). Ticker $HORNT. A 3D crypto-themed landlord tycoon (a remake of the mechanics of "Papi Kos Simulator", with all-original art and names). Static site: no build step.

## Files
- `index.html` — the whole game, one file: UI (HUD, rails, dock, sheets, room panel), simulation, 3D world (three.js r128 from cdnjs, plus a 2D canvas fallback), wallet + on-chain shop, local saves.
- `config.js` — `window.HODL_CONFIG`: chain preset, token/pool/shop addresses, price overrides, links. Purchases stay disabled until `tokenAddress` and `poolAddress` are valid.
- `contracts/HodlShop.sol` — optional shop: `buy(itemId)` pulls the token straight from buyer to pool, records non-consumable ownership, `ownedItems(addr)` for restore. Not audited. Compiles with solc 0.8.24; Foundry tests in `test/HodlShop.t.sol` (run `forge test`; `HodlShopElysiumForkTest` reruns the suite on a fork of Elysium testnet 99801).
- `.github/workflows/pages.yml` — GitHub Pages deploy (copies index.html + config.js).

## Where things are in index.html
- `CFG` (merged with `window.HODL_CONFIG`), static data (`FAC`, `ARCH`, `PLOTS`, `SPEC`, `BLD`, `BIZ`, `SHARED`, `STAFF`, `ADS`, `COINS`, `MIS`, `DECOR`, `PAINT`, `PETS`, `FRAMES`, `UNL`).
- State `S`, saved to localStorage key `hodlhouse.save.v1`; `migrate()` fills new fields on old saves.
- Simulation: `onHour`, `onDay`, `onMonth`; 1 game day = 24 s at 1x.
- On-chain module: `ONCHAIN` items (ids 1–11 exclusive, 101–103 gem packs), `W3` (raw EIP-1193 + hand-encoded ABI; selectors verified with keccak), `chainQuote` → `chainPay` (direct `transfer` to pool, or `approve` + `buy` on the shop) → receipt log verification → `grant`; `chainRestore` reads `ownedItems` or scans Transfer logs.
- 3D: `init3D()` builds static scene (city grid, harbour, traffic, people via merged vertex-colour `person()`), `build()` rebuilds the dynamic layer when `sigOf()` changes; rooms have interiors (`roomInside`, `decor3d`), exclusives in `exclRoof` / `exclGround` / `fireworks`.
- Debug: open with `#debug` to get `window.__g` (state, `onDay`, `onHour`, `ACT`, `openSheet`).

## Open decisions / next steps
1. Config now defaults to Kinetiq Elysium mainnet `elysium-kinetiq` (99901, RPC https://rpc.elysium.kinetiq.xyz, explorer https://elysium.kinetiq.xyz). Options: Kinetiq's (HYPE gas; testnet 99801 with RPC https://testnet-rpc.elysium.kinetiq.xyz; mainnet chain ID 99901 reported but RPC not yet published) or Vulcan Forged's (1339, LAVA).
2. Owner decided 2026-12-06: purchases are burned. `poolAddress` is `0x…dEaD` (`isBurn()` switches the game wording). $HORNT CA `0xF4710510DaD5c712eA824E7B90d7C6aa38E7E221` (Montra launch 2026-12-07, ~$0.0000026 at launch). Production shop `0xD28911C40F557CE985300B649b16d5fE1F360A5d` deployed, pool `0x…dEaD`, see `deployments/99901.json`. Items listed 2026-12-07 at 10,000x the original prices (Founder Pass 5M HORNT, see README table), `setItems` tx 0x230d…fd10. config.js has tokenAddress, shopAddress and matching `prices` (the shop list shows those; keep them in sync with the contract on any price change). Never clear shopAddress while tokenAddress is set: direct mode would charge config prices with no on-chain record.
3. Compiled and tested (unit, testnet fork, mainnet fork, game E2E on a mainnet fork). Mainnet smoke test passed 2026-12-06 with a test token: `deployments/99901-smoke.json`, rerun with `script/SmokeTest.s.sol`. Still to do: deploy the real shop once the token exists and list items with `setItems` (ids/prices in README).
4. Push to `github.com/lkus-app/hodl-house` and enable Pages (Settings → Pages → Source: GitHub Actions).
5. Known limits: saves are local and editable; leaderboard players are sample data; on mobile the full 3D scene is heavy (Menu → Graphics → Low).

## Testing that was done
Headless Chrome with a three.js stub + mock EIP-1193 wallet: both payment modes, restore, gem packs, save code round-trip, 95-day simulation — no errors. Real three.js was verified in the owner's Chrome for the character code only.
