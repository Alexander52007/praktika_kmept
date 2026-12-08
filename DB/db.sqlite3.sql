PRAGMA foreign_keys = ON;
BEGIN IMMEDIATE;

CREATE TABLE roles (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE users (
    id INTEGER PRIMARY KEY,
    login TEXT NOT NULL UNIQUE,
    last_name TEXT NOT NULL,
    first_name TEXT NOT NULL,
    middle_name TEXT NOT NULL,
    role_id INTEGER NOT NULL REFERENCES roles(id) ON DELETE RESTRICT
) STRICT;

CREATE TABLE categories (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE subcategories (
    id INTEGER PRIMARY KEY,
    category_id INTEGER NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
    name TEXT NOT NULL,
    UNIQUE (category_id, name)
) STRICT;

CREATE TABLE manufacturers (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE products (
    id INTEGER PRIMARY KEY,
    article TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    subcategory_id INTEGER NOT NULL REFERENCES subcategories(id) ON DELETE RESTRICT,
    manufacturer_id INTEGER NOT NULL REFERENCES manufacturers(id) ON DELETE RESTRICT,
    material TEXT NOT NULL,
    description TEXT NOT NULL,
    image TEXT,
    base_price_kopecks INTEGER NOT NULL CHECK (base_price_kopecks >= 0)
) STRICT;

CREATE TABLE variants (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE stock_items (
    id INTEGER PRIMARY KEY,
    product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    variant_id INTEGER NOT NULL REFERENCES variants(id) ON DELETE RESTRICT,
    available INTEGER NOT NULL CHECK (available >= 0),
    UNIQUE (product_id, variant_id)
) STRICT;

CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    order_date TEXT NOT NULL,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT
) STRICT;

CREATE TABLE order_items (
    order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    stock_item_id INTEGER NOT NULL REFERENCES stock_items(id) ON DELETE RESTRICT,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_kopecks INTEGER NOT NULL CHECK (unit_price_kopecks >= 0),
    PRIMARY KEY (order_id, stock_item_id)
) STRICT;

INSERT INTO roles VALUES (1, 'Администратор');
INSERT INTO roles VALUES (2, 'Менеджер');
INSERT INTO roles VALUES (3, 'Авторизованный пользователь');
INSERT INTO users VALUES (1, 'm.belov', 'Белов', 'Максим', 'Андреевич', 1);
INSERT INTO users VALUES (2, 'a.smirnova', 'Смирнова', 'Алёна', 'Игоревна', 1);
INSERT INTO users VALUES (3, 'r.ushakov', 'Ушаков', 'Роман', 'Олегович', 1);
INSERT INTO users VALUES (4, 't.gromova', 'Громова', 'Тамара', 'Ильинична', 1);
INSERT INTO users VALUES (5, 'o.nosova', 'Носова', 'Ольга', 'Павловна', 2);
INSERT INTO users VALUES (6, 'g.efimov', 'Ефимов', 'Глеб', 'Петрович', 2);
INSERT INTO users VALUES (7, 'v.kirsanov', 'Кирсанов', 'Вадим', 'Ильич', 2);
INSERT INTO users VALUES (8, 'v.mironova', 'Миронова', 'Вера', 'Юрьевна', 2);
INSERT INTO users VALUES (9, 'l.mazur', 'Мазур', 'Лев', 'Антонович', 2);
INSERT INTO users VALUES (10, 'm.sinitsyna', 'Синицына', 'Марина', 'Даниловна', 2);
INSERT INTO users VALUES (11, 'a.chernov', 'Чернов', 'Андрей', 'Борисович', 2);
INSERT INTO users VALUES (12, 'l.drozdova', 'Дроздова', 'Лидия', 'Викторовна', 3);
INSERT INTO users VALUES (13, 'p.safonov', 'Сафонов', 'Павел', 'Григорьевич', 3);
INSERT INTO users VALUES (14, 'a.tikhonova', 'Тихонова', 'Анна', 'Дмитриевна', 3);
INSERT INTO users VALUES (15, 'o.zimin', 'Зимин', 'Олег', 'Романович', 3);
INSERT INTO users VALUES (16, 'i.korneva', 'Корнева', 'Инга', 'Олеговна', 3);
INSERT INTO users VALUES (17, 'i.vlasov', 'Власов', 'Иван', 'Денисович', 3);
INSERT INTO users VALUES (18, 'i.gorina', 'Горина', 'Ирина', 'Владимировна', 3);
INSERT INTO users VALUES (19, 'a.davydov', 'Давыдов', 'Артур', 'Витальевич', 3);
INSERT INTO users VALUES (20, 'n.borisova', 'Борисова', 'Нина', 'Сергеевна', 3);
INSERT INTO categories VALUES (1, 'Рюкзаки');
INSERT INTO categories VALUES (2, 'Укрытия');
INSERT INTO categories VALUES (3, 'Спальное снаряжение');
INSERT INTO manufacturers VALUES (1, 'Лесная артель');
INSERT INTO manufacturers VALUES (2, 'Речной берег');
INSERT INTO manufacturers VALUES (3, 'Земляника');
INSERT INTO manufacturers VALUES (4, 'Скальный двор');
INSERT INTO manufacturers VALUES (5, 'Белый склон');
INSERT INTO manufacturers VALUES (6, 'Вольный ветер');
INSERT INTO manufacturers VALUES (7, 'Северная нить');
INSERT INTO manufacturers VALUES (8, 'Тихий лагерь');
INSERT INTO subcategories VALUES (1, 1, 'Однодневные рюкзаки');
INSERT INTO products VALUES (1, 'TR-001', 'Рюкзак «Мох»', 1, 1, 'Полиэстер 420D, сетчатая подкладка', 'Компактный рюкзак с округлой молнией и мягкими лямками для коротких выходов.', 'TR-001.png', 349000);
INSERT INTO products VALUES (2, 'TR-002', 'Рюкзак «Быстрина»', 1, 2, 'Нейлон 210D рипстоп, эластичный шнур', 'Передняя эластичная шнуровка удерживает ветровку на переходе.', 'TR-002.png', 428000);
INSERT INTO products VALUES (3, 'TR-003', 'Рюкзак «Листопад»', 1, 3, 'Полиэстер 450D, сетка', 'Боковые карманы для фляг и передний карман с изогнутой молнией.', 'TR-003.png', 386000);
INSERT INTO products VALUES (4, 'TR-004', 'Рюкзак «Черника»', 1, 1, 'Полиэстер с полиуретановой пропиткой', 'Вход в основное отделение сворачивается и фиксируется ремнём.', 'TR-004.png', 512000);
INSERT INTO products VALUES (5, 'TR-005', 'Рюкзак «Зарница»', 1, 2, 'Нейлон 330D, полиэстер', 'Основное отделение открывается по периметру для удобной укладки вещей.', 'TR-005.png', 475000);
INSERT INTO subcategories VALUES (2, 1, 'Треккинговые рюкзаки');
INSERT INTO products VALUES (6, 'TR-006', 'Рюкзак «Перевал»', 2, 4, 'Нейлон 420D, сетка', 'Верхний клапан и фронтальный сетчатый карман для вещей в дороге.', 'TR-006.png', 888000);
INSERT INTO products VALUES (7, 'TR-007', 'Рюкзак «Горизонт»', 2, 5, 'Полиэстер 600D, алюминиевые латы', 'Два объёмных боковых кармана и регулируемая спинка.', 'TR-007.png', 1249000);
INSERT INTO products VALUES (8, 'TR-008', 'Рюкзак «Лесник»', 2, 1, 'Нейлон рипстоп 420D', 'Сворачиваемая горловина защищает содержимое от брызг.', 'TR-008.png', 1098000);
INSERT INTO products VALUES (9, 'TR-009', 'Рюкзак «Рассвет»', 2, 3, 'Нейлон 500D, вспененный полиэтилен', 'Клапан регулируется по высоте, на поясном ремне предусмотрены карманы.', 'TR-009.png', 1376000);
INSERT INTO products VALUES (10, 'TR-010', 'Рюкзак «Камень»', 2, 4, 'Полиэстер 600D, алюминиевые латы', 'Боковые стяжки фиксируют груз, широкий пояс распределяет нагрузку.', 'TR-010.png', 1485000);
INSERT INTO subcategories VALUES (3, 2, 'Палатки');
INSERT INTO products VALUES (11, 'TR-011', 'Палатка «Роща»', 3, 5, 'Полиэстер 68D, дуги из алюминия', 'Самонесущая полусфера с перекрёстными дугами и тамбуром.', 'TR-011.png', 1120000);
INSERT INTO products VALUES (12, 'TR-012', 'Палатка «Песчаник»', 3, 6, 'Полиэстер 75D, дуги из дюралюминия', 'Туннельная конструкция на трёх дугах с торцевым входом.', 'TR-012.png', 1584000);
INSERT INTO products VALUES (13, 'TR-013', 'Палатка «Седловина»', 3, 4, 'Силиконизированный нейлон, алюминий', 'Низкий купол с перекрёстными дугами и тамбуром для снаряжения.', 'TR-013.png', 2249000);
INSERT INTO products VALUES (14, 'TR-014', 'Палатка «Уголёк»', 3, 7, 'Полиэстер 75D, алюминий', 'Двухслойная полусфера с боковым тамбуром.', 'TR-014.png', 1356000);
INSERT INTO products VALUES (15, 'TR-015', 'Палатка «Слобода»', 3, 8, 'Полиэстер 190T, стальной каркас', 'Высокая кемпинговая палатка с почти вертикальными стенками.', 'TR-015.png', 2690000);
INSERT INTO products VALUES (16, 'TR-016', 'Палатка «Ельник»', 3, 5, 'Нейлон 70D с пропиткой, алюминий', 'Туннельная палатка с удлинённым передним тамбуром для рюкзаков.', 'TR-016.png', 1870000);
INSERT INTO subcategories VALUES (4, 2, 'Тенты');
INSERT INTO products VALUES (17, 'TR-017', 'Тент «Жнивьё»', 4, 6, 'Полиэстер рипстоп, полиуретановое покрытие', 'Прямоугольное полотнище для двускатной установки между опорами.', 'TR-017.png', 420000);
INSERT INTO products VALUES (18, 'TR-018', 'Тент «Поляна»', 4, 8, 'Нейлон 70D, стропа', 'Шестиугольный тент с усиленными точками крепления растяжек.', 'TR-018.png', 568000);
INSERT INTO products VALUES (19, 'TR-019', 'Тент «Терракота»', 4, 3, 'Полиэстер 210T с пропиткой', 'Квадратный тент с центральной петлёй можно установить домиком.', 'TR-019.png', 648000);
INSERT INTO products VALUES (20, 'TR-020', 'Тент «Стриж»', 4, 2, 'Силиконизированный нейлон 40D', 'Ромбовидное укрытие с двумя основными точками подвеса.', 'TR-020.png', 517000);
INSERT INTO products VALUES (21, 'TR-021', 'Тент «Дюна»', 4, 8, 'Полиэстер 300D, стальные стойки', 'Широкий групповой навес на четырёх опорах.', 'TR-021.png', 982000);
INSERT INTO subcategories VALUES (5, 3, 'Спальные мешки');
INSERT INTO products VALUES (22, 'TR-022', 'Спальник «Озеро»', 5, 7, 'Нейлон 40D, полиэфирное волокно', 'Кокон с капюшоном и поперечными секциями утеплителя.', 'TR-022.png', 768000);
INSERT INTO products VALUES (23, 'TR-023', 'Спальник «Костёр»', 5, 5, 'Полиэстер рипстоп, синтетический пух', 'Тёплый кокон с диагональной стёжкой и планкой вдоль молнии.', 'TR-023.png', 895000);
INSERT INTO products VALUES (24, 'TR-024', 'Спальник «Опушка»', 5, 1, 'Полиэстер 190T, полая синтетическая нить', 'Прямоугольный мешок расстёгивается в одеяло.', 'TR-024.png', 593000);
INSERT INTO products VALUES (25, 'TR-025', 'Спальник «Сумерки»', 5, 7, 'Нейлон 30D, микроволокно', 'Зауженный кокон с регулируемым капюшоном и мягкой подкладкой.', 'TR-025.png', 928000);
INSERT INTO products VALUES (26, 'TR-026', 'Спальник «Морошка»', 5, 3, 'Полиэстер 210T, холлофайбер', 'Мешок-одеяло с боковой молнией и карманом для мелочей.', 'TR-026.png', 624000);
INSERT INTO subcategories VALUES (6, 3, 'Коврики');
INSERT INTO products VALUES (27, 'TR-027', 'Коврик «Лишайник»', 6, 1, 'Вспененный полиэтилен', 'Ячеистый складной коврик собирается гармошкой.', 'TR-027.png', 189000);
INSERT INTO products VALUES (28, 'TR-028', 'Коврик «Волна»', 6, 2, 'Нейлон 40D, термополиуретан', 'Надувной прямоугольный коврик с поперечными камерами и клапаном.', 'TR-028.png', 497000);
INSERT INTO products VALUES (29, 'TR-029', 'Коврик «Глина»', 6, 8, 'Полиэстер 75D, открытоячеистая пена', 'Самонадувающийся коврик с округлыми углами и поворотным клапаном.', 'TR-029.png', 546000);
INSERT INTO products VALUES (30, 'TR-030', 'Коврик «Олива»', 6, 6, 'Двухслойный вспененный полиэтилен', 'Гладкий пенополиэтиленовый коврик сворачивается в рулон.', 'TR-030.png', 132000);
INSERT INTO products VALUES (31, 'TR-031', 'Коврик «Слива»', 6, 7, 'Нейлон 30D, термополиуретан', 'Зауженный надувной коврик с продольными камерами.', NULL, 648000);
INSERT INTO variants VALUES (1, '12 л');
INSERT INTO variants VALUES (2, '15 л');
INSERT INTO variants VALUES (3, '20 л');
INSERT INTO variants VALUES (4, '25 л');
INSERT INTO variants VALUES (5, '18 л');
INSERT INTO variants VALUES (6, '22 л');
INSERT INTO variants VALUES (7, '28 л');
INSERT INTO variants VALUES (8, '30 л');
INSERT INTO variants VALUES (9, '35 л');
INSERT INTO variants VALUES (10, '40 л');
INSERT INTO variants VALUES (11, '45 л');
INSERT INTO variants VALUES (12, '50 л');
INSERT INTO variants VALUES (13, '60 л');
INSERT INTO variants VALUES (14, '70 л');
INSERT INTO variants VALUES (15, '80 л');
INSERT INTO variants VALUES (16, '95 л');
INSERT INTO variants VALUES (17, '1 место');
INSERT INTO variants VALUES (18, '2 места');
INSERT INTO variants VALUES (19, '3 места');
INSERT INTO variants VALUES (20, '4 места');
INSERT INTO variants VALUES (21, '5 мест');
INSERT INTO variants VALUES (22, '6 мест');
INSERT INTO variants VALUES (23, '8 мест');
INSERT INTO variants VALUES (24, '10 мест');
INSERT INTO variants VALUES (25, '160 см');
INSERT INTO variants VALUES (26, '175 см');
INSERT INTO variants VALUES (27, '190 см');
INSERT INTO variants VALUES (28, '170 см');
INSERT INTO variants VALUES (29, '185 см');
INSERT INTO variants VALUES (30, '200 см');
INSERT INTO variants VALUES (31, '150 см');
INSERT INTO variants VALUES (32, '165 см');
INSERT INTO variants VALUES (33, '180 см');
INSERT INTO variants VALUES (34, '195 см');
INSERT INTO variants VALUES (35, '210 см');
INSERT INTO stock_items VALUES (1, 1, 1, 0);
INSERT INTO stock_items VALUES (2, 1, 2, 0);
INSERT INTO stock_items VALUES (3, 1, 3, 0);
INSERT INTO stock_items VALUES (4, 2, 2, 0);
INSERT INTO stock_items VALUES (5, 2, 3, 1);
INSERT INTO stock_items VALUES (6, 2, 4, 2);
INSERT INTO stock_items VALUES (7, 3, 5, 0);
INSERT INTO stock_items VALUES (8, 3, 6, 2);
INSERT INTO stock_items VALUES (9, 3, 7, 1);
INSERT INTO stock_items VALUES (10, 4, 3, 1);
INSERT INTO stock_items VALUES (11, 4, 4, 1);
INSERT INTO stock_items VALUES (12, 4, 8, 2);
INSERT INTO stock_items VALUES (13, 5, 6, 1);
INSERT INTO stock_items VALUES (14, 5, 7, 2);
INSERT INTO stock_items VALUES (15, 5, 8, 2);
INSERT INTO stock_items VALUES (16, 6, 9, 1);
INSERT INTO stock_items VALUES (17, 6, 10, 2);
INSERT INTO stock_items VALUES (18, 6, 11, 3);
INSERT INTO stock_items VALUES (19, 7, 12, 5);
INSERT INTO stock_items VALUES (20, 7, 13, 4);
INSERT INTO stock_items VALUES (21, 7, 14, 2);
INSERT INTO stock_items VALUES (22, 8, 10, 2);
INSERT INTO stock_items VALUES (23, 8, 12, 1);
INSERT INTO stock_items VALUES (24, 8, 13, 8);
INSERT INTO stock_items VALUES (25, 9, 13, 3);
INSERT INTO stock_items VALUES (26, 9, 14, 9);
INSERT INTO stock_items VALUES (27, 9, 15, 5);
INSERT INTO stock_items VALUES (28, 10, 14, 4);
INSERT INTO stock_items VALUES (29, 10, 15, 7);
INSERT INTO stock_items VALUES (30, 10, 16, 8);
INSERT INTO stock_items VALUES (31, 11, 17, 2);
INSERT INTO stock_items VALUES (32, 11, 18, 4);
INSERT INTO stock_items VALUES (33, 11, 19, 6);
INSERT INTO stock_items VALUES (34, 12, 18, 0);
INSERT INTO stock_items VALUES (35, 12, 19, 1);
INSERT INTO stock_items VALUES (36, 12, 20, 0);
INSERT INTO stock_items VALUES (37, 13, 17, 8);
INSERT INTO stock_items VALUES (38, 13, 18, 6);
INSERT INTO stock_items VALUES (39, 13, 19, 5);
INSERT INTO stock_items VALUES (40, 14, 18, 3);
INSERT INTO stock_items VALUES (41, 14, 19, 1);
INSERT INTO stock_items VALUES (42, 14, 20, 2);
INSERT INTO stock_items VALUES (43, 15, 20, 1);
INSERT INTO stock_items VALUES (44, 15, 21, 3);
INSERT INTO stock_items VALUES (45, 15, 22, 2);
INSERT INTO stock_items VALUES (46, 16, 18, 12);
INSERT INTO stock_items VALUES (47, 16, 19, 2);
INSERT INTO stock_items VALUES (48, 16, 20, 1);
INSERT INTO stock_items VALUES (49, 17, 18, 4);
INSERT INTO stock_items VALUES (50, 17, 20, 2);
INSERT INTO stock_items VALUES (51, 17, 22, 7);
INSERT INTO stock_items VALUES (52, 18, 20, 0);
INSERT INTO stock_items VALUES (53, 18, 22, 2);
INSERT INTO stock_items VALUES (54, 18, 23, 0);
INSERT INTO stock_items VALUES (55, 19, 20, 4);
INSERT INTO stock_items VALUES (56, 19, 22, 1);
INSERT INTO stock_items VALUES (57, 19, 23, 7);
INSERT INTO stock_items VALUES (58, 20, 17, 2);
INSERT INTO stock_items VALUES (59, 20, 18, 0);
INSERT INTO stock_items VALUES (60, 20, 19, 4);
INSERT INTO stock_items VALUES (61, 21, 22, 1);
INSERT INTO stock_items VALUES (62, 21, 23, 4);
INSERT INTO stock_items VALUES (63, 21, 24, 3);
INSERT INTO stock_items VALUES (64, 22, 25, 4);
INSERT INTO stock_items VALUES (65, 22, 26, 5);
INSERT INTO stock_items VALUES (66, 22, 27, 3);
INSERT INTO stock_items VALUES (67, 23, 28, 0);
INSERT INTO stock_items VALUES (68, 23, 29, 1);
INSERT INTO stock_items VALUES (69, 23, 30, 3);
INSERT INTO stock_items VALUES (70, 24, 31, 10);
INSERT INTO stock_items VALUES (71, 24, 32, 6);
INSERT INTO stock_items VALUES (72, 24, 33, 2);
INSERT INTO stock_items VALUES (73, 25, 26, 1);
INSERT INTO stock_items VALUES (74, 25, 34, 7);
INSERT INTO stock_items VALUES (75, 25, 35, 5);
INSERT INTO stock_items VALUES (76, 26, 33, 2);
INSERT INTO stock_items VALUES (77, 26, 30, 1);
INSERT INTO stock_items VALUES (78, 26, 35, 0);
INSERT INTO stock_items VALUES (79, 27, 25, 4);
INSERT INTO stock_items VALUES (80, 27, 33, 6);
INSERT INTO stock_items VALUES (81, 27, 30, 2);
INSERT INTO stock_items VALUES (82, 28, 32, 3);
INSERT INTO stock_items VALUES (83, 28, 29, 6);
INSERT INTO stock_items VALUES (84, 28, 30, 2);
INSERT INTO stock_items VALUES (85, 29, 28, 2);
INSERT INTO stock_items VALUES (86, 29, 27, 8);
INSERT INTO stock_items VALUES (87, 29, 35, 7);
INSERT INTO stock_items VALUES (88, 30, 31, 2);
INSERT INTO stock_items VALUES (89, 30, 26, 9);
INSERT INTO stock_items VALUES (90, 30, 34, 5);
INSERT INTO stock_items VALUES (91, 31, 33, 3);
INSERT INTO stock_items VALUES (92, 31, 30, 7);
INSERT INTO orders VALUES (7001, '2027-04-12', 12);
INSERT INTO order_items VALUES (7001, 1, 1, 349000);
INSERT INTO order_items VALUES (7001, 32, 2, 1120000);
INSERT INTO order_items VALUES (7001, 81, 1, 189000);
INSERT INTO orders VALUES (7002, '2027-04-30', 13);
INSERT INTO order_items VALUES (7002, 8, 2, 386000);
INSERT INTO order_items VALUES (7002, 54, 1, 568000);
INSERT INTO order_items VALUES (7002, 70, 1, 593000);
INSERT INTO orders VALUES (7003, '2027-05-01', 14);
INSERT INTO order_items VALUES (7003, 6, 1, 428000);
INSERT INTO order_items VALUES (7003, 16, 1, 888000);
INSERT INTO order_items VALUES (7003, 38, 2, 2249000);
INSERT INTO orders VALUES (7004, '2027-05-04', 15);
INSERT INTO order_items VALUES (7004, 10, 1, 512000);
INSERT INTO order_items VALUES (7004, 29, 2, 1485000);
INSERT INTO order_items VALUES (7004, 69, 1, 895000);
INSERT INTO orders VALUES (7005, '2027-05-10', 16);
INSERT INTO order_items VALUES (7005, 32, 2, 1120000);
INSERT INTO order_items VALUES (7005, 42, 1, 1356000);
INSERT INTO order_items VALUES (7005, 49, 1, 420000);
INSERT INTO orders VALUES (7006, '2027-05-16', 17);
INSERT INTO order_items VALUES (7006, 21, 1, 1249000);
INSERT INTO order_items VALUES (7006, 43, 1, 2690000);
INSERT INTO order_items VALUES (7006, 65, 2, 768000);
INSERT INTO orders VALUES (7007, '2027-05-24', 18);
INSERT INTO order_items VALUES (7007, 25, 1, 1376000);
INSERT INTO order_items VALUES (7007, 56, 2, 648000);
INSERT INTO order_items VALUES (7007, 84, 1, 497000);
INSERT INTO orders VALUES (7008, '2027-05-31', 19);
INSERT INTO order_items VALUES (7008, 17, 2, 888000);
INSERT INTO order_items VALUES (7008, 63, 1, 982000);
INSERT INTO order_items VALUES (7008, 73, 1, 928000);
INSERT INTO orders VALUES (7009, '2027-06-01', 20);
INSERT INTO order_items VALUES (7009, 15, 1, 356250);
INSERT INTO order_items VALUES (7009, 34, 1, 1188000);
INSERT INTO order_items VALUES (7009, 89, 2, 99000);
INSERT INTO orders VALUES (7010, '2027-06-01', 12);
INSERT INTO order_items VALUES (7010, 22, 1, 823500);
INSERT INTO order_items VALUES (7010, 59, 2, 387750);
INSERT INTO order_items VALUES (7010, 78, 1, 468000);

COMMIT;
