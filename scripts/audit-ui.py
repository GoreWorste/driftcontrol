"""Обходит страницы всех ролей на ПК и телефоне: скриншоты, ошибки консоли и API, горизонтальный скролл."""
import json
import sys
from pathlib import Path
from playwright.sync_api import sync_playwright

BASE = "http://127.0.0.1:5173"
OUT = Path(__file__).resolve().parents[1] / "delivery" / "ui-audit"
OUT.mkdir(parents=True, exist_ok=True)

PAGES = {
    "chief": ["/", "/championships", "/stages", "/applications", "/teams", "/dictionaries", "/audit",
              "/me", "/me/profile", "/me/settings", "/me/reports", "/me/admin", "/me/work"],
    "organizer": ["/", "/stages", "/applications", "/imports/applications", "/teams", "/me/work"],
    "judge": ["/", "/stages", "/applications", "/me/judging"],
    "driver1": ["/", "/stages", "/applications", "/me", "/me/cars", "/me/applications", "/me/results", "/me/profile"],
    "dba": ["/", "/dba", "/dba/backups", "/dba/maintenance", "/dba/performance", "/dba/privileges",
            "/dba/emergency", "/audit", "/me/admin"],
}
VIEWPORTS = {"desk": (1440, 900), "mob": (390, 844)}


def main():
    only = sys.argv[1:]
    report = []
    with sync_playwright() as p:
        browser = p.chromium.launch(channel="msedge")
        for vp, (w, h) in VIEWPORTS.items():
            for login, paths in PAGES.items():
                if only and login not in only:
                    continue
                ctx = browser.new_context(viewport={"width": w, "height": h}, locale="ru-RU")
                page = ctx.new_page()
                errors = []
                page.on("console", lambda m: m.type == "error" and errors.append(m.text[:200]))
                page.on("response", lambda r: r.status >= 400 and "/api/" in r.url and errors.append(f"{r.status} {r.url}"))
                page.goto(BASE + "/login")
                page.fill('input[placeholder="Введите логин"]', login)
                page.fill('input[type="password"]', "password123")
                page.click('button[type="submit"]')
                page.wait_for_url(lambda url: "/login" not in url, timeout=15000)
                for path in paths:
                    errors.clear()
                    page.goto(BASE + path)
                    page.wait_for_load_state("networkidle")
                    page.wait_for_timeout(900)
                    overflow = page.evaluate("document.documentElement.scrollWidth - window.innerWidth")
                    name = f"{vp}_{login}_{path.strip('/').replace('/', '_') or 'home'}"
                    page.screenshot(path=str(OUT / f"{name}.png"), full_page=vp == "mob")
                    report.append({"shot": name, "url": page.url.replace(BASE, ""), "overflowX": overflow, "errors": list(errors)})
                    print(name, page.url.replace(BASE, ""), "overflow", overflow, errors[:3])
                ctx.close()
        browser.close()
    (OUT / "report.json").write_text(json.dumps(report, ensure_ascii=False, indent=1), encoding="utf-8")


if __name__ == "__main__":
    main()
