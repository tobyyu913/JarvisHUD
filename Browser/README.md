# Background Chromium

The Apple Silicon DMG includes Chromium Headless Shell, Node.js, Playwright and ipaddr.js. No browser installation, npm command or search API key is required on the target Mac.

For a source build, install Node.js and npm, then run `./build.sh` at the repo root. The build verifies the standalone Node archive by SHA-256, installs the locked dependencies, and copies the matching Playwright headless shell and license notices into the app. The first build needs internet access. Update the runtime and browser pins when shipping security updates.

Each search uses a fresh muted browser. Search terms go to Bing and Wikipedia, and to Google News for news queries or fallback. Public HTTPS page reads use a separate IPv4 request and extract text in Chromium. Browser scripts and subresources are disabled. Authenticated, redirected and JavaScript-only pages may not work. Results may be passed to the AI provider answering the question.
