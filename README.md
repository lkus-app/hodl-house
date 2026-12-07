# Hold And Rent House

Play at **https://www.rentedhouse.xyz** (Vercel). Token: $HORNT on Elysium.

A crypto-themed landlord tycoon in 3D. Rent rooms to devs, degens and whales, upgrade and decorate them, grow one run-down house into a city block, and buy on-chain exclusives with the project token.

Everything runs in the browser: one `index.html`, a `config.js` for your project settings, and [three.js](https://threejs.org) loaded from cdnjs. No build step and no server.

## Run it locally

Open `index.html` through any static server (opening the file directly works too, except for wallets, which need `http(s)://`):

```sh
python3 -m http.server 8080
# then visit http://localhost:8080
```

## Saving progress

- The game saves to the player's browser (`localStorage`) every few seconds, when the tab is hidden and when it closes.
- **House → Account → Save & load** (also in **Menu**) lets players save now, download a save file, copy a save code, and load either one back, to back up progress or move it to another browser.
- On-chain exclusives can always be restored from the wallet with **Restore purchases**, even on a fresh browser.

## On-chain purchases

Players pay with the project token on Elysium. Every payment goes **straight from the player's wallet to the pool wallet**; the game never holds funds.

Edit `config.js`:

| Setting | What it is |
| --- | --- |
| `chain` | Which network to use: `elysium-kinetiq-testnet`, `elysium-kinetiq` or `elysium-vulcan` (edit the presets if your chain details differ) |
| `tokenAddress` | Your project token's ERC-20 contract |
| `poolAddress` | Where every purchase goes. Set to `0x000000000000000000000000000000000000dEaD`: every payment is burned, and the game says so |
| `shopAddress` | Optional: the deployed `contracts/HodlShop.sol` |
| `startBlock` | Where to start scanning when restoring direct-transfer purchases |
| `prices` | Optional price overrides in whole tokens, by item id |

Purchases stay switched off ("opening soon") until `tokenAddress` and `poolAddress` are both valid addresses.

> Two networks are called Elysium: Kinetiq's chain (gas in HYPE, testnet chain ID 99801, mainnet 99901) and Vulcan Forged's chain (gas in LAVA, chain ID 1339). Check the preset you pick against the official docs before launch. The Kinetiq mainnet RPC is left blank until it is published.

### Two ways to take payment

1. **Direct transfer (no contract).** Leave `shopAddress` empty. The game asks the wallet for a plain `transfer(pool, amount)`, waits for the receipt and only unlocks the item after it finds the matching `Transfer` event to the pool. **Restore purchases** scans `Transfer` logs from the wallet to the pool and matches amounts to item prices, so keep each exclusive's price unique.
2. **Shop contract (recommended).** Deploy `contracts/HodlShop.sol` with your token and pool, list the items with `setItems`, and put its address in `shopAddress`. Players approve once and call `buy(itemId)`. The contract forwards the tokens straight to the pool, records exclusive ownership on-chain, and **Restore purchases** reads `ownedItems(wallet)`. Prices come from the contract, so you can change them without redeploying the game.

Item ids (match these when you call `setItems`; prices are in whole tokens here, convert to base units for the contract):

| Id | Item | Price (HORNT, live on the shop) | Type |
| --- | --- | --- | --- |
| 1 | Founder Pass: +10% rent, 3rd builder, +30 gems per daily login | 5,000,000 | exclusive |
| 2 | Diamond Glass facade | 3,000,000 | exclusive |
| 3 | Rooftop helipad + helicopter | 4,000,000 | exclusive |
| 4 | Gold supercar on a turntable | 2,500,000 | exclusive |
| 5 | Laser-eyes billboard | 2,000,000 | exclusive |
| 6 | Whale superyacht (+$500/day) | 6,000,000 | exclusive |
| 7 | Golden bull plaza (+5 reputation) | 3,500,000 | exclusive |
| 8 | Legendary tenant: The Founder (3× rent) | 8,000,000 | exclusive |
| 9 | Laser-eyed Shiba pet | 1,500,000 | exclusive |
| 10 | Nightly fireworks (+3 happiness) | 3,000,000 | exclusive |
| 11 | On-chain OG title | 1,000,000 | exclusive |
| 101 | 100 gems | 100,000 | consumable |
| 102 | 550 gems | 500,000 | consumable |
| 103 | 1,200 gems | 1,000,000 | consumable |

### Deploying the shop contract (Foundry)

```sh
forge create contracts/HodlShop.sol:HodlShop \
  --rpc-url $ELYSIUM_RPC --private-key $DEPLOYER_KEY --broadcast \
  --constructor-args $TOKEN_ADDRESS $POOL_ADDRESS

# list items (prices in base units: 5,000,000 HORNT with 18 decimals = 5000000e18)
# keep config.js `prices` in sync: the shop list shows those, the contract price is what gets charged
cast send $SHOP "setItems(uint256[],uint128[],bool[])" \
  "[1,2,3,4,5,6,7,8,9,10,11,101,102,103]" \
  "[5000000e18,3000000e18,4000000e18,2500000e18,2000000e18,6000000e18,3500000e18,8000000e18,1500000e18,3000000e18,1000000e18,100000e18,500000e18,1000000e18]" \
  "[false,false,false,false,false,false,false,false,false,false,false,true,true,true]" \
  --rpc-url $ELYSIUM_RPC --private-key $DEPLOYER_KEY
```

Some Elysium RPCs reject transactions with a hard-coded 21,000 gas limit; let the wallet or Foundry estimate gas.

### Important limits

- **The contract is not audited.** Review and test it on testnet first.
- **Progress lives in the player's browser.** Anyone can edit their own local save, so in-game cash, levels and the leaderboard are not tamper-proof. On-chain ownership (with the shop contract) is the source of truth for exclusives. A server would be needed for a trusted leaderboard or anything with real-money value.
- The leaderboard and "other players" are sample data until a backend exists.

## Hosting

The live site is the Vercel project `hodl-house` with the domain `www.rentedhouse.xyz` (the bare `rentedhouse.xyz` redirects to it; DNS is on Vercel nameservers). Deploy from the repo root with `npx vercel deploy --prod`; `.vercelignore` limits the upload to `index.html` and `config.js`.

### GitHub Pages (mirror)

This repo includes `.github/workflows/pages.yml`. In the repo, open **Settings → Pages**, set **Source** to **GitHub Actions**, then push to `main`. The site appears at `https://<owner>.github.io/<repo>/`.

## Project layout

```
index.html            the game (UI, simulation, 3D world, wallet + shop)
config.js             chain, token, pool and price settings
contracts/HodlShop.sol optional on-chain shop
.github/workflows/    GitHub Pages deploy
```
