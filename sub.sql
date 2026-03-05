--SUB partition
CREATE TABLE persons (
                         person_id  BIGINT NOT NULL,
                         full_name  TEXT,
                         email      TEXT,
                         region     TEXT NOT NULL,   -- LIST partition shu ustun bo'yicha
                         created_at DATE NOT NULL    -- RANGE sub-partition shu ustun bo'yicha
) PARTITION BY LIST (region);

CREATE TABLE persons_asia
    PARTITION OF persons
    FOR VALUES IN ('UZ', 'KZ', 'KG', 'TJ', 'TM')
    PARTITION BY RANGE (created_at);

CREATE TABLE persons_europe
    PARTITION OF persons
    FOR VALUES IN ('DE', 'FR', 'IT', 'ES', 'PL')
    PARTITION BY RANGE (created_at);

CREATE TABLE persons_america
    PARTITION OF persons
    FOR VALUES IN ('US', 'CA', 'MX', 'BR', 'AR')
    PARTITION BY RANGE (created_at);

CREATE TABLE persons_other
    PARTITION OF persons
    FOR VALUES IN ('CN', 'JP', 'KR', 'IN', 'AU')
    PARTITION BY RANGE (created_at);


-- persons_asia uchun
CREATE TABLE persons_asia_2022
    PARTITION OF persons_asia
    FOR VALUES FROM ('2022-01-01') TO ('2023-01-01');

CREATE TABLE persons_asia_2023
    PARTITION OF persons_asia
    FOR VALUES FROM ('2023-01-01') TO ('2024-01-01');

CREATE TABLE persons_asia_2024
    PARTITION OF persons_asia
    FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');

CREATE TABLE persons_asia_2025
    PARTITION OF persons_asia
    FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');

-- persons_europe uchun
CREATE TABLE persons_europe_2022
    PARTITION OF persons_europe
    FOR VALUES FROM ('2022-01-01') TO ('2023-01-01');

CREATE TABLE persons_europe_2023
    PARTITION OF persons_europe
    FOR VALUES FROM ('2023-01-01') TO ('2024-01-01');

CREATE TABLE persons_europe_2024
    PARTITION OF persons_europe
    FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');

CREATE TABLE persons_europe_2025
    PARTITION OF persons_europe
    FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');

-- persons_america uchun
CREATE TABLE persons_america_2022
    PARTITION OF persons_america
    FOR VALUES FROM ('2022-01-01') TO ('2023-01-01');

CREATE TABLE persons_america_2023
    PARTITION OF persons_america
    FOR VALUES FROM ('2023-01-01') TO ('2024-01-01');

CREATE TABLE persons_america_2024
    PARTITION OF persons_america
    FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');

CREATE TABLE persons_america_2025
    PARTITION OF persons_america
    FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');

-- persons_other uchun
CREATE TABLE persons_other_2022
    PARTITION OF persons_other
    FOR VALUES FROM ('2022-01-01') TO ('2023-01-01');

CREATE TABLE persons_other_2023
    PARTITION OF persons_other
    FOR VALUES FROM ('2023-01-01') TO ('2024-01-01');

CREATE TABLE persons_other_2024
    PARTITION OF persons_other
    FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');

CREATE TABLE persons_other_2025
    PARTITION OF persons_other
    FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');




--SUB partition example

INSERT INTO persons VALUES (1, 'Alisher Karimov', 'ali@mail.com',  'UZ', '2023-03-15');
INSERT INTO persons VALUES (2, 'Hans Müller',     'hans@mail.com', 'DE', '2024-07-22');
INSERT INTO persons VALUES (3, 'John Smith',      'john@mail.com', 'US', '2022-11-05');
INSERT INTO persons VALUES (4, 'Yuki Tanaka',     'yuki@mail.com', 'JP', '2025-01-30');
INSERT INTO persons VALUES (5, 'Sardor Rahimov',  'sar@mail.com',  'UZ', '2024-09-10');
INSERT INTO persons VALUES (6, 'Marie Dupont',    'marie@mail.com','FR', '2023-06-18');


-- Qaysi sub-partition'da ekanligini ko'rish
SELECT
    tableoid::regclass AS sub_partition,
        person_id,
    full_name,
    region,
    created_at
FROM persons
ORDER BY region, created_at;

-- Partition pruning (faqat 1 sub-partition skanlanadi)
SELECT * FROM persons
WHERE region = 'UZ'
  AND created_at BETWEEN '2024-01-01' AND '2024-12-31';

-- Har bir partition'dagi sonni ko'rish
SELECT
    tableoid::regclass AS sub_partition,
        COUNT(*)           AS soni
FROM persons
GROUP BY tableoid::regclass
ORDER BY sub_partition;

-- EXPLAIN tekshirish
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM persons
WHERE region = 'UZ'
  AND created_at BETWEEN '2023-01-01' AND '2023-12-31';