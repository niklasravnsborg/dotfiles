// Finicky on GitHub: https://github.com/johnste/finicky
// Search for integration on GitHub: https://github.com/search?q=filename%3A.finicky.js+Spotify&type=Code

import type { FinickyConfig } from "/Applications/Finicky.app/Contents/Resources/finicky.d.ts";

export default {
  defaultBrowser: "Radian",
  options: {
    checkForUpdates: false,
    hideIcon: true,
    logRequests: false,
  },
  handlers: [
    {
      match: "meet.google.com/*",
      browser: "Radian",
    },
    {
      match: "open.spotify.com/*",
      browser: "Spotify",
    },
    {
      match: "*.zoom.us/j/*",
      browser: "us.zoom.xos",
    },
    {
      match: /notion\.so\/.*[a-f0-9]{32}/,
      browser: "Notion",
    },
    {
      match: "mail.missiveapp.com/*",
      browser: "Missive",
    },
    {
      match: "www.figma.com/file/*",
      browser: "Figma",
    },
    {
      match: "app.t3.codes/threads/*",
      browser: "com.t3tools.t3code",
    },
  ],
} satisfies FinickyConfig;
