#!/bin/bash
chcp 65001

sqlite3 movies_rating.db < db_init.sql

echo "1. Найти все пары пользователей, оценивших один и тот же фильм. Устранить дубликаты, проверить отсутствие пар с самим собой. Для каждой пары должны быть указаны имена пользователей и название фильма, который они ценили. В списке оставить первые 100 записей."
echo --------------------------------------------------
sqlite3 movies_rating.db -box -echo "SELECT DISTINCT u1.name AS user1_name, u2.name AS user2_name, m.title AS movie_title FROM ratings r1 INNER JOIN ratings r2 ON r1.movie_id = r2.movie_id AND r1.user_id < r2.user_id INNER JOIN users u1 ON u1.id = r1.user_id INNER JOIN users u2 ON u2.id = r2.user_id INNER JOIN movies m ON m.id = r1.movie_id ORDER BY user1_name ASC, user2_name ASC, movie_title ASC LIMIT 100;"
echo " "

echo "2. Найти 10 самых свежих оценок от разных пользователей, вывести названия фильмов, имена пользователей, оценку, дату отзыва в формате ГГГГ-ММ-ДД."
echo --------------------------------------------------
sqlite3 movies_rating.db -box -echo "WITH ranked_ratings AS (SELECT r.id, r.user_id, r.movie_id, r.rating, r.timestamp, ROW_NUMBER() OVER (PARTITION BY r.user_id ORDER BY r.timestamp DESC, r.id DESC) AS rn FROM ratings r) SELECT m.title AS movie_title, u.name AS user_name, rr.rating AS rating, date(rr.timestamp, 'unixepoch') AS rating_date FROM ranked_ratings rr INNER JOIN users u ON u.id = rr.user_id INNER JOIN movies m ON m.id = rr.movie_id WHERE rr.rn = 1 ORDER BY rr.timestamp DESC, rr.id DESC LIMIT 10;"
echo " "

echo "3. Вывести в одном списке все фильмы с максимальным средним рейтингом и все фильмы с минимальным средним рейтингом. Общий список отсортировать по году выпуска и названию фильма. В зависимости от рейтинга в колонке \"Рекомендуем\" для фильмов должно быть написано \"Да\" или \"Нет\"."
echo --------------------------------------------------
sqlite3 movies_rating.db -box -echo "WITH movie_avg AS (SELECT m.id, m.title, m.year, AVG(r.rating) AS avg_rating FROM movies m INNER JOIN ratings r ON r.movie_id = m.id GROUP BY m.id, m.title, m.year), bounds AS (SELECT MAX(avg_rating) AS max_r, MIN(avg_rating) AS min_r FROM movie_avg) SELECT ma.title, ma.year, ROUND(ma.avg_rating, 2) AS avg_rating, CASE WHEN ma.avg_rating >= 4.0 THEN 'Да' ELSE 'Нет' END AS \"Рекомендуем\" FROM movie_avg ma CROSS JOIN bounds b WHERE ma.avg_rating = b.max_r OR ma.avg_rating = b.min_r ORDER BY ma.year ASC, ma.title ASC;"
echo " "

echo "4. Вычислить количество оценок и среднюю оценку, которую дали фильмам пользователи-женщины в период с 2010 по 2012 год."
echo --------------------------------------------------
sqlite3 movies_rating.db -box -echo "SELECT COUNT(*) AS ratings_count, ROUND(AVG(r.rating), 2) AS avg_rating FROM ratings r INNER JOIN users u ON u.id = r.user_id WHERE u.gender = 'female' AND CAST(strftime('%Y', date(r.timestamp, 'unixepoch')) AS INTEGER) BETWEEN 2010 AND 2012;"
echo " "

echo "5. Составить список фильмов с указанием их средней оценки и места в рейтинге по средней оценке. Полученный список отсортировать по году выпуска и названиям фильмов. В списке оставить первые 20 записей."
echo --------------------------------------------------
sqlite3 movies_rating.db -box -echo "WITH movie_ranks AS (SELECT m.id, m.title, m.year, ROUND(AVG(r.rating), 2) AS avg_rating, DENSE_RANK() OVER (ORDER BY AVG(r.rating) DESC) AS rating_rank FROM movies m INNER JOIN ratings r ON r.movie_id = m.id GROUP BY m.id, m.title, m.year) SELECT title, year, avg_rating, rating_rank FROM movie_ranks ORDER BY year ASC, title ASC LIMIT 20;"
echo " "

echo "6. Вывести список из 10 последних зарегистрированных пользователей в формате \"Фамилия Имя|Дата регистрации\" (сначала фамилия, потом имя)."
echo --------------------------------------------------
sqlite3 movies_rating.db -box -echo "WITH formatted_users AS (SELECT id, register_date, CASE WHEN instr(trim(name), ' ') > 0 THEN trim(substr(trim(name), instr(trim(name), ' ') + 1)) || ' ' || trim(substr(trim(name), 1, instr(trim(name), ' ') - 1)) ELSE trim(name) END || '|' || register_date AS user_info FROM users) SELECT user_info FROM formatted_users ORDER BY register_date DESC, id DESC LIMIT 10;"
echo " "

echo "7. С помощью рекурсивного CTE составить таблицу умножения для чисел от 1 до 10. Должен получиться один столбец следующего вида: 1x1=1 ... 10x10=100."
echo --------------------------------------------------
sqlite3 movies_rating.db -box -echo "WITH RECURSIVE mult_table(a, b) AS (SELECT 1, 1 UNION ALL SELECT CASE WHEN b < 10 THEN a ELSE a + 1 END, CASE WHEN b < 10 THEN b + 1 ELSE 1 END FROM mult_table WHERE NOT (a = 10 AND b = 10)) SELECT a || 'x' || b || '=' || (a * b) AS multiplication FROM mult_table;"
echo " "

echo "8. С помощью рекурсивного CTE выделить все жанры фильмов, имеющиеся в таблице movies (каждый жанр в отдельной строке)."
echo --------------------------------------------------
sqlite3 movies_rating.db -box -echo "WITH RECURSIVE split_genres(genre, rest) AS (SELECT '', genres || '|' FROM movies WHERE genres IS NOT NULL AND trim(genres) <> '' UNION ALL SELECT trim(substr(rest, 1, instr(rest, '|') - 1)), substr(rest, instr(rest, '|') + 1) FROM split_genres WHERE rest <> '') SELECT DISTINCT genre FROM split_genres WHERE genre <> '' AND genre <> '(no genres listed)' ORDER BY genre ASC;"
echo " "