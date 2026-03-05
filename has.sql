CREATE TABLE users (
                       user_id  BIGINT NOT NULL,
                       username TEXT,
                       email    TEXT
) PARTITION BY HASH (user_id);
CREATE TABLE users_p0
    PARTITION OF users FOR VALUES
    WITH (MODULUS 4, REMAINDER 0);
CREATE TABLE users_p1
    PARTITION OF users FOR VALUES
    WITH (MODULUS 4, REMAINDER 1);
CREATE TABLE users_p2
    PARTITION OF users FOR VALUES
    WITH (MODULUS 4, REMAINDER 2);
CREATE TABLE users_p3
    PARTITION OF users FOR VALUES
    WITH (MODULUS 4, REMAINDER 3);


--HASH partition example

INSERT INTO users (user_id, username, email)
VALUES (1, 'ali', 'ali@mail.com');

INSERT INTO users (user_id, username, email)
VALUES (2, 'vali', 'vali@mail.com');

INSERT INTO users (user_id, username, email)
VALUES (3, 'hasan', 'hasan@mail.com');

INSERT INTO users (user_id, username, email)
VALUES (4, 'husan', 'husan@mail.com');

-- hash(1) % 4 = 0
-- hash(3) % 4 = 1
-- hash(2) % 4 = 2
-- hash(4) % 4 = 3

SELECT
    tableoid::regclass                              AS partition_nomi,
        user_id,
    hashint8extended(user_id, 0)                    AS ext_hash,
    abs(hashint8extended(user_id, 0)) % 4           AS remainder
FROM users
ORDER BY user_id;



SELECT
    tableoid::regclass AS partition_nomi,
        user_id,
    satisfies_hash_partition('users'::regclass, 4, 0, user_id) AS rem_0,
    satisfies_hash_partition('users'::regclass, 4, 1, user_id) AS rem_1,
    satisfies_hash_partition('users'::regclass, 4, 2, user_id) AS rem_2,
    satisfies_hash_partition('users'::regclass, 4, 3, user_id) AS rem_3
FROM users
ORDER BY user_id;


-- satisfies_hash_partition(
--     table_oid,   -- qaysi jadval
--     modulus,     -- nechta partition
--     remainder,   -- qaysi partition (0,1,2,3...)
--     value        -- tekshiriladigan qiymat
-- )
-- user_id = 3 uchun:
--
-- 1. PostgreSQL o'zining ichki hash algoritmini ishlatadi
--    hashint8extended(3, 0)  →  mas: 9876543210
--
-- 2. Musbatga o'giradi
--    abs(9876543210)  →  9876543210
--
-- 3. Modulus bilan bo'ladi
--    9876543210 % 4  →  1 (remainder)
--
-- 4. Berilgan remainder bilan solishtiradi
--    satisfies_hash_partition(..., 4, 1, 3)
--    1 == 1  →  TRUE ✓
