-- Test verilerinin ve sorgularinin devora veritabaninda calismasini saglar.
USE devora;

-- Ornek senaryoyu calistirmak icin uc sahte test kullanicisi ekler.
-- password_hash alanindaki degerler gercek parola degil, ornek test metinleridir.
INSERT INTO users (username, email, password_hash) VALUES
    ('ahmet_yilmaz', 'ahmet.ornek@example.com', 'test_hash_ahmet_123'),
    ('zeynep_kaya', 'zeynep.ornek@example.com', 'test_hash_zeynep_456'),
    ('mert_demir', 'mert.ornek@example.com', 'test_hash_mert_789');


-- Iki ornek proje ekler: biri herkese acik, digeri ozel.
-- Alt sorgular kategori ve proje sahibi kimliklerini isimlerinden bulur.
INSERT INTO projects (project_name, description, category_id, owner_id, is_public, accepts_members)
VALUES
    (
        'Acik Kaynak Not Uygulamasi',
        'Ogrenciler icin ortak ders notu paylasim projesi.',
        (SELECT category_id FROM categories WHERE category_name = 'Acik Kaynak'),
        (SELECT user_id FROM users WHERE username = 'ahmet_yilmaz'),
        TRUE,
        TRUE
    ),
    (
        'Ozel Ekip Altyapi Plani',
        'Sadece cekirdek ekibe acik ozel proje.',
        (SELECT category_id FROM categories WHERE category_name = 'DevOps ve Altyapi'),
        (SELECT user_id FROM users WHERE username = 'zeynep_kaya'),
        FALSE,
        FALSE
    );


-- Proje sahiplerini ve projeye katilan uyeleri proje-uye tablosuna kaydeder.
INSERT INTO project_members (project_id, user_id, role)
VALUES
    (
        (SELECT project_id FROM projects WHERE project_name = 'Acik Kaynak Not Uygulamasi'),
        (SELECT user_id FROM users WHERE username = 'ahmet_yilmaz'),
        'Owner'
    ),
    (
        (SELECT project_id FROM projects WHERE project_name = 'Acik Kaynak Not Uygulamasi'),
        (SELECT user_id FROM users WHERE username = 'zeynep_kaya'),
        'Member'
    ),
    (
        (SELECT project_id FROM projects WHERE project_name = 'Ozel Ekip Altyapi Plani'),
        (SELECT user_id FROM users WHERE username = 'zeynep_kaya'),
        'Owner'
    );


-- Ornek projeye farkli durumlarda uc gorev ekler.
-- Alt sorgular proje, atanan kullanici ve gorev durumu ID degerlerini bulur.
INSERT INTO tasks (project_id, assigned_user_id, status_id, task_title, description, due_date)
VALUES
    (
        (SELECT project_id FROM projects WHERE project_name = 'Acik Kaynak Not Uygulamasi'),
        (SELECT user_id FROM users WHERE username = 'ahmet_yilmaz'),
        (SELECT status_id FROM task_statuses WHERE status_name = 'Todo'),
        'Veritabani semasini incele',
        'Tablo ve kolon adlarini dokumanla karsilastir.',
        '2026-12-20'
    ),
    (
        (SELECT project_id FROM projects WHERE project_name = 'Acik Kaynak Not Uygulamasi'),
        (SELECT user_id FROM users WHERE username = 'zeynep_kaya'),
        (SELECT status_id FROM task_statuses WHERE status_name = 'In Progress'),
        'Kesfet ekraninda public projeleri listele',
        'is_public = 1 ve is_deleted = 0 kosuluna gore veri cek.',
        '2026-12-22'
    ),
    (
        (SELECT project_id FROM projects WHERE project_name = 'Acik Kaynak Not Uygulamasi'),
        (SELECT user_id FROM users WHERE username = 'ahmet_yilmaz'),
        (SELECT status_id FROM task_statuses WHERE status_name = 'Done'),
        'Varsayilan gorev durumlarini ekle',
        'Backlog, Todo, In Progress, Done kayitlarini olustur.',
        '2026-12-15'
    );


-- Herkese acik ve silinmemis projeleri kategori ve sahip bilgileriyle listeler.
-- INNER JOIN yalnizca iliskili kategori ve kullanici kaydi bulunan projeleri getirir.
SELECT
    p.project_id,
    p.project_name,
    c.category_name,
    u.username AS owner_username,
    p.accepts_members,
    p.created_at
FROM projects p
INNER JOIN categories c ON p.category_id = c.category_id
INNER JOIN users u ON p.owner_id = u.user_id
WHERE p.is_public = TRUE
  AND p.is_deleted = FALSE;


-- Silinmemis gorevleri proje, durum ve varsa atanan kullanici bilgileriyle listeler.
-- LEFT JOIN, goreve kullanici atanmamis olsa bile gorevin listelenmesini saglar.
SELECT
    t.task_id,
    p.project_name,
    t.task_title,
    ts.status_name,
    u.username AS assigned_username,
    t.due_date,
    t.is_deleted
FROM tasks t
INNER JOIN projects p ON t.project_id = p.project_id
INNER JOIN task_statuses ts ON t.status_id = ts.status_id
LEFT JOIN users u ON t.assigned_user_id = u.user_id
WHERE t.is_deleted = FALSE;


-- Her proje icin toplam gorev ve tamamlanmis gorev sayisini hesaplar.
-- LEFT JOIN gorevi olmayan projelerin de sonuc listesinde kalmasini saglar.
-- CASE, yalnizca durumu Done olan gorevleri tamamlanmis olarak sayar.
SELECT
    p.project_id,
    p.project_name,
    COUNT(t.task_id) AS total_tasks,
    SUM(CASE WHEN ts.status_name = 'Done' THEN 1 ELSE 0 END) AS done_tasks
FROM projects p
LEFT JOIN tasks t ON p.project_id = t.project_id AND t.is_deleted = FALSE
LEFT JOIN task_statuses ts ON t.status_id = ts.status_id
WHERE p.is_deleted = FALSE
GROUP BY p.project_id, p.project_name;


-- WHERE kosuluyla guvenli guncelleme yapilabilmesi icin bu oturumda safe update denetimini kapatir.
SET SQL_SAFE_UPDATES = 0;

-- Belirtilen gorevin durumunu Done olarak degistirir.
UPDATE tasks
SET status_id = (SELECT status_id FROM task_statuses WHERE status_name = 'Done')
WHERE task_title = 'Kesfet ekraninda public projeleri listele';

-- Gorevi fiziksel olarak silmek yerine silinmis olarak isaretler (soft delete).
UPDATE tasks
SET is_deleted = TRUE
WHERE task_title = 'Veritabani semasini incele';

-- Guncelleme islemleri bittikten sonra guvenli guncelleme denetimini yeniden acar.
SET SQL_SAFE_UPDATES = 1;

-- Silinmis isaretlenen gorevin aktif listede gorunmedigini kontrol et
-- Soft delete uygulanan gorevin aktif listede gorunmedigini kontrol eder.
SELECT task_id, task_title, is_deleted
FROM tasks
WHERE is_deleted = FALSE;