"""Обходит страницы под каждой ролью на десктопе и телефоне: скриншоты, горизонтальный скролл, ошибки консоли."""
import json
import sys
from pathlib import Path
from playwright.sync_api import sync_playwright

BASE = "http://127.0.0.1:5173"
OUT = Path(__file__).resolve().parents[1] / "delivery" / "ui-audit"
OUT.mkdir(parents=True, exist_ok=True)

PAGES = {
    None: ["/public", "/login", "/register"],
    "chief": ["/", "/championships", "/stages", "/applications", "/teams", "/dictionaries", "/audit", "/me", "/me/reports"],
    "organizer": ["/", "/stages", "/applications", "/imports/applications", "/me/work", "/tickets"],
    "judge": ["/", "/me/judging", "/applications"],
    "driver1": ["/", "/me", "/me/applications", "/me/cars", "/me/results", "/me/profile"],
    "dba": ["/", "/dba", "/dba/backups", "/dba/maintenance", "/dba/performance", "/dba/privileges", "/dba/emergency", "/audit", "/me/admin"],
}
VIEWPORTS = {"desk": (1440, 900), "mob": (390, 844)}


def main():
    only = set(sys.argv[1:])
    report = []
    with sync_playwright() as p:
        browser = p.chromium.launch(channel="msedge")
        for vp, (w, h) in VIEWPORTS.items():
            for login, paths in PAGES.items():
                if only and (login or "guest") not in only:
                    continue
                ctx = browser.new_context(viewport={"width": w, "height": h}, locale="ru-RU")
                page = ctx.new_page()
                errors = []
                page.on("console", lambda m: m.type == "error" and errors.append(m.text))
                page.on("response", lambda r: r.status >= 500 and errors.append(f"{r.status} {r.url}"))
                if login:
                    page.goto(BASE + "/login")
                    page.fill('input[placeholder="Введите логин"]', login)
                    page.fill('input[type="password"]', "password123")
                    page.click('button[type="submit"]')
                    page.wait_for_url(lambda url: "/login" not in url, timeout=15000)
                for path in paths:
                    errors.clear()
                    page.goto(BASE + path)
                    page.wait_for_load_state("networkidle")
                    page.wait_for_timeout(800)
                    overflow = page.evaluate("document.documentElement.scrollWidth - window.innerWidth")
                    name = f"{vp}_{login or 'guest'}_{path.strip('/').replace('/', '_') or 'root'}"
                    page.screenshot(path=str(OUT / f"{name}.png"), full_page=vp == "mob")
                    report.append({"shot": name, "url": page.url.replace(BASE, ""), "overflow": overflow, "errors": list(errors)})
                    print(name, page.url.replace(BASE, ""), "overflow", overflow, errors[:2])
                ctx.close()
        browser.close()
    (OUT / "report.json").write_text(json.dumps(report, ensure_ascii=False, indent=1), encoding="utf-8")


if __name__ == "__main__":
    main()
