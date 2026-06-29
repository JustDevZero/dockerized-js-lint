// Baked-in flat config for the dockerized `jslint` wrapper.
//
// Targets classic browser JS (jQuery-era, non-module scripts) like the
// reCAPTCHA verifier and other static assets. Adjust globals/rules here and
// rebuild the image (build.sh) — projects don't need their own config.
import js from "@eslint/js";
import globals from "globals";

export default [
  js.configs.recommended,
  {
    languageOptions: {
      ecmaVersion: "latest",
      // These assets are plain <script> files, not ES modules.
      sourceType: "script",
      globals: {
        ...globals.browser,
        ...globals.jquery, // $ and jQuery
        // Third-party globals injected at runtime by external <script> tags.
        grecaptcha: "readonly",
        dataLayer: "writable",
        _mtm: "writable",
      },
    },
    rules: {
      // Pragmatic defaults: surface real bugs, don't drown in style noise.
      "no-unused-vars": "warn",
      "no-undef": "error",
      "no-console": "off",
    },
  },
  {
    // Never lint dependencies or build output.
    ignores: ["**/node_modules/**", "**/*.min.js", "**/dist/**", "**/vendor/**"],
  },
];
