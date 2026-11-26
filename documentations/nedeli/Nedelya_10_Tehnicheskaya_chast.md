# Неделя 10 Техническая документация

Подготовлена итоговая ПЗ: delivery/Poyasnitelnaya_zapiska_DriftControl.docx. Исходный текст: documentations/pz/04_Itogovaya_zapiska.md. В документе описаны инструменты, защитное программирование, отладка, архитектура, Git/CI, контейнеризация и характеристики программы.

Конфигурация CI: .github/workflows/ci.yml. Контейнеры: docker/Dockerfile, docker/docker-compose.yml и docker/docker-compose.app.yml. Локальная Compose-конфигурация включает PostgreSQL и Adminer; запуск `run-adminer-demo.bat` подготавливает схему и демо-данные, после чего запускает сайт и API с подключением к этой же БД. Полный контейнерный стек и удалённый workflow требуют проверки в доступном окружении.

Команды запуска, восстановления, тестов и сценарий защиты: delivery/START_HERE.md. Матрица всех требований: documentations/requirements-matrix.md.
