// Walks both starting apps the same way, and prints where they differ in what a
// page says, what can be done on it, or what it asks of the API.
import { chromium } from "playwright";

const apps = { purist: "http://localhost:3001", rulist: "http://localhost:3002" };

const click = (role, name) => page => page.getByRole(role, { name, exact: true }).click();
const fill = (name, text) => page => page.getByRole("textbox", { name }).fill(text);
const pick = (role, name, option) => async page => {
  await page.getByRole(role, { name }).click();
  await page.getByRole("option", { name: option, exact: true }).click();
};
const open = path => (page, base) => page.goto(base + path);

const steps = {
  "home, the tickets": open("/"),
  "tickets in progress": pick("combobox", "Status", "In Progress"),
  "all tickets again": pick("combobox", "Status", "All"),
  "a ticket from the list": click("link", "Payment was taken twice"),
  "its customer": click("link", "Ada Brooks"),
  "a ticket of the customer": click("link", "Add a second user"),
  "back to the tickets": click("link", "Back"),
  "the customers": click("link", "Customers"),
  "a search": fill("Search", "lo"),
  "a search finding none": fill("Search", "nobody"),
  "a customer with no ticket": open("/customers/8"),
  "a resolved ticket": open("/tickets/1"),
  "the form": open("/tickets/new"),
  "the form sent empty": click("button", "Open Ticket"),
  "a subject too long": fill("Subject", "x".repeat(81)),
  "a customer picked": pick("button", "Customer", "Bora Aydin"),
  "a priority picked": pick("combobox", "Priority", "High"),
  "sent with a long subject": click("button", "Open Ticket"),
  "a subject": fill("Subject", "Truck is late"),
  "a description": fill("Description", "Two hours now.\nStill waiting."),
  "the ticket opened": click("button", "Open Ticket"),
  "a missing ticket": open("/tickets/999"),
  "a missing customer": open("/customers/999")
};

async function walk(browser, base) {
  const page = await browser.newPage();
  page.setDefaultTimeout(8000);

  let requests = [];
  page.on("request", request => {
    const { pathname, search } = new URL(request.url());
    if(pathname.startsWith("/api/")) {
      requests.push(`${request.method()} ${pathname}${search} ${request.postData() ?? ""}`.trim());
    }
  });
  const errors = [];
  page.on("pageerror", error => errors.push(`error: ${error.message}`));

  const seen = {};
  for(const [name, step] of Object.entries(steps)) {
    requests = [];
    await step(page, base);
    await page.waitForLoadState("networkidle");
    await page.waitForTimeout(500);
    seen[name] = [
      `title: ${await page.title()}`,
      `address: ${page.url().slice(base.length)}`,
      ...requests.sort(),
      ...errors.splice(0),
      ...(await page.locator("body").ariaSnapshot()).replace(/\d+:\d+ [AP]M/g, "<time>").split("\n")
    ];
  }

  return seen;
}

const browser = await chromium.launch();
const [purist, rulist] = await Promise.all(Object.values(apps).map(base => walk(browser, base)));
await browser.close();

// both could fail alike, so the walk's last form has to end on its ticket
let differing = purist["the ticket opened"][1] === "address: /tickets/10" ? 0 : 1;
if(differing) { console.log("NO TICKET: the form didn't open one"); }
for(const name of Object.keys(steps)) {
  const only = (a, b) => a.filter(line => !b.includes(line));
  const lines = [
    ...only(purist[name], rulist[name]).map(line => `  purist: ${line.trim()}`),
    ...only(rulist[name], purist[name]).map(line => `  rulist: ${line.trim()}`)
  ];
  const same = purist[name].join("\n") === rulist[name].join("\n");
  if(!same) { differing++; }
  console.log(`${same ? "same" : "DIFFERENT"}: ${name}, ${purist[name][1]}`);
  if(!same) { console.log(lines.join("\n") || "  the same lines in another order"); }
}
process.exitCode = differing ? 1 : 0;
