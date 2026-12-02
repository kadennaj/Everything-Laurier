const listing = require('./app-store-listing.json');

module.exports = {
  configVersion: 0,
  apple: {
    version: listing.version,
    copyright: listing.copyright,
    info: {
      [listing.locale]: {
        title: listing.name,
        subtitle: listing.subtitle,
        privacyPolicyUrl: listing.privacyPolicyUrl,
        privacyChoicesUrl: listing.privacyPolicyUrl,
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
