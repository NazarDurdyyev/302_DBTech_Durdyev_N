# Лабораторная работа 2. Подготовка скриптов для создания таблиц и добавления данных (Task02)

В каталоге `Task02` реализован процесс ETL для создания таблиц и загрузки данных в базу SQLite.

## Требования к окружению

* **Python 3** (версии 3.x) — требуется для работы утилиты `make_db_init.py`, которая считывает исходные файлы, преобразует данные и генерирует SQL-скрипт `db_init.sql`.
* **SQLite (`sqlite3`)** — консольный клиент SQLite для создания и наполнения базы данных (`movies_rating.db`; в задании также упоминается `db_init.db`, фактически база создаётся по команде `sqlite3 movies_rating.db < db_init.sql`).
* **Bash / Unix-подобная оболочка** (Linux, macOS, Git Bash или WSL) — для запуска скрипта `db_init.bat` с шебангом `#!/bin/bash`.

## Состав каталога и запуск

* `make_db_init.py` — утилита генерации скрипта `db_init.sql` (`DROP TABLE IF EXISTS`, `CREATE TABLE` и `INSERT INTO` для таблиц `movies`, `ratings`, `tags`, `users`).
* `db_init.sql` — сгенерированный SQL-скрипт создания таблиц и вставки записей.
* `db_init.bat` — скрипт запуска генерации SQL и загрузки данных в `movies_rating.db`.
* Исходные файлы данных из каталога `dataset`: `movies.csv`, `ratings.csv`, `tags.csv`, `users.txt`, а также `genres.txt` и `occupation.txt`.

Запуск из каталога `Task02`:

```bash
./db_init.bat