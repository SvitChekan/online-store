-- GTM20251204-075920 2:00
-- GTM20251204-122721 0:14
-- https://www.pgtutorial.com/playground/ паралельно 


-- 1. Створіть таблиці для товарів, клієнтів, замовлень і позицій у замовленнях

-- 1.1. Таблиця товарів
CREATE TABLE products1 (  -- нову таблицю з назвою products1
  id SERIAL PRIMARY KEY, -- 1.id = стовпець, який буде унікальним ідентифікатором для кожного товару, 2.SERIAL означає, що значення збільшується автоматично(1,2,3...), 3.PRIMARY KEY гарантує, що це значення унікальне та не порожнє
  name TEXT NOT NULL, -- 1.name — текстове поле, де зберігається назва товару, 2.NOT NULL означає, що назва обов’язково має бути вказана — порожнім бути не може
  category TEXT NOT NULL, -- 1.category — текстове поле з категорією товару (наприклад: “одяг”, “електроніка”); 2.NOT NULL — категорія обов’язкова
  price NUMERIC(10,2) CHECK (price >= 0) -- 1.price — ціна товару; 2.NUMERIC(10,2) означає числове поле з максимально 10 цифр, з яких 2 — після коми. Наприклад: 99999999.99; 3.CHECK (price >= 0) — додаткова перевірка: ціна не може бути від’ємною
);

-- 1.2. Таблиця клієнтів
CREATE TABLE customers1 (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL, -- 1.name — ім’я клієнта; 2.TEXT — можна записати будь-який текст; 3.NOT NULL — це поле обов’язкове, його не можна залишити порожнім
  email TEXT UNIQUE, -- 1.email — електронна адреса клієнта; 2.UNIQUE — ніхто інший у таблиці не може мати такий самий email. Він має бути унікальним, щоб виключити дублікати.
  city TEXT -- 1.city — місто, де живе клієнт
);

-- 1.3. Таблиця замовлень
CREATE TABLE orders1 (
  id SERIAL PRIMARY KEY,
  customer_id INTEGER -- 1.поле зберігає ID покупця, який зробив замовлення; 2.INTEGER означає, що тут зберігається ціле число
  REFERENCES customers1(id) ON DELETE CASCADE, -- 1.REFERENCES customers1(id) — вказує, що це зовнішній ключ, який повʼязує замовлення з таблицею customers1 через її поле id; 2.ON DELETE CASCADE — означає, що якщо покупця буде видалено з таблиці customers1, то всі його замовлення автоматично видаляться
  order_date DATE NOT NULL DEFAULT CURRENT_DATE -- 1.order_date — це дата створення замовлення; 2.DATE — тип даних для дати; 3.NOT NULL — забороняє створення запису без дати; 4.DEFAULT CURRENT_DATE — автоматично встановлює сьогоднішню дату, якщо дата не вказана вручну
);

-- 1.4. Таблиця позицій у замовленні
CREATE TABLE order_items1 ( 
  order_id INTEGER -- 1.order_id — це поле, яке зберігає ID замовлення; 2.INTEGER означає, що це ціле число
  REFERENCES orders1(id) ON DELETE CASCADE, -- 1.REFERENCES orders1(id) — встановлює зв’язок із таблицею orders1, бере значення з її поля id; 2.ON DELETE CASCADE — якщо замовлення видалять, пов’язані рядки в цій таблиці також автоматично видаляться
  product_id INTEGER -- 1.product_id — це поле, яке зберігає ID товару; 2.INTEGER означає, що це ціле число
  REFERENCES products1(id) ON DELETE CASCADE, -- 1.REFERENCES products1(id) — встановлює зв’язок із таблицею products1, бере значення з її поля id; 2.ON DELETE CASCADE — якщо товар видалять, пов’язані записи тут також будуть видалені
  quantity INTEGER CHECK (quantity > 0), -- 1.quantity — кількість одиниць товару в конкретному замовленні; 2.INTEGER — це ціле число; 3.CHECK (quantity > 0) — гарантує, що кількість повинна бути більшою за нуль.
  PRIMARY KEY (order_id, product_id) -- 1.PRIMARY KEY — це головний ключ для таблиці => У цьому випадку він складений, тобто складається з двох полів: order_id та product_id. Такий ключ гарантує, що в одному замовленні не можна двічі додати один і той самий товар.
);

-- 2. Заповніть їх тестовими даними (мінімум 5 товарів, 3 клієнти, 3 замовлення)

-- 2.1. Додаємо товари
INSERT INTO products1 (name, category, price) VALUES
('Notebook', 'Electronics', 1200.00),
('Mouse', 'Electronics', 25.50),
('T-shirt', 'Clothing', 10.00),
('Chair', 'Furniture', 15.25),
('Water', 'Food', 2.00);

-- 2.2. Додаємо клієнтів
INSERT INTO customers1 (name, email, city) VALUES
('Svitlana', 'svitlana@example.com', 'Kyiv'),
('Taras', 'taras@example.com', 'Lviv'),
('Iryna', 'iryna@example.com', 'Kharkiv');

-- 2.3. Створюємо замовлення
INSERT INTO orders1 (customer_id) VALUES (1); -- 1.вказує, що ми додаємо новий запис у таблицю orders1, і саме у поле customer_id; 2.VALUES (1) задає значення для customer_id. Тут це 1, тобто до таблиці додається замовлення, зроблене покупцем з ID = 1, тобто покупець - Svitlana (1)
INSERT INTO orders1 (customer_id) VALUES (3); -- Iryna (2)
INSERT INTO orders1 (customer_id) VALUES (3); -- Iryna (3)

-- 2.4. Додаємо товари у замовлення
INSERT INTO order_items1 (order_id, product_id, quantity) -- 1.вказуємо таблицю order_items1 та перелік колонок, у які додаємо дані: а) order_id — ID замовлення, до якого належить товар; b) product_id — ID товару, який додаємо до замовлення; c) quantity — кількість одиниць цього товару в замовленні
VALUES -- це значення, які вставляються у відповідні колонки:
(1, 1, 1), -- у Svitlana, вона з ID = 1 є ID замовлення 1, тобто вона замовила Notebook, його ID = 1, у кількості 1 шт
(1, 2, 1), -- Svitlana(1), Mouse, 1
(2, 3, 1), -- Iryna (3), T-shirt, 1
(3, 5, 2); -- Iryna (3), Water, 2

-- 3. Реалізуйте CRUD‑операції для таблиці products.

-- 3.1. CREATE: додати новий товар
INSERT INTO products (name, category, price) VALUES ('Keyboard', 'Electronics', 15.00);

-- 3.2. READ: вибрати всі товари
SELECT * FROM products; -- вивели на екран

-- 3.3. UPDATE: змінити ціну товару
UPDATE products1 SET price = 14.99 WHERE name = 'Keyboard'; -- 1.команда UPDATE змінює існуючі дані в таблиці products1; 2.SET вказує, яке поле потрібно оновити 3. price — це поле з ціною товару, де 14.99 — нова ціна, яку ми встановлюємо; 4.WHERE задає умову — які саме рядки треба змінити; 5юname — поле з назвою товару, нП 'Keyboard' — ми оновлюємо тільки той товар, у якого назва "Keyboard". Без WHERE зміни застосувалися б до всіх товарів у таблиці

-- 3.4. DELETE: видалити товар
DELETE FROM products1 WHERE name = 'Keyboard'; -- 1.DELETE FROM products1 — команда, яка видаляє запис (або кілька записів) із таблиці products1; 2.WHERE name = 'Keyboard' — умова, яка вказує: видалити лише той запис, у якого поле name дорівнює 'Keyboard'.Без умови WHERE команда видалила б усі записи з таблиці, тому умова тут дуже важлива.

SELECT * FROM products1; -- вивід на екран

-- 4. Побудуйте звіти:

-- 4.1 Кількість замовлень по клієнтах.
SELECT c.name, COUNT(o.id) AS orders_count -- 1.SELECT — вибирає дані з таблиць; 2.c.name — ім’я клієнта з таблиці customers1; 3.COUNT(o.id) — рахує кількість замовлень цього клієнта; 4.AS orders_count — дає цій кількості назву orders_count (кількість замовлень).
FROM customers1 c -- FROM customers1 — основна таблиця, з якої беремо клієнтів, де c — коротке ім’я (псевдонім) для таблиці customers1, щоб простіше звертатися до полів.
LEFT JOIN orders1 o ON o.customer_id = c.id -- 1.LEFT JOIN — приєднує таблицю orders1, але навіть якщо у клієнта немає замовлень, він все одно буде показаний; 2.orders1 o — таблиця замовлень з псевдонімом o; 3.ON o.customer_id = c.id — умова з’єднання: замовлення належать тому клієнту, чий id відповідає customer_id.
GROUP BY c.id, c.name -- 1.GROUP BY — групує рядки за клієнтом => Потрібно вказати c.id і c.name, бо ми рахуємо агрегатну функцію COUNT() для кожної групи.
ORDER BY orders_count DESC; -- 1.ORDER BY — сортує результат; 2.orders_count — сортуємо за кількістю замовлень; 3.DESC — від більшої кількості до меншої.

-- 4.2. Cумарна вартість кожного замовлення
SELECT -- Вибираємо дані, які хочемо отримати
  o.id AS order_id, -- 1.o.id — це унікальний номер замовлення; 2.AS order_id — даємо цьому стовпцю зрозумілу назву "order_id".
  SUM(oi.quantity * p.price) AS order_total -- 1.oi.quantity — кількість кожного товару в замовленні; 2.p.price — ціна одиниці товару; 3.oi.quantity * p.price — вартість одного позиційного товару; 4.SUM(...) — підсумовує всі позиції замовлення; 5.AS order_total — називаємо результат "order_total" (загальна сума замовлення)
FROM orders1 o -- Основна таблиця — orders1, де зберігаються замовлення
JOIN order_items1 oi ON oi.order_id = o.id -- 1.Приєднуємо товари замовлення; 2.oi.order_id = o.id — беремо тільки ті рядки, які належать конкретному замовленню (візьми значення поля order_id з таблиці order_items1 (під псевдонімом oi))
JOIN products1 p ON p.id = oi.product_id -- Знайди той товар у таблиці products1 (п під псевдонімом p),у якого поле id збігається зі значенням product_id з таблиці order_items1 (oi)
GROUP BY o.id -- Групуємо всі позиції (товари) за конкретним замовленням, щоб SUM працював для кожного замовлення окремо
ORDER BY order_total DESC; -- Сортуємо замовлення від найбільшої суми до найменшої


-- 4.3. Топ‑3 найдорожчі товари.
SELECT name, price -- вибери з таблиці products1 два поля: name (назва товару) та price (ціна).
FROM products1 -- брати дані будемо саме з таблиці products1.
ORDER BY price DESC -- відсортуй товари за ціною у спадаючому порядку: спочатку найдорожчі → потім дешевші.
LIMIT 3; -- залиш лише перші 3 результати після сортування, тобто 3 найдорожчі товари

---------------
-- Питання не входить до README.md
-- Топ‑3 найдорожчі товари по категоріям.
SELECT category, name, price
FROM (
  SELECT category, name, price,
  ROW_NUMBER() OVER 
  (PARTITION BY category ORDER BY price DESC) 
  AS rank_in_category
  FROM products1
) ranked
WHERE rank_in_category <= 3 
ORDER BY category, price DESC;

----------------------

-- 5. Використайте транзакцію для створення замовлення з кількома товарами.
-- 5.1. Додати замовлення
BEGIN; -- Починає транзакцію
INSERT INTO orders1 (customer_id) VALUES (2); -- нП Taras, у якого не було замовлень; 1.Створює нове замовлення; 2.customer_id = 2 — це Taras.У таблиці orders1 зʼявиться новий запис із автоматичним id (наприклад, 4).
INSERT INTO order_items1 (order_id, product_id, quantity)
VALUES 
(4, 2, 3),
(4, 5, 2),
(4, 4, 1);
COMMIT; -- після даного коду додаються замовлення, зберігаються у базі даних та їх можна переглянути за SELECT * FROM order_items1;

-- 5.2.Вивести замаовлення на екран
SELECT * FROM order_items1

-- 6. Створіть view, яке показує кількість замовлень і витрати клієнтів.

-- необхідно зʼєднати всі 4 таблиці за ID:

-- 6.1. Створення уявлення
CREATE VIEW vw_customer_orders_summary AS
SELECT 
	c.name,
	COUNT(DISTINCT o.id) AS orders_count, -- за для дублювання 
	COALESCE(SUM(oi.quantity * p.price), 0) AS total_spent -- COALESCE(..., 0) – якщо клієнт нічого не купував (NULL), показує 0.
FROM customers1 c
LEFT JOIN orders1 o ON o.customer_id = c.id -- Приєднай до клієнта ті рядки таблиці orders1, де customer_id збігається з його id.
LEFT JOIN order_items1 oi ON oi.order_id = o.id -- 1.Приєднуємо товари замовлення; 2.oi.order_id = o.id — беремо тільки ті рядки, які належать конкретному замовленню (візьми значення поля order_id з таблиці order_items1 (під псевдонімом oi))
LEFT JOIN products1 p ON p.id = oi.product_id -- 1.products1 – таблиця, де зберігаються товари і їхні ціни; 2.oi.product_id – це ідентифікатор товару з таблиці order_items1 (тут зберігається, які товари в яких замовленнях); 3.p.id = oi.product_id – умова з’єднання: шукаємо у таблиці products1 той товар, який відповідає product_id з замовлення
GROUP BY c.id, c.name
ORDER BY total_spent DESC;

-- 6.2. Відображення уявлення (view)
SELECT * FROM vw_customer_orders_summary ORDER BY total_spent DESC;

