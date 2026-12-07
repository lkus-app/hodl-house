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

  tokenAddress: '',   // ERC-20 contract of the project token, e.g. '0x1234…'
  poolAddress: '0x000000000000000000000000000000000000dEaD',    // receives every purchase; 0x…dEaD = burn
  shopAddress: '',    // optional: deployed contracts/HodlShop.sol (records ownership on-chain)
  startBlock: 0,      // first block to scan when restoring direct-transfer purchases

  // Optional price overrides in whole tokens, by item id: { 1: 500, 101: 10 }
  prices: {},

  // Shown in Menu → Whitepaper & links. Placeholders and empty values are hidden.
  links: {
    web: 'https://www.rentedhouse.xyz',
    x: 'https://x.com/rentedhousrk',
    tg: '',
    buy: 'https://montramarkets.xyz/token/0xf4710510dad5c712ea824e7b90d7c6aa38e7e221'    // where to buy the token (launchpad or DEX page)
  }
};
