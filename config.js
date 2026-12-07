/*
 * Hold And Rent House — project settings.
 * Edit this file to point the game at your chain, token and pool.
 * Purchases stay switched off until tokenAddress and poolAddress are both set.
 */
window.HODL_CONFIG = {
  game: 'Hold And Rent House',
  token: 'HORNT',           // ticker shown in the game

  // Which network players pay on. Pick one of the keys in `chains`.
  chain: 'elysium-kinetiq',

  chains: {
    // Kinetiq's Elysium (Arbitrum Orbit chain settling to HyperEVM, gas in HYPE)
    'elysium-kinetiq-testnet': {
      chainId: 99801,
      name: 'Elysium Testnet',
      rpc: 'https://testnet-rpc.elysium.kinetiq.xyz',
      explorer: 'https://explorer-elysium-testnet.t.conduit.xyz',
      native: { name: 'HYPE', symbol: 'HYPE', decimals: 18 }
    },
    'elysium-kinetiq': {
      chainId: 99901,
      name: 'Elysium',
      rpc: 'https://rpc.elysium.kinetiq.xyz',
      explorer: 'https://elysium.kinetiq.xyz',
      native: { name: 'HYPE', symbol: 'HYPE', decimals: 18 }
    },
    // Vulcan Forged's Elysium L1 (gas in LAVA)
    'elysium-vulcan': {
      chainId: 1339,
      name: 'Elysium (Vulcan Forged)',
      rpc: 'https://elysium-rpc.vulcanforged.com',
      explorer: 'https://elysiumscan.vulcanforged.com',
      native: { name: 'LAVA', symbol: 'LAVA', decimals: 18 }
    }
  },

  tokenAddress: '0xF4710510DaD5c712eA824E7B90d7C6aa38E7E221',   // $HORNT
  poolAddress: '0x000000000000000000000000000000000000dEaD',    // receives every purchase; 0x…dEaD = burn
  shopAddress: '0xD28911C40F557CE985300B649b16d5fE1F360A5d',    // HodlShop on Elysium mainnet (records ownership on-chain)
  startBlock: 19309615,      // first block to scan when restoring direct-transfer purchases

  // Optional price overrides in whole tokens, by item id: { 1: 500, 101: 10 }
  // Must match the shop contract's listed prices (the contract price is what gets charged).
  prices: { 1: 5000000, 2: 3000000, 3: 4000000, 4: 2500000, 5: 2000000, 6: 6000000, 7: 3500000, 8: 8000000, 9: 1500000, 10: 3000000, 11: 1000000, 101: 100000, 102: 500000, 103: 1000000 },

  // Shown in Menu → Whitepaper & links. Placeholders and empty values are hidden.
  links: {
    web: 'https://www.rentedhouse.xyz',
    x: 'https://x.com/rentedhousrk',
    tg: '',
    buy: 'https://montramarkets.xyz/token/0xf4710510dad5c712ea824e7b90d7c6aa38e7e221'    // where to buy the token (launchpad or DEX page)
  }
};
