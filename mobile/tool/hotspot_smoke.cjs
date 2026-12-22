// Run from the repository root with playwright-core installed and Chrome available.
const { chromium } = require("playwright-core");
const { readFileSync } = require("fs");
const http = require("http");
const { spawn } = require("node:child_process");
const { once } = require("node:events");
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
  const launcher = spawn("dart", ["tool/serve.dart"], { cwd: "mobile", stdio: ["ignore", "pipe", "inherit"] });
  try {
    await Promise.race([
      once(launcher.stdout, "data"),
      once(launcher, "exit").then(() => { throw Error("Could not start the PC launcher"); }),
    ]);
    browser = await chromium.launch({ executablePath: process.env.CHROME_EXECUTABLE || "/usr/bin/google-chrome", args: ["--enable-unsafe-swiftshader"] });
    const app = "http://127.0.0.1:" + server.address().port;
    const host = await browser.newPage({ viewport: {width: 400, height: 900} });
    const guest = await browser.newPage({ viewport: {width: 390, height: 844} });
    const pages = [host, guest];
    for (const page of pages) {
      page.on("pageerror", err => console.error(err));
      await page.route("**/*", route => {
        const url = new URL(route.request().url());
        if (url.origin === app || url.port === "41862") return route.continue();
        return route.abort();
      });
    }
    async function enableSemantics(page) {
      await page.waitForSelector("flt-semantics-placeholder", { state: "attached", timeout: 60000 });
      await page.evaluate(() => document.querySelector("flt-semantics-placeholder").click());
    }
    await Promise.all([host.goto("http://127.0.0.1:41862/"), guest.goto(app)]);
    await guest.waitForFunction(() => navigator.serviceWorker.controller !== null);
    await guest.context().setOffline(true);
    await guest.reload();
    await guest.context().setOffline(false);
    await Promise.all(pages.map(enableSemantics));
    async function tap(page, text) {
      const button = page.getByRole("button", { name: text, exact: true });
      await button.waitFor({ timeout: 4e4 });
      await button.evaluate((b) => b.click());
      await page.waitForTimeout(800);
    }
    async function code(page) {
      // Use the actual QR pixels rendered by Flutter, including the host IP and room code.
      const label = page.getByText(/Scan with your phone camera/).first();
      await label.waitFor({ timeout: 30000 });
      await page.waitForTimeout(600);
      const box = await label.boundingBox();
      const bytes = await page.screenshot({
        clip: { x: 105, y: box.y - 190, width: 190, height: 190 }
      });
      return "data:image/png;base64," + bytes.toString("base64");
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
      await tap(p, "Scan to join");
    }
    try {
      await tap(host, "Host game");
      await tap(guest, "Hotspot game");
      const invite = await code(host);
      await apply(guest, invite);
      await guest.waitForURL(url => url.port === "41862", {timeout: 20000});
      await enableSemantics(guest);
      await host.getByText("2 of 4 players connected", { exact: false }).first().waitFor({ timeout: 15e3 });
      console.log("Joined with one offline QR scan");
      await tap(host, "Start game");
      await guest.getByText("Roll to begin").first().waitFor({ timeout: 40000 });
      await host.getByText("Red die, unrolled").first().evaluate((die) => die.click());
      // A six can advance directly to the automatic move before a slow display paints the roll.
      const events = await Promise.all(pages.map(async page => {
        const result = page.getByText(/Red (rolled [1-5]|moved · 6)/).first();
        await result.waitFor({ timeout: 60000 });
        return (await result.innerText()).match(/Red (rolled [1-5]|moved · 6)/)[0];
      }));
      if (events[0] !== events[1]) throw Error("Players saw different rolls");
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
    launcher.kill();
    server.close();
  }
});
