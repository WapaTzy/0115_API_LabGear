-- LabGear Lab Informatika UMY MySQL Database Schema (4 Entitas Utama Saling Berelasi)
-- Khusus Laboratorium Teknik Informatika / Teknologi Informasi UMY
-- Selaras dengan SRS_LabGear_v1.1.docx (Tanpa Room DB di Android)

CREATE DATABASE IF NOT EXISTS labgear_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE labgear_db;

-- 1. Tabel Users (Mahasiswa & Laboran UMY beserta Fakultas & Prodi)
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nim_nip VARCHAR(30) NOT NULL UNIQUE,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('MAHASISWA', 'LABORAN') NOT NULL DEFAULT 'MAHASISWA',
  faculty VARCHAR(100) DEFAULT NULL,
  study_program VARCHAR(100) DEFAULT NULL,
  phone_number VARCHAR(25) DEFAULT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  refresh_token VARCHAR(512) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. Tabel Categories (Kelompok Laboratorium Informatika UMY)
CREATE TABLE IF NOT EXISTS categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE,
  description TEXT,
  lab_location VARCHAR(120) NOT NULL,
  icon_key VARCHAR(40) NOT NULL DEFAULT 'gear',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 3. Tabel Equipments (Peralatan Lab Informatika UMY dengan field dinamis specifications_json)
CREATE TABLE IF NOT EXISTS equipments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  category_id INT NOT NULL,
  code VARCHAR(40) NOT NULL UNIQUE,
  name VARCHAR(120) NOT NULL,
  brand_model VARCHAR(100) NOT NULL,
  total_stock INT NOT NULL DEFAULT 1,
  available_stock INT NOT NULL DEFAULT 1,
  condition_status ENUM('BAIK', 'PERBAIKAN', 'RUSAK') NOT NULL DEFAULT 'BAIK',
  specifications_json JSON NOT NULL,
  image_url VARCHAR(255) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_equipments_category
    FOREIGN KEY (category_id) REFERENCES categories(id)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 4. Tabel Loans (Transaksi Peminjaman menghubungkan Users & Equipments)
