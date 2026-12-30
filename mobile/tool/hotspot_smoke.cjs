// Run from the repository root with playwright-core installed and Chrome available.
const { chromium, devices } = require("playwright-core");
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
    const guest = await browser.newPage({ ...devices["Pixel 5"], viewport: {width: 390, height: 844} });
    const pages = [host, guest];
    await guest.addInitScript(() => {
      window.WebSocket = class extends WebSocket {
        constructor(...args) {
          super(...args);
          if (/\/(play\/|resume)/.test(this.url)) window.matchSocket = this;
        }
      };
    });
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
      // Flutter mobile enables accessibility only on a centered click.
      await page.evaluate(() => {
        const target = document.querySelector("flt-semantics-placeholder");
        const rect = target.getBoundingClientRect();
        target.dispatchEvent(new MouseEvent("click", {
          clientX: rect.left + rect.width / 2, clientY: rect.top + rect.height / 2,
          bubbles: true,
        }));
      });
    }
    await Promise.all([host.goto(app), guest.goto(app)]);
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
      // Use the actual QR pixels rendered by Flutter, including the host IP and join mode.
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
      for (const page of pages) {
        await page.getByText(/Developed by Natnael Ashenafi/).first().waitFor();
        const body = await page.locator("body").innerText();
        if (!body.includes("Inspired by Yash Kumar Saini") || !body.includes("Mini Militia")) {
          throw Error("Missing inspiration credit");
        }
      }
      if (await guest.getByRole("button", {name:"Host game", exact:true}).count()) {
        throw Error("Mobile browser should join through the scanner");
      }
      await tap(host, "Host game");
      await tap(host, "Open PC launcher");
      await host.waitForURL("http://127.0.0.1:41862/");
      await enableSemantics(host);
      await tap(host, "Host game");
      await tap(guest, "Hotspot game");
      const invite = await code(host);
      await apply(guest, invite);
      await guest.waitForURL(url => url.port === "41862", {timeout: 20000});
      await enableSemantics(guest);
      await host.getByText("2 of 4 players connected", { exact: false }).first().waitFor({ timeout: 15e3 });
      if (!await guest.evaluate(() => new URL(window.matchSocket.url).pathname === "/play/open")) {
        throw Error("New lobby should be open by default");
      }
      console.log("Joined open room with one offline QR scan");
      await tap(host, "Start game");
      await guest.getByText("Roll to begin").first().waitFor({ timeout: 40000 });
      const redDie = page => page.getByText("Red die, unrolled").first();
      const before = await Promise.all(pages.map(page => redDie(page).boundingBox()));
      await tap(host, "Rotate board");
      const after = await Promise.all(pages.map(page => redDie(page).boundingBox()));
      if (after[0].x >= before[0].x || after[1].x !== before[1].x || after[1].y !== before[1].y) {
        throw Error("Rotating the host should only move the host's view");
      }
      console.log("Host rotated independently of guest");
      await redDie(host).evaluate((die) => die.click());
      // A six can advance directly to the automatic move before a slow display paints the roll.
      const events = await Promise.all(pages.map(async page => {
        const result = page.getByText(/Red (rolled [1-5]|moved · 6)/).first();
        await result.waitFor({ timeout: 60000 });
        return (await result.innerText()).match(/Red (rolled [1-5]|moved · 6)/)[0];
      }));
      if (events[0] !== events[1]) throw Error("Players saw different rolls");
      console.log("Host roll reached guest");
      await guest.evaluate(() => window.matchSocket.close());
      await guest.waitForFunction(() => window.matchSocket?.url.includes("/resume?") &&
        window.matchSocket.readyState === WebSocket.OPEN);
      await guest.getByText("Reconnecting…").waitFor({state:"hidden"});
      console.log("Guest reconnected without another scan");
      await host.keyboard.press("Shift");
      await host.evaluate(async () => {
        for (const name of ["move", "home", "win"]) {
          await window.pocketSound(name);
          if (!source?.buffer?.duration) throw Error(name + " did not decode");
        }
        await window.pocketSound("");
        if (source) throw Error("Mute did not stop sound");
      });
      console.log("Offline sound playback and mute passed");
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
