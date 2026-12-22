// Run from the repository root with playwright-core installed and Chrome available.
const { chromium } = require("playwright-core");
const { readFileSync } = require("fs");
const http = require("http");
const types = { js: "text/javascript", wasm: "application/wasm", html: "text/html", webmanifest: "application/manifest+json" };
const server = http.createServer((req, res) => {
  const path = req.url === "/" ? "/index.html" : req.url;
  if (path.includes("..")) return res.end();
  try {
    const data = readFileSync("public" + path);
    res.setHeader("Content-Type", types[path.split(".").pop()] || "application/octet-stream");
    res.end(data);
  } catch {
    res.writeHead(404);
    res.end();
  }
});
server.listen(0, "127.0.0.1", async () => {
  let browser;
  try {
    browser = await chromium.launch({ executablePath: process.env.CHROME_EXECUTABLE || "/usr/bin/google-chrome", args: ["--enable-unsafe-swiftshader"] });
    const app = "http://127.0.0.1:" + server.address().port;
    const pages = await Promise.all([0, 1].map(async () => {
      const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
      page.on("pageerror", (err) => console.error(err));
      page.on("console", (m) => {
        if (m.type() === "error") console.log(m.text().slice(0, 200));
      });
      await page.goto(app);
      await page.waitForFunction(() => navigator.serviceWorker.controller !== null);
      await page.context().setOffline(true);
      await page.reload();
      await page.context().setOffline(false);
      await page.route("**/*", (r) => r.abort());
      await page.waitForSelector("flt-semantics-placeholder", { state: "attached" });
      await page.evaluate(() => document.querySelector("flt-semantics-placeholder").click());
      return page;
    }));
    const [host, guest] = pages;
    async function tap(page, text) {
      const button = page.getByRole("button", { name: text, exact: true });
      await button.waitFor({ timeout: 4e4 });
      await button.evaluate((b) => b.click());
      await page.waitForTimeout(800);
    }
    async function code(page) {
      await page.waitForFunction(() => document.querySelector("#outgoing")?.value, {}, { timeout: 12e3 });
      return page.evaluate(() => {
        const canvas = document.querySelector("#pocket-pair canvas");
        const { width: w, height: h } = canvas;
        const decoded = PocketQR.scan(canvas.getContext("2d").getImageData(0, 0, w, h).data, w, h);
        if (decoded?.data !== document.querySelector("#outgoing").value) throw Error("QR failed");
        return canvas.toDataURL();
      });
    }
    async function apply(p, data) {
      await p.evaluate(async (data2) => {
        const image = new Image();
        image.src = data2;
        await image.decode();
        const canvas = document.createElement("canvas");
        canvas.width = canvas.height = image.width;
        const draw = () => canvas.getContext("2d").drawImage(image, 0, 0);
        draw();
        navigator.mediaDevices.getUserMedia = async () => {
          const stream = canvas.captureStream(10);
          const timer = setInterval(() => {
            if (stream.active) draw();
            else clearInterval(timer);
          }, 90);
          return stream;
        };
      }, data);
      await p.locator("#scan").click();
    }
    try {
      await Promise.all(pages.map((p) => tap(p, "Hotspot game")));
      await tap(host, "Host game");
      await tap(host, "Invite player");
      await tap(guest, "Join game");
      await apply(guest, await code(host));
      await apply(host, await code(guest));
      await host.getByText("2 of 4 players connected", { exact: false }).first().waitFor({ timeout: 15e3 });
      console.log("Paired over WebRTC");
      await tap(host, "Start game");
      await host.getByText("Red die, unrolled").first().evaluate((die) => die.click());
      await guest.getByText(/Red rolled/).first().waitFor({ timeout: 9e3 });
      console.log("Host roll reached guest");
    } catch (e) {
      for (const page of pages) console.error(await page.locator("body").innerText());
      throw e;
    }
  } catch (e) {
    console.error(e);
    process.exitCode = 1;
  } finally {
    await browser?.close();
    server.close();
  }
});