CREATE TABLE IF NOT EXISTS loans (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ticket_code VARCHAR(30) NOT NULL UNIQUE,
  user_id INT NOT NULL,
  equipment_id INT NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  loan_date DATE NOT NULL,
  due_date DATE NOT NULL,
  return_date DATE DEFAULT NULL,
  purpose TEXT NOT NULL,
  status ENUM(
    'MENUNGGU_PERSETUJUAN',
    'DIPINJAM',
    'MENUNGGU_VERIFIKASI',
    'SELESAI',
    'DITOLAK'
  ) NOT NULL DEFAULT 'MENUNGGU_PERSETUJUAN',
  return_photo_url VARCHAR(255) DEFAULT NULL,
  inspection_notes TEXT DEFAULT NULL,
  verified_by INT DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_loans_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_loans_equipment
    FOREIGN KEY (equipment_id) REFERENCES equipments(id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_loans_verifier
    FOREIGN KEY (verified_by) REFERENCES users(id)
    ON UPDATE CASCADE ON DELETE SET NULL
);

-- Seed Kategori Lab Informatika UMY
INSERT IGNORE INTO categories (id, name, description, lab_location, icon_key) VALUES
(1, 'Jaringan Komputer', 'Router, Managed Switch, Access Point & perangkat praktikum jaringan', 'Lab Jaringan TI, Gedung Siti Walidah Lt. 3 UMY', 'network'),
(2, 'IoT & Embedded', 'Mikrokontroler ESP32, Raspberry Pi, Arduino & modul sensor IoT', 'Lab Embedded & IoT TI, Gedung Siti Walidah Lt. 2 UMY', 'chip'),
(3, 'Kabel & Tester', 'Kabel UTP Cat6, Fiber Patch Cord, Crimping Tool & LAN Tester', 'Lab Infrastruktur TI, Gedung Siti Walidah Lt. 3 UMY', 'cable'),
(4, 'Computer Vision & VR', 'Webcam 4K, Headset VR & perangkat uji grafika komputer/AI', 'Lab Multimedia & AI TI, Gedung Siti Walidah Lt. 2 UMY', 'vision'),
(5, 'Keamanan Siber', 'Security Key, Adapter Audit WiFi & perangkat forensik jaringan', 'Lab Cyber Security TI, Gedung Siti Walidah Lt. 3 UMY', 'security'),
(6, 'Mobile & Debugging', 'Smartphone uji Android/iOS, USB-C Debug Hub & perangkat PAM', 'Lab Pemrograman Mobile TI, Gedung Siti Walidah Lt. 2 UMY', 'mobile');

-- Seed Peralatan Lab Informatika UMY (dengan field dinamis JSON)
INSERT IGNORE INTO equipments (id, category_id, code, name, brand_model, total_stock, available_stock, condition_status, specifications_json) VALUES
(1, 1, 'TI-RTR-01', 'MikroTik hEX RB750Gr3', 'MikroTik', 10, 9, 'BAIK', JSON_OBJECT('Ports', '5x Gigabit Ethernet', 'CPU', '880MHz Dual Core', 'OS', 'RouterOS v7')),
(2, 1, 'TI-SWT-04', 'Cisco Catalyst 2960-L 24-Port', 'Cisco', 5, 5, 'BAIK', JSON_OBJECT('Ports', '24x GigE + 4 SFP', 'Managed', 'Layer 2 CLI', 'Power', 'AC 220V')),
(3, 1, 'TI-AP-07', 'Ubiquiti UniFi 6 Pro AP', 'Ubiquiti', 6, 6, 'BAIK', JSON_OBJECT('Standar', 'Wi-Fi 6 (AX5400)', 'PoE', '802.3at PoE+', 'Cakupan', 'Lab Jaringan TI')),
(4, 2, 'IOT-ESP-12', 'ESP32 DevKit V1 + Sensor Kit', 'Espressif', 20, 18, 'BAIK', JSON_OBJECT('Tegangan', '3.3V / USB 5V', 'Koneksi', 'WiFi 2.4GHz & BLE', 'Isi Kit', 'DHT22, Ultrasonic, Relay')),
(5, 2, 'IOT-RPI-03', 'Raspberry Pi 5 8GB Starter Kit', 'Raspberry Pi', 8, 8, 'BAIK', JSON_OBJECT('RAM', '8 GB LPDDR4X', 'CPU', 'Quad-Core Cortex-A76', 'Storage', 'MicroSD 64GB')),
(6, 2, 'IOT-ARD-05', 'Arduino Mega 2560 + Breadboard', 'Arduino', 14, 14, 'BAIK', JSON_OBJECT('Pin Digital', '54 I/O Pins', 'Analog', '16 Input', 'Kabel', 'USB Type-B + Jumper')),
(7, 3, 'CBL-UTP-09', 'Kabel UTP Cat6 Patch Cord 5m', 'Belden', 30, 30, 'BAIK', JSON_OBJECT('Panjang', '5 Meter', 'Tipe', 'Straight RJ45', 'Bandwidth', '10 Gbps')),
(8, 3, 'CBL-TST-02', 'LAN Cable Tester & Crimping Kit', 'Fluke / Tekiro', 10, 10, 'BAIK', JSON_OBJECT('Support', 'RJ45 Cat5e/Cat6 & RJ11', 'Kelengkapan', 'Crimping + Stripping', 'Baterai', '9V Included')),
(9, 4, 'CVR-CAM-01', 'Logitech Brio 4K StreamCam + Tripod', 'Logitech', 6, 6, 'BAIK', JSON_OBJECT('Resolusi', '4K UHD 30fps / 1080p 60fps', 'Koneksi', 'USB-C 3.0', 'Penggunaan', 'Computer Vision & AI')),
(10, 4, 'CVR-VR-02', 'Meta Quest 3 128GB Dev Kit', 'Meta', 3, 3, 'BAIK', JSON_OBJECT('Storage', '128 GB', 'Resolusi', '2064x2208 per mata', 'Penggunaan', 'Grafika & VR Lab TI')),
(11, 5, 'SEC-YUB-01', 'YubiKey 5C NFC Hardware Key', 'Yubico', 8, 8, 'BAIK', JSON_OBJECT('Protokol', 'FIDO2, WebAuthn, PGP, OATH', 'Interface', 'USB-C & NFC', 'Penggunaan', 'Praktikum Kriptografi')),
(12, 6, 'MOB-AND-01', 'Samsung Galaxy A55 5G (Uji PAM)', 'Samsung', 6, 6, 'BAIK', JSON_OBJECT('OS', 'Android 14 / One UI', 'RAM', '8 GB / 256 GB', 'Status', 'USB Debugging Ready'));
