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

CREATE TABLE products (
    id INTEGER PRIMARY KEY,
    article TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    subcategory_id INTEGER NOT NULL REFERENCES subcategories(id) ON DELETE RESTRICT,
    manufacturer TEXT NOT NULL,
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

INSERT INTO roles VALUES (NULL, 'Администратор');
INSERT INTO roles VALUES (NULL, 'Менеджер');
INSERT INTO roles VALUES (NULL, 'Авторизованный пользователь');
INSERT INTO users VALUES (NULL, 'm.belov', 'Белов', 'Максим', 'Андреевич', 1);
INSERT INTO users VALUES (NULL, 'a.smirnova', 'Смирнова', 'Алёна', 'Игоревна', 1);
INSERT INTO users VALUES (NULL, 'r.ushakov', 'Ушаков', 'Роман', 'Олегович', 1);
INSERT INTO users VALUES (NULL, 't.gromova', 'Громова', 'Тамара', 'Ильинична', 1);
INSERT INTO users VALUES (NULL, 'o.nosova', 'Носова', 'Ольга', 'Павловна', 2);
INSERT INTO users VALUES (NULL, 'g.efimov', 'Ефимов', 'Глеб', 'Петрович', 2);
INSERT INTO users VALUES (NULL, 'v.kirsanov', 'Кирсанов', 'Вадим', 'Ильич', 2);
INSERT INTO users VALUES (NULL, 'v.mironova', 'Миронова', 'Вера', 'Юрьевна', 2);
INSERT INTO users VALUES (NULL, 'l.mazur', 'Мазур', 'Лев', 'Антонович', 2);
INSERT INTO users VALUES (NULL, 'm.sinitsyna', 'Синицына', 'Марина', 'Даниловна', 2);
INSERT INTO users VALUES (NULL, 'a.chernov', 'Чернов', 'Андрей', 'Борисович', 2);
INSERT INTO users VALUES (NULL, 'l.drozdova', 'Дроздова', 'Лидия', 'Викторовна', 3);
INSERT INTO users VALUES (NULL, 'p.safonov', 'Сафонов', 'Павел', 'Григорьевич', 3);
INSERT INTO users VALUES (NULL, 'a.tikhonova', 'Тихонова', 'Анна', 'Дмитриевна', 3);
INSERT INTO users VALUES (NULL, 'o.zimin', 'Зимин', 'Олег', 'Романович', 3);
INSERT INTO users VALUES (NULL, 'i.korneva', 'Корнева', 'Инга', 'Олеговна', 3);
INSERT INTO users VALUES (NULL, 'i.vlasov', 'Власов', 'Иван', 'Денисович', 3);
INSERT INTO users VALUES (NULL, 'i.gorina', 'Горина', 'Ирина', 'Владимировна', 3);
INSERT INTO users VALUES (NULL, 'a.davydov', 'Давыдов', 'Артур', 'Витальевич', 3);
INSERT INTO users VALUES (NULL, 'n.borisova', 'Борисова', 'Нина', 'Сергеевна', 3);
INSERT INTO categories VALUES (NULL, 'Рюкзаки');
INSERT INTO categories VALUES (NULL, 'Укрытия');
INSERT INTO categories VALUES (NULL, 'Спальное снаряжение');
INSERT INTO subcategories VALUES (NULL, 1, 'Однодневные рюкзаки');
INSERT INTO products VALUES (NULL, 'TR-001', 'Рюкзак «Мох»', 1, 'Лесная артель', 'Полиэстер 420D, сетчатая подкладка', 'Компактный рюкзак с округлой молнией и мягкими лямками для коротких выходов.', 'TR-001.png', 349000);
INSERT INTO products VALUES (NULL, 'TR-002', 'Рюкзак «Быстрина»', 1, 'Речной берег', 'Нейлон 210D рипстоп, эластичный шнур', 'Передняя эластичная шнуровка удерживает ветровку на переходе.', 'TR-002.png', 428000);
INSERT INTO products VALUES (NULL, 'TR-003', 'Рюкзак «Листопад»', 1, 'Земляника', 'Полиэстер 450D, сетка', 'Боковые карманы для фляг и передний карман с изогнутой молнией.', 'TR-003.png', 386000);
INSERT INTO products VALUES (NULL, 'TR-004', 'Рюкзак «Черника»', 1, 'Лесная артель', 'Полиэстер с полиуретановой пропиткой', 'Вход в основное отделение сворачивается и фиксируется ремнём.', 'TR-004.png', 512000);
INSERT INTO products VALUES (NULL, 'TR-005', 'Рюкзак «Зарница»', 1, 'Речной берег', 'Нейлон 330D, полиэстер', 'Основное отделение открывается по периметру для удобной укладки вещей.', 'TR-005.png', 475000);
INSERT INTO subcategories VALUES (NULL, 1, 'Треккинговые рюкзаки');
INSERT INTO products VALUES (NULL, 'TR-006', 'Рюкзак «Перевал»', 2, 'Скальный двор', 'Нейлон 420D, сетка', 'Верхний клапан и фронтальный сетчатый карман для вещей в дороге.', 'TR-006.png', 888000);
INSERT INTO products VALUES (NULL, 'TR-007', 'Рюкзак «Горизонт»', 2, 'Белый склон', 'Полиэстер 600D, алюминиевые латы', 'Два объёмных боковых кармана и регулируемая спинка.', 'TR-007.png', 1249000);
INSERT INTO products VALUES (NULL, 'TR-008', 'Рюкзак «Лесник»', 2, 'Лесная артель', 'Нейлон рипстоп 420D', 'Сворачиваемая горловина защищает содержимое от брызг.', 'TR-008.png', 1098000);
INSERT INTO products VALUES (NULL, 'TR-009', 'Рюкзак «Рассвет»', 2, 'Земляника', 'Нейлон 500D, вспененный полиэтилен', 'Клапан регулируется по высоте, на поясном ремне предусмотрены карманы.', 'TR-009.png', 1376000);
INSERT INTO products VALUES (NULL, 'TR-010', 'Рюкзак «Камень»', 2, 'Скальный двор', 'Полиэстер 600D, алюминиевые латы', 'Боковые стяжки фиксируют груз, широкий пояс распределяет нагрузку.', 'TR-010.png', 1485000);
INSERT INTO subcategories VALUES (NULL, 2, 'Палатки');
INSERT INTO products VALUES (NULL, 'TR-011', 'Палатка «Роща»', 3, 'Белый склон', 'Полиэстер 68D, дуги из алюминия', 'Самонесущая полусфера с перекрёстными дугами и тамбуром.', 'TR-011.png', 1120000);
INSERT INTO products VALUES (NULL, 'TR-012', 'Палатка «Песчаник»', 3, 'Вольный ветер', 'Полиэстер 75D, дуги из дюралюминия', 'Туннельная конструкция на трёх дугах с торцевым входом.', 'TR-012.png', 1584000);
INSERT INTO products VALUES (NULL, 'TR-013', 'Палатка «Седловина»', 3, 'Скальный двор', 'Силиконизированный нейлон, алюминий', 'Низкий купол с перекрёстными дугами и тамбуром для снаряжения.', 'TR-013.png', 2249000);
INSERT INTO products VALUES (NULL, 'TR-014', 'Палатка «Уголёк»', 3, 'Северная нить', 'Полиэстер 75D, алюминий', 'Двухслойная полусфера с боковым тамбуром.', 'TR-014.png', 1356000);
INSERT INTO products VALUES (NULL, 'TR-015', 'Палатка «Слобода»', 3, 'Тихий лагерь', 'Полиэстер 190T, стальной каркас', 'Высокая кемпинговая палатка с почти вертикальными стенками.', 'TR-015.png', 2690000);
INSERT INTO products VALUES (NULL, 'TR-016', 'Палатка «Ельник»', 3, 'Белый склон', 'Нейлон 70D с пропиткой, алюминий', 'Туннельная палатка с удлинённым передним тамбуром для рюкзаков.', 'TR-016.png', 1870000);
INSERT INTO subcategories VALUES (NULL, 2, 'Тенты');
INSERT INTO products VALUES (NULL, 'TR-017', 'Тент «Жнивьё»', 4, 'Вольный ветер', 'Полиэстер рипстоп, полиуретановое покрытие', 'Прямоугольное полотнище для двускатной установки между опорами.', 'TR-017.png', 420000);
INSERT INTO products VALUES (NULL, 'TR-018', 'Тент «Поляна»', 4, 'Тихий лагерь', 'Нейлон 70D, стропа', 'Шестиугольный тент с усиленными точками крепления растяжек.', 'TR-018.png', 568000);
INSERT INTO products VALUES (NULL, 'TR-019', 'Тент «Терракота»', 4, 'Земляника', 'Полиэстер 210T с пропиткой', 'Квадратный тент с центральной петлёй можно установить домиком.', 'TR-019.png', 648000);
INSERT INTO products VALUES (NULL, 'TR-020', 'Тент «Стриж»', 4, 'Речной берег', 'Силиконизированный нейлон 40D', 'Ромбовидное укрытие с двумя основными точками подвеса.', 'TR-020.png', 517000);
INSERT INTO products VALUES (NULL, 'TR-021', 'Тент «Дюна»', 4, 'Тихий лагерь', 'Полиэстер 300D, стальные стойки', 'Широкий групповой навес на четырёх опорах.', 'TR-021.png', 982000);
INSERT INTO subcategories VALUES (NULL, 3, 'Спальные мешки');
INSERT INTO products VALUES (NULL, 'TR-022', 'Спальник «Озеро»', 5, 'Северная нить', 'Нейлон 40D, полиэфирное волокно', 'Кокон с капюшоном и поперечными секциями утеплителя.', 'TR-022.png', 768000);
INSERT INTO products VALUES (NULL, 'TR-023', 'Спальник «Костёр»', 5, 'Белый склон', 'Полиэстер рипстоп, синтетический пух', 'Тёплый кокон с диагональной стёжкой и планкой вдоль молнии.', 'TR-023.png', 895000);
INSERT INTO products VALUES (NULL, 'TR-024', 'Спальник «Опушка»', 5, 'Лесная артель', 'Полиэстер 190T, полая синтетическая нить', 'Прямоугольный мешок расстёгивается в одеяло.', 'TR-024.png', 593000);
INSERT INTO products VALUES (NULL, 'TR-025', 'Спальник «Сумерки»', 5, 'Северная нить', 'Нейлон 30D, микроволокно', 'Зауженный кокон с регулируемым капюшоном и мягкой подкладкой.', 'TR-025.png', 928000);
INSERT INTO products VALUES (NULL, 'TR-026', 'Спальник «Морошка»', 5, 'Земляника', 'Полиэстер 210T, холлофайбер', 'Мешок-одеяло с боковой молнией и карманом для мелочей.', 'TR-026.png', 624000);
INSERT INTO subcategories VALUES (NULL, 3, 'Коврики');
INSERT INTO products VALUES (NULL, 'TR-027', 'Коврик «Лишайник»', 6, 'Лесная артель', 'Вспененный полиэтилен', 'Ячеистый складной коврик собирается гармошкой.', 'TR-027.png', 189000);
INSERT INTO products VALUES (NULL, 'TR-028', 'Коврик «Волна»', 6, 'Речной берег', 'Нейлон 40D, термополиуретан', 'Надувной прямоугольный коврик с поперечными камерами и клапаном.', 'TR-028.png', 497000);
INSERT INTO products VALUES (NULL, 'TR-029', 'Коврик «Глина»', 6, 'Тихий лагерь', 'Полиэстер 75D, открытоячеистая пена', 'Самонадувающийся коврик с округлыми углами и поворотным клапаном.', 'TR-029.png', 546000);
INSERT INTO products VALUES (NULL, 'TR-030', 'Коврик «Олива»', 6, 'Вольный ветер', 'Двухслойный вспененный полиэтилен', 'Гладкий пенополиэтиленовый коврик сворачивается в рулон.', 'TR-030.png', 132000);
INSERT INTO products VALUES (NULL, 'TR-031', 'Коврик «Слива»', 6, 'Северная нить', 'Нейлон 30D, термополиуретан', 'Зауженный надувной коврик с продольными камерами.', NULL, 648000);
INSERT INTO variants VALUES (NULL, '12 л');
INSERT INTO variants VALUES (NULL, '15 л');
INSERT INTO variants VALUES (NULL, '20 л');
INSERT INTO variants VALUES (NULL, '25 л');
INSERT INTO variants VALUES (NULL, '18 л');
INSERT INTO variants VALUES (NULL, '22 л');
INSERT INTO variants VALUES (NULL, '28 л');
INSERT INTO variants VALUES (NULL, '30 л');
INSERT INTO variants VALUES (NULL, '35 л');
INSERT INTO variants VALUES (NULL, '40 л');
INSERT INTO variants VALUES (NULL, '45 л');
INSERT INTO variants VALUES (NULL, '50 л');
INSERT INTO variants VALUES (NULL, '60 л');
INSERT INTO variants VALUES (NULL, '70 л');
INSERT INTO variants VALUES (NULL, '80 л');
INSERT INTO variants VALUES (NULL, '95 л');
INSERT INTO variants VALUES (NULL, '1 место');
INSERT INTO variants VALUES (NULL, '2 места');
INSERT INTO variants VALUES (NULL, '3 места');
INSERT INTO variants VALUES (NULL, '4 места');
INSERT INTO variants VALUES (NULL, '5 мест');
INSERT INTO variants VALUES (NULL, '6 мест');
INSERT INTO variants VALUES (NULL, '8 мест');
INSERT INTO variants VALUES (NULL, '10 мест');
INSERT INTO variants VALUES (NULL, '160 см');
INSERT INTO variants VALUES (NULL, '175 см');
INSERT INTO variants VALUES (NULL, '190 см');
INSERT INTO variants VALUES (NULL, '170 см');
INSERT INTO variants VALUES (NULL, '185 см');
INSERT INTO variants VALUES (NULL, '200 см');
INSERT INTO variants VALUES (NULL, '150 см');
INSERT INTO variants VALUES (NULL, '165 см');
INSERT INTO variants VALUES (NULL, '180 см');
INSERT INTO variants VALUES (NULL, '195 см');
INSERT INTO variants VALUES (NULL, '210 см');
INSERT INTO stock_items VALUES (NULL, 1, 1, 0);
INSERT INTO stock_items VALUES (NULL, 1, 2, 0);
INSERT INTO stock_items VALUES (NULL, 1, 3, 0);
INSERT INTO stock_items VALUES (NULL, 2, 2, 0);
INSERT INTO stock_items VALUES (NULL, 2, 3, 1);
INSERT INTO stock_items VALUES (NULL, 2, 4, 2);
INSERT INTO stock_items VALUES (NULL, 3, 5, 0);
INSERT INTO stock_items VALUES (NULL, 3, 6, 2);
INSERT INTO stock_items VALUES (NULL, 3, 7, 1);
INSERT INTO stock_items VALUES (NULL, 4, 3, 1);
INSERT INTO stock_items VALUES (NULL, 4, 4, 1);
INSERT INTO stock_items VALUES (NULL, 4, 8, 2);
INSERT INTO stock_items VALUES (NULL, 5, 6, 1);
INSERT INTO stock_items VALUES (NULL, 5, 7, 2);
INSERT INTO stock_items VALUES (NULL, 5, 8, 2);
INSERT INTO stock_items VALUES (NULL, 6, 9, 1);
INSERT INTO stock_items VALUES (NULL, 6, 10, 2);
INSERT INTO stock_items VALUES (NULL, 6, 11, 3);
INSERT INTO stock_items VALUES (NULL, 7, 12, 5);
INSERT INTO stock_items VALUES (NULL, 7, 13, 4);
INSERT INTO stock_items VALUES (NULL, 7, 14, 2);
INSERT INTO stock_items VALUES (NULL, 8, 10, 2);
INSERT INTO stock_items VALUES (NULL, 8, 12, 1);
INSERT INTO stock_items VALUES (NULL, 8, 13, 8);
INSERT INTO stock_items VALUES (NULL, 9, 13, 3);
INSERT INTO stock_items VALUES (NULL, 9, 14, 9);
INSERT INTO stock_items VALUES (NULL, 9, 15, 5);
INSERT INTO stock_items VALUES (NULL, 10, 14, 4);
INSERT INTO stock_items VALUES (NULL, 10, 15, 7);
INSERT INTO stock_items VALUES (NULL, 10, 16, 8);
INSERT INTO stock_items VALUES (NULL, 11, 17, 2);
INSERT INTO stock_items VALUES (NULL, 11, 18, 4);
INSERT INTO stock_items VALUES (NULL, 11, 19, 6);
INSERT INTO stock_items VALUES (NULL, 12, 18, 0);
INSERT INTO stock_items VALUES (NULL, 12, 19, 1);
INSERT INTO stock_items VALUES (NULL, 12, 20, 0);
INSERT INTO stock_items VALUES (NULL, 13, 17, 8);
INSERT INTO stock_items VALUES (NULL, 13, 18, 6);
INSERT INTO stock_items VALUES (NULL, 13, 19, 5);
INSERT INTO stock_items VALUES (NULL, 14, 18, 3);
INSERT INTO stock_items VALUES (NULL, 14, 19, 1);
INSERT INTO stock_items VALUES (NULL, 14, 20, 2);
INSERT INTO stock_items VALUES (NULL, 15, 20, 1);
INSERT INTO stock_items VALUES (NULL, 15, 21, 3);
INSERT INTO stock_items VALUES (NULL, 15, 22, 2);
INSERT INTO stock_items VALUES (NULL, 16, 18, 12);
INSERT INTO stock_items VALUES (NULL, 16, 19, 2);
INSERT INTO stock_items VALUES (NULL, 16, 20, 1);
INSERT INTO stock_items VALUES (NULL, 17, 18, 4);
INSERT INTO stock_items VALUES (NULL, 17, 20, 2);
INSERT INTO stock_items VALUES (NULL, 17, 22, 7);
INSERT INTO stock_items VALUES (NULL, 18, 20, 0);
INSERT INTO stock_items VALUES (NULL, 18, 22, 2);
INSERT INTO stock_items VALUES (NULL, 18, 23, 0);
INSERT INTO stock_items VALUES (NULL, 19, 20, 4);
INSERT INTO stock_items VALUES (NULL, 19, 22, 1);
INSERT INTO stock_items VALUES (NULL, 19, 23, 7);
INSERT INTO stock_items VALUES (NULL, 20, 17, 2);
INSERT INTO stock_items VALUES (NULL, 20, 18, 0);
INSERT INTO stock_items VALUES (NULL, 20, 19, 4);
INSERT INTO stock_items VALUES (NULL, 21, 22, 1);
INSERT INTO stock_items VALUES (NULL, 21, 23, 4);
INSERT INTO stock_items VALUES (NULL, 21, 24, 3);
INSERT INTO stock_items VALUES (NULL, 22, 25, 4);
INSERT INTO stock_items VALUES (NULL, 22, 26, 5);
INSERT INTO stock_items VALUES (NULL, 22, 27, 3);
INSERT INTO stock_items VALUES (NULL, 23, 28, 0);
INSERT INTO stock_items VALUES (NULL, 23, 29, 1);
INSERT INTO stock_items VALUES (NULL, 23, 30, 3);
INSERT INTO stock_items VALUES (NULL, 24, 31, 10);
INSERT INTO stock_items VALUES (NULL, 24, 32, 6);
INSERT INTO stock_items VALUES (NULL, 24, 33, 2);
INSERT INTO stock_items VALUES (NULL, 25, 26, 1);
INSERT INTO stock_items VALUES (NULL, 25, 34, 7);
INSERT INTO stock_items VALUES (NULL, 25, 35, 5);
INSERT INTO stock_items VALUES (NULL, 26, 33, 2);
INSERT INTO stock_items VALUES (NULL, 26, 30, 1);
INSERT INTO stock_items VALUES (NULL, 26, 35, 0);
INSERT INTO stock_items VALUES (NULL, 27, 25, 4);
INSERT INTO stock_items VALUES (NULL, 27, 33, 6);
INSERT INTO stock_items VALUES (NULL, 27, 30, 2);
INSERT INTO stock_items VALUES (NULL, 28, 32, 3);
INSERT INTO stock_items VALUES (NULL, 28, 29, 6);
INSERT INTO stock_items VALUES (NULL, 28, 30, 2);
INSERT INTO stock_items VALUES (NULL, 29, 28, 2);
INSERT INTO stock_items VALUES (NULL, 29, 27, 8);
INSERT INTO stock_items VALUES (NULL, 29, 35, 7);
INSERT INTO stock_items VALUES (NULL, 30, 31, 2);
INSERT INTO stock_items VALUES (NULL, 30, 26, 9);
INSERT INTO stock_items VALUES (NULL, 30, 34, 5);
INSERT INTO stock_items VALUES (NULL, 31, 33, 3);
INSERT INTO stock_items VALUES (NULL, 31, 30, 7);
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
