-- Veritabani yoksa devora adiyla olusturur; varsa mevcut veritabanini korur.
CREATE DATABASE IF NOT EXISTS devora
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

-- Sonraki SQL islemlerinin devora veritabaninda yapilmasini saglar.
USE devora;

-- Kullanicilarin giris bilgilerini ve hesap olusturma tarihini saklar.
CREATE TABLE users (
    -- Her kullanici icin otomatik artan benzersiz kimlik.
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    -- Parolanin kendisi degil, guvenli hash degeri saklanir.
    password_hash VARCHAR(255) NOT NULL,
    -- Kaydin olusturuldugu zamani otomatik belirler.
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Ayni kullanici adinin birden fazla hesapta kullanilmasini engeller.
    CONSTRAINT uq_users_username UNIQUE (username),
    -- E-posta adresinin de benzersiz olmasini saglar.
    CONSTRAINT uq_users_email UNIQUE (email)
);

-- Projelerin siniflandirilacagi kategori listesini tutar.
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL,
    -- Kategori adlarinin tekrar eklenmesini engeller.
    CONSTRAINT uq_categories_name UNIQUE (category_name)
);

-- Gorevlerde kullanilacak durum adlarini (Backlog, Todo vb.) tutar.
CREATE TABLE task_statuses (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL,
    -- Gorev durum adlarinin tekrar eklenmesini engeller.
    CONSTRAINT uq_task_statuses_name UNIQUE (status_name)
);

-- Projelerin temel bilgilerini, sahibini, kategorisini ve gorunurluk ayarlarini saklar.
CREATE TABLE projects (
    project_id INT AUTO_INCREMENT PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL,
    description TEXT NULL,
    category_id INT NOT NULL,
    owner_id INT NOT NULL,
    is_public BOOLEAN NOT NULL DEFAULT TRUE,
    accepts_members BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- TRUE ise kayit silinmis kabul edilir; fiziksel olarak silinmez.
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    -- Projeyi mevcut bir kategoriye baglar; kullanilan kategori silinemez.
    CONSTRAINT fk_projects_category
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    -- Projeyi olusturan/sahiplenen kullaniciya baglar.
    CONSTRAINT fk_projects_owner
        FOREIGN KEY (owner_id) REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- Hangi kullanicinin hangi projeye hangi rolle katildigini tutar.
CREATE TABLE project_members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    project_id INT NOT NULL,
    user_id INT NOT NULL,
    role VARCHAR(20) NOT NULL,
    joined_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Bir kullanici ayni projeye yalnizca bir kez uye olabilir.
    CONSTRAINT uq_project_members_project_user UNIQUE (project_id, user_id),
    -- Rol degerini yalnizca Owner veya Member ile sinirlar.
    CONSTRAINT chk_project_members_role CHECK (role IN ('Owner', 'Member')),
    -- Proje silinirse o projeye ait uyelik kayitlari da silinir.
    CONSTRAINT fk_project_members_project
        FOREIGN KEY (project_id) REFERENCES projects(project_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    -- Kullanici silinirse ilgili proje uyelik kayitlari da silinir.
    CONSTRAINT fk_project_members_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

-- Proje gorevlerini, atanan kullaniciyi, durumunu ve teslim tarihini saklar.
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
    -- Gorevin hangi projeye ait oldugunu belirler; proje silinirse gorevler de silinir.
    CONSTRAINT fk_tasks_project
        FOREIGN KEY (project_id) REFERENCES projects(project_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    -- Atanan kullanici silinirse gorev korunur, atanan kullanici alani NULL olur.
    CONSTRAINT fk_tasks_assigned_user
        FOREIGN KEY (assigned_user_id) REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    -- Gorevi tanimli bir durum kaydina baglar.
    CONSTRAINT fk_tasks_status
        FOREIGN KEY (status_id) REFERENCES task_statuses(status_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- Uygulamada kullanilabilecek varsayilan proje kategorilerini ekler.
INSERT INTO categories (category_name) VALUES
    ('Acik Kaynak'),
    ('DevOps ve Altyapi'),
    ('Egitim'),
    ('Gelistirici Araclari'),
    ('Mobil Uygulama'),
    ('Oyun Gelistirme'),
    ('Web Gelistirme'),
    ('Yapay Zeka ve Veri');

-- Gorevlerin baslangicta kullanacagi dort durumu ekler.
INSERT INTO task_statuses (status_name) VALUES
    ('Backlog'),
    ('Todo'),
    ('In Progress'),
    ('Done');