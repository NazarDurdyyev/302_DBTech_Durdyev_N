import csv
import os
import re
import time


def sql_quote(val):
    if val is None or val == "":
        return "NULL"
    return "'" + str(val).replace("'", "''") + "'"


def parse_title_and_year(raw_title):
    s = (raw_title or "").strip()
    m = re.match(r"^(.*?)\s*\((\d{4})\)\s*$", s)
    if m:
        return m.group(1).strip(), int(m.group(2))
    return s, None


def main():
    t0 = time.perf_counter()
    base_dir = os.path.dirname(os.path.abspath(__file__))
    out_path = os.path.join(base_dir, "db_init.sql")

    lines = [
        "PRAGMA foreign_keys = OFF;",
        "BEGIN TRANSACTION;",
        "",
        "DROP TABLE IF EXISTS movies;",
        "DROP TABLE IF EXISTS ratings;",
        "DROP TABLE IF EXISTS tags;",
        "DROP TABLE IF EXISTS users;",
        "",
        "CREATE TABLE movies (",
        "    id INTEGER PRIMARY KEY,",
        "    title VARCHAR(255) NOT NULL,",
        "    year INTEGER,",
        "    genres VARCHAR(255)",
        ");",
        "",
        "CREATE TABLE ratings (",
        "    id INTEGER PRIMARY KEY AUTOINCREMENT,",
        "    user_id INTEGER NOT NULL,",
        "    movie_id INTEGER NOT NULL,",
        "    rating REAL NOT NULL,",
        "    timestamp INTEGER NOT NULL",
        ");",
        "",
        "CREATE TABLE tags (",
        "    id INTEGER PRIMARY KEY AUTOINCREMENT,",
        "    user_id INTEGER NOT NULL,",
        "    movie_id INTEGER NOT NULL,",
        "    tag VARCHAR(255),",
        "    timestamp INTEGER NOT NULL",
        ");",
        "",
        "CREATE TABLE users (",
        "    id INTEGER PRIMARY KEY,",
        "    name VARCHAR(128) NOT NULL,",
        "    email VARCHAR(128),",
        "    gender VARCHAR(16),",
        "    register_date VARCHAR(32),",
        "    occupation VARCHAR(64)",
        ");",
        "",
    ]

    movies_path = os.path.join(base_dir, "movies.csv")
    with open(movies_path, mode="r", encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f)
        for row in reader:
            movie_id = int(row["movieId"])
            title, year = parse_title_and_year(row["title"])
            genres = row.get("genres", "")
            year_sql = str(year) if year is not None else "NULL"
            lines.append(
                f"INSERT INTO movies (id, title, year, genres) VALUES "
                f"({movie_id}, {sql_quote(title)}, {year_sql}, {sql_quote(genres)});"
            )

    ratings_path = os.path.join(base_dir, "ratings.csv")
    with open(ratings_path, mode="r", encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f)
        for row in reader:
            user_id = int(row["userId"])
            movie_id = int(row["movieId"])
            rating = float(row["rating"])
            ts = int(row["timestamp"])
            lines.append(
                f"INSERT INTO ratings (user_id, movie_id, rating, timestamp) VALUES "
                f"({user_id}, {movie_id}, {rating}, {ts});"
            )

    tags_path = os.path.join(base_dir, "tags.csv")
    with open(tags_path, mode="r", encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f)
        for row in reader:
            user_id = int(row["userId"])
            movie_id = int(row["movieId"])
            tag = row.get("tag", "")
            ts = int(row["timestamp"])
            lines.append(
                f"INSERT INTO tags (user_id, movie_id, tag, timestamp) VALUES "
                f"({user_id}, {movie_id}, {sql_quote(tag)}, {ts});"
            )

    users_path = os.path.join(base_dir, "users.txt")
    with open(users_path, mode="r", encoding="utf-8", newline="") as f:
        for line in f:
            line = line.rstrip("\r\n")
            if not line.strip():
                continue
            parts = line.split("|")
            if len(parts) < 6:
                continue
            uid = int(parts[0])
            name = parts[1]
            email = parts[2]
            gender = parts[3]
            reg_date = parts[4]
            occupation = parts[5]
            lines.append(
                f"INSERT INTO users (id, name, email, gender, register_date, occupation) VALUES "
                f"({uid}, {sql_quote(name)}, {sql_quote(email)}, {sql_quote(gender)}, "
                f"{sql_quote(reg_date)}, {sql_quote(occupation)});"
            )

    lines.append("")
    lines.append("COMMIT;")

    with open(out_path, mode="w", encoding="utf-8", newline="\n") as out:
        out.write("\n".join(lines) + "\n")

    elapsed = time.perf_counter() - t0
    print(f"Generated {out_path} in {elapsed:.3f}s")


if __name__ == "__main__":
    main()
