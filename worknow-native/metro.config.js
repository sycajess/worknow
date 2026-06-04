const { getDefaultConfig } = require('expo/metro-config');

/** @type {import('expo/metro-config').MetroConfig} */
const config = getDefaultConfig(__dirname);

// pdfjs-dist (CV autofill on web)
config.resolver.assetExts = [...config.resolver.assetExts, 'cjs'];

module.exports = config;
