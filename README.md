# DEVORA – Proje Yönetim Sistemi Veritabanı

DEVORA, ekiplerin projelerini, üyelerini ve görevlerini takip edebilmesi için tasarlanmış bir **proje yönetim sistemi**nin **MySQL veritabanı** altyapısıdır. Kullanıcılar proje oluşturabilir, projelere üye olarak katılabilir ve görevleri durumlarına göre (Backlog, Todo, In Progress, Done) takip edebilir.

> Bu depo yalnızca MySQL veritabanı katmanını içerir.

## 👥 Proje Ekibi

| İsim | Görev |
|------|-------|
| **İlayda Karagöz** | Veritabanı tasarımı, ER diyagramı, normalizasyon, tablolar |
| **Çağkan Nuh Yazıcı** | İlişkiler, örnek veriler, sorgular ve testler |

## 📁 Klasör Yapısı

```
Devora/
├── 01_SQL/
│   ├── devora_database.sql       → Veritabanı, tablolar, ilişkiler ve varsayılan veriler
│   ├── devora_test_queries.sql   → Örnek test verileri ve test sorguları
│   └── devora_tum_sorgular.sql   → Tüm SQL kodlarının tek dosyada hali
├── 02_Diyagram/
│   └── devora_er_diyagram.png    → ER (Varlık-İlişki) diyagramı
├── 03_Ekran_Goruntuleri/         → MySQL Workbench ekran görüntüleri
└── README.md
```

## ⚙️ Kurulum

1. MySQL Server'ın çalıştığından emin olun ve **MySQL Workbench** ile bağlanın.
2. `01_SQL/devora_database.sql` dosyasını açıp baştan sona çalıştırın.
   Bu adım `devora` veritabanını, 6 tabloyu, ilişkileri ve varsayılan kategori / görev durumu kayıtlarını oluşturur.
3. Test verilerini ve sorgularını denemek için `01_SQL/devora_test_queries.sql` dosyasını çalıştırın.

## 🗂️ Tablolar

| Tablo | Açıklama | Alanlar |
|-------|----------|---------|
| `users` | Sisteme kayıtlı kullanıcılar | user_id (PK), username (UNIQUE), email (UNIQUE), password_hash, created_at |
| `categories` | Proje kategorileri | category_id (PK), category_name (UNIQUE) |
| `task_statuses` | Standart görev durumları | status_id (PK), status_name (UNIQUE) |
| `projects` | Oluşturulan projeler | project_id (PK), project_name, description, category_id (FK), owner_id (FK), is_public, accepts_members, created_at, is_deleted |
| `project_members` | Proje üyelikleri ve rolleri (Owner / Member) | member_id (PK), project_id (FK), user_id (FK), role, joined_at — (project_id, user_id) ikilisi UNIQUE |
| `tasks` | Projelere ait görevler | task_id (PK), project_id (FK), assigned_user_id (FK), status_id (FK), task_title, description, due_date, created_at, is_deleted |

## 🔗 İlişkiler

| İlişki | Bağlantı Alanı | Silme Davranışı |
|--------|----------------|-----------------|
| users (1) → (N) projects | owner_id | RESTRICT |
| categories (1) → (N) projects | category_id | RESTRICT |
| projects (1) → (N) project_members | project_id | CASCADE |
| users (1) → (N) project_members | user_id | CASCADE |
| projects (1) → (N) tasks | project_id | CASCADE |
| users (1) → (N) tasks | assigned_user_id | SET NULL |
| task_statuses (1) → (N) tasks | status_id | RESTRICT |

![ER Diyagramı](02_Diyagram/devora_er_diyagram.png)

## 📌 Varsayılan Veriler

- **Kategoriler:** Açık Kaynak, DevOps ve Altyapı, Eğitim, Geliştirici Araçları, Mobil Uygulama, Oyun Geliştirme, Web Geliştirme, Yapay Zeka ve Veri
- **Görev Durumları:** Backlog, Todo, In Progress, Done

## ✅ Test Sonuçları

| # | Test | Durum |
|---|------|-------|
| 1 | Veritabanı ve 6 tablonun oluşturulması | ✔️ Başarılı |
| 2 | Varsayılan kategori ve görev durumlarının eklenmesi | ✔️ Başarılı |
| 3 | Örnek kullanıcı, proje, üye ve görev kayıtlarının eklenmesi (INSERT) | ✔️ Başarılı |
| 4 | JOIN ve filtreleme sorguları (SELECT) | ✔️ Başarılı |
| 5 | Görev durumu güncelleme ve Soft Delete (UPDATE / is_deleted) | ✔️ Başarılı |
| 6 | UNIQUE ve Foreign Key kısıtları (mükerrer kayıt engelleme) | ✔️ Başarılı |

## 🖼️ Ekran Görüntüleri

| Tablolar | Foreign Key'ler |
|----------|-----------------|
| ![Tablolar](03_Ekran_Goruntuleri/database_tables.png) | ![Foreign Key](03_Ekran_Goruntuleri/foreign_keys_png.png) |

| Foreign Key Detayı | Test Sonuçları |
|--------------------|----------------|
| ![Foreign Key Detayı](03_Ekran_Goruntuleri/foreign_key_png.png) | ![Test Sonuçları](03_Ekran_Goruntuleri/test_results_png.png) |

## 🔒 Önemli Notlar

- Parolalar düz metin olarak değil, **hash** değeri olarak saklanır.
- Proje ve görev silme işlemlerinde kayıtlar kalıcı olarak silinmez; `is_deleted` alanı ile işaretlenir (**Soft Delete**).
- Listelemelerde `is_deleted = 0` filtresi kullanılmalıdır; herkese açık projeler için ayrıca `is_public = 1` filtresi eklenir.
- Test verilerindeki kullanıcılar ve e-posta adresleri tamamen örnek amaçlıdır; depoda gerçek kişisel bilgi veya şifre bulunmaz.

## 🛠️ Kullanılan Teknolojiler

- MySQL Server 8
- MySQL Workbench
