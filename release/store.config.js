const listing = require('./app-store-listing.json');

module.exports = {
  configVersion: 0,
  apple: {
    version: listing.version,
    info: {
      [listing.locale]: {
        description: listing.description,
        keywords: listing.keywords.split(','),
        releaseNotes: listing.whatsNew,
        promoText: listing.promotionalText,
        supportUrl: listing.supportUrl,
        marketingUrl: listing.marketingUrl,
      },
    },
  },
};
