// npm i playwright   (no browser download needed: we attach to the running Agent Browser)
const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.connectOverCDP('http://127.0.0.1:9222');
  const context = browser.contexts()[0];          // the real, logged-in profile
  const page = await context.newPage();           // own tab
  await page.goto('https://example.com');
  console.log(await page.title());
  await page.close();                             // close only our tab
  await browser.close();                          // disconnects; the browser keeps running
})();
