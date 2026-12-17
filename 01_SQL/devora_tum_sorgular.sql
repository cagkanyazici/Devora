-- Veritabani yoksa devora adiyla olusturur.
CREATE DATABASE IF NOT EXISTS devora
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;
-- Sonraki komutlari devora veritabaninda calistirir.
USE devora;
-- Kullanici hesaplarini ve parola hash degerlerini saklar.
CREATE TABLE users(
user_id INT AUTO_INCREMENT PRIMARY KEY,
username VARCHAR(50) NOT NULL,
email VARCHAR(100) NOT NULL,
password_hash VARCHAR (255) NOT NULL,
created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
CONSTRAINT uq_users_username UNIQUE (username),
CONSTRAINT uq_users_email UNIQUE (email)
);
-- Proje kategorilerini saklar.
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL,
    CONSTRAINT uq_categories_name UNIQUE (category_name)
);

-- Gorev durumlarini saklar.
CREATE TABLE task_statuses (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL,
    CONSTRAINT uq_task_statuses_name UNIQUE (status_name)
);

-- Proje bilgilerini, gorunurlugunu, kategorisini ve sahibini saklar.
CREATE TABLE projects (
    project_id INT AUTO_INCREMENT PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL,
    description TEXT NULL,
    category_id INT NOT NULL,
    owner_id INT NOT NULL,
    is_public BOOLEAN NOT NULL DEFAULT TRUE,
    accepts_members BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_projects_category
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_projects_owner
        FOREIGN KEY (owner_id) REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- Projelerdeki kullanici uyeliklerini ve rollerini saklar.
CREATE TABLE project_members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    project_id INT NOT NULL,
    user_id INT NOT NULL,
    role VARCHAR(20) NOT NULL,
    joined_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_project_members_project_user UNIQUE (project_id, user_id),
    CONSTRAINT chk_project_members_role CHECK (role IN ('Owner', 'Member')),
    CONSTRAINT fk_project_members_project
        FOREIGN KEY (project_id) REFERENCES projects(project_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_project_members_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

-- Proje gorevlerini, atamalarini, durumlarini ve tarihlerini saklar.
CREATE TABLE tasks (
    task_id INT AUTO_INCREMENT PRIMARY KEY,
    project_id INT NOT NULL,
    assigned_user_id INT NULL,
    status_id INT NOT NULL,
    task_title VARCHAR(100) NOT NULL,
    description TEXT NULL,
    due_date DATE NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_tasks_project
        FOREIGN KEY (project_id) REFERENCES projects(project_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_tasks_assigned_user
        FOREIGN KEY (assigned_user_id) REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    CONSTRAINT fk_tasks_status
        FOREIGN KEY (status_id) REFERENCES task_statuses(status_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- Varsayilan proje kategorilerini ekler.
INSERT INTO categories (category_name) VALUES
    ('Acik Kaynak'),
    ('DevOps ve Altyapi'),
    ('Egitim'),
    ('Gelistirici Araclari'),
    ('Mobil Uygulama'),
    ('Oyun Gelistirme'),
    ('Web Gelistirme'),
    ('Yapay Zeka ve Veri');

-- Varsayilan gorev durumlarini ekler.
INSERT INTO task_statuses (status_name) VALUES
    ('Backlog'),
    ('Todo'),
    ('In Progress'),
    ('Done');
    
    -- Eklenen kategori kayitlarini goruntuler.
SELECT * FROM categories;
-- Eklenen gorev durumlarini goruntuler.
SELECT * FROM task_statuses;
-- Test amacli ornek kullanicilari ekler.
INSERT INTO users (username, email, password_hash) VALUES
    ('ahmet_yilmaz', 'ahmet.ornek@example.com', 'test_hash_ahmet_123'),
    ('zeynep_kaya', 'zeynep.ornek@example.com', 'test_hash_zeynep_456'),
    ('mert_demir', 'mert.ornek@example.com', 'test_hash_mert_789');
    -- Acik ve ozel erisimli ornek projeler olusturur.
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
    -- Ornek projelere sahip ve uye rollerini ekler.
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
    -- Ornek proje gorevlerini ve gorev durumlarini ekler.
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
    -- Acik ve silinmemis projeleri kategori ve sahip bilgileriyle listeler.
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
  -- Aktif gorevleri proje, durum ve atanmis kullanici bilgileriyle listeler.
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
-- Her proje icin toplam ve tamamlanmis gorev sayisini hesaplar.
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
-- Guncelleme sorgularinin calismasi icin safe update denetimini gecici kapatir.
SET SQL_SAFE_UPDATES = 0;
-- Secilen gorevin durumunu Done olarak gunceller.
UPDATE tasks
SET status_id = (SELECT status_id FROM task_statuses WHERE status_name = 'Done')
WHERE task_title = 'Kesfet ekraninda public projeleri listele';
-- Gorevi kalici silmek yerine silinmis olarak isaretler (soft delete).
UPDATE tasks
SET is_deleted = TRUE
WHERE task_title = 'Veritabani semasini incele';
-- Silinmis isaretlenen gorevin aktif listede yer almadigini kontrol eder.
SELECT task_id, task_title, is_deleted
FROM tasks
WHERE is_deleted = FALSE;

-- Safe update denetimini yeniden acar.
SET SQL_SAFE_UPDATES = 1;