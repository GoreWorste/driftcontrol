"""Снимает скриншоты интерфейса DriftControl и Adminer для пояснительной записки."""
import sys
from pathlib import Path
from playwright.sync_api import sync_playwright

BASE = "http://127.0.0.1:5173"
OUT = Path(__file__).resolve().parents[1] / "delivery" / "screens"
OUT.mkdir(parents=True, exist_ok=True)

PLAN = {
    None: [("public", "/public"), ("login", "/login")],
    "chief": [("chief_dashboard", "/"), ("chief_stages", "/stages"), ("chief_dictionaries", "/dictionaries"),
              ("chief_reports", "/me/reports"), ("chief_audit", "/audit"), ("chief_teams", "/teams")],
    "organizer": [("org_applications", "/applications"), ("org_import", "/imports/applications"),
                  ("org_work", "/me/work"), ("org_tickets", "/tickets")],
    "judge": [("judge_judging", "/me/judging"), ("judge_dashboard", "/")],
    "driver1": [("driver_dashboard", "/"), ("driver_applications", "/me/applications"), ("driver_cars", "/me/cars"),
                ("driver_results", "/me/results"), ("driver_forbidden", "/dictionaries")],
    "dba": [("dba_dashboard", "/"), ("dba_health", "/dba"), ("dba_backups", "/dba/backups"), ("dba_privileges", "/dba/privileges"),
            ("dba_performance", "/dba/performance"), ("dba_matrix", "/me/admin"), ("dba_forbidden", "/applications")],
}


def settle(page):
    page.wait_for_load_state("networkidle")
    page.wait_for_timeout(1500)


def capture_mobile(browser):
    """Три экрана телефона организатора, склеенные в один рисунок."""
    from PIL import Image
    ctx = browser.new_context(viewport={"width": 390, "height": 844}, device_scale_factor=2, locale="ru-RU")
    page = ctx.new_page()
    page.goto(BASE + "/login")
    page.fill('input[placeholder="Введите логин"]', "organizer")
    page.fill('input[type="password"]', "password123")
    page.click('button[type="submit"]')
    page.wait_for_url(lambda url: "/login" not in url, timeout=15000)
    parts = []
    for name, path, menu in (("m1", "/", False), ("m2", "/applications", False), ("m3", "/stages", True)):
        page.goto(BASE + path)
        settle(page)
        if menu:
            page.click("header button")
            page.wait_for_timeout(700)
        file = OUT / f"mobile_{name}.png"
        page.screenshot(path=str(file))
        parts.append(Image.open(file))
    ctx.close()
    gap = 40
    w, h = parts[0].size
    sheet = Image.new("RGB", (w * 3 + gap * 2, h), "white")
    for i, part in enumerate(parts):
        sheet.paste(part, (i * (w + gap), 0))
    sheet.save(OUT / "mobile_set.png")
    print("ok mobile_set")


def capture_guest(browser):
    """Публичный сайт: вход зрителя, бронь из аккаунта, «Мои билеты», возврат."""
    ctx = browser.new_context(viewport={"width": 1440, "height": 900}, locale="ru-RU")
    page = ctx.new_page()
    page.goto(BASE + "/public")
    settle(page)
    page.locator("#results").scroll_into_view_if_needed()
    page.wait_for_timeout(600)
    page.locator("#results").screenshot(path=str(OUT / "public_results.png"))
    page.locator("#calendar").screenshot(path=str(OUT / "public_calendar.png"))
    page.goto(BASE + "/login")
    page.fill('input[placeholder="Введите логин"]', "guest")
    page.fill('input[type="password"]', "password123")
    page.click('button[type="submit"]')
    page.wait_for_url(lambda url: "/login" not in url, timeout=15000)
    page.goto(BASE + "/public")
    settle(page)
    page.get_by_role("button", name="Забронировать билет").first.click()
    page.fill('input[autocomplete="tel"]', "9001234567")
    page.screenshot(path=str(OUT / "guest_booking.png"))
    page.get_by_role("button", name="Забронировать", exact=True).click()
    page.wait_for_selector('[data-testid="ticket-code"]', timeout=10000)
    page.wait_for_timeout(500)
    page.screenshot(path=str(OUT / "guest_ticket.png"))
    page.get_by_role("button", name="Готово").click()
    page.locator("#tickets").scroll_into_view_if_needed()
    page.wait_for_timeout(1200)
    page.locator("#tickets").screenshot(path=str(OUT / "guest_my_tickets.png"))
    page.get_by_role("button", name="Вернуть билеты").first.click()
    page.wait_for_timeout(500)
    page.screenshot(path=str(OUT / "guest_return.png"))
    page.get_by_role("button", name="Оставить").click()
    ctx.close()
    ctx = browser.new_context(viewport={"width": 390, "height": 844}, device_scale_factor=2, locale="ru-RU")
    page = ctx.new_page()
    page.goto(BASE + "/public")
    settle(page)
    page.screenshot(path=str(OUT / "guest_mobile.png"))
    ctx.close()
    print("ok guest")


def main():
    with sync_playwright() as p:
        browser = p.chromium.launch(channel="msedge")
        if "guest" in sys.argv[1:]:
            capture_guest(browser)
            browser.close()
            return
        only_adminer = "adminer" in sys.argv[1:]
        if not only_adminer:
            capture_guest(browser)
        for login, shots in ({} if only_adminer else PLAN).items():
            ctx = browser.new_context(viewport={"width": 1440, "height": 900}, locale="ru-RU")
            page = ctx.new_page()
            if login:
                page.goto(BASE + "/login")
                page.fill('input[placeholder="Введите логин"]', login)
                page.fill('input[type="password"]', "password123")
                page.click('button[type="submit"]')
                page.wait_for_url(lambda url: "/login" not in url, timeout=15000)
                settle(page)
            for name, path in shots:
                page.goto(BASE + path)
                settle(page)
                page.screenshot(path=str(OUT / f"{name}.png"))
                print("ok", name, page.url)
            ctx.close()

        if not only_adminer:
            capture_mobile(browser)
        ctx = browser.new_context(viewport={"width": 1440, "height": 900})
        page = ctx.new_page()
        page.goto("http://127.0.0.1:8080/")
        page.select_option('select[name="auth[driver]"]', "pgsql")
        page.fill('input[name="auth[server]"]', "postgres")
        page.fill('input[name="auth[username]"]', "driftcontrol")
        page.fill('input[name="auth[password]"]', "driftcontrol")
        page.fill('input[name="auth[db]"]', "driftcontrol")
        page.click('input[type="submit"]')
        page.wait_for_load_state("networkidle")
        page.goto("http://127.0.0.1:8080/?pgsql=postgres&username=driftcontrol&db=driftcontrol&ns=public")
        page.wait_for_load_state("networkidle")
        page.screenshot(path=str(OUT / "adminer_tables.png"))
        page.goto("http://127.0.0.1:8080/?pgsql=postgres&username=driftcontrol&db=driftcontrol&ns=public&sql=")
        page.evaluate("""query => {
            const area = document.querySelector('textarea[name=query]');
            area.value = query;
            area.form.submit();
        }""", "SELECT r.code AS role, count(*) AS users\nFROM users u JOIN user_roles ur ON ur.user_id = u.id\nJOIN roles r ON r.id = ur.role_id\nGROUP BY r.code ORDER BY users DESC;")
        page.wait_for_load_state("networkidle")
        page.screenshot(path=str(OUT / "adminer_users.png"))
        print("ok adminer")
        browser.close()


if __name__ == "__main__":
    main()
