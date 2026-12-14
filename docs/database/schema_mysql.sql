-- ============================================================================
-- ESQUEMA BASE DE DATOS VETET PARA MYSQL (cPanel)
-- ============================================================================

CREATE TABLE IF NOT EXISTS clinicas (
  id CHAR(36) PRIMARY KEY,
  nombre_clinica VARCHAR(255) NOT NULL,
  logo_url TEXT,
  direccion TEXT,
  telefono VARCHAR(50),
  sitio_web VARCHAR(255),
  idioma_preferido VARCHAR(5) DEFAULT 'es',
  unidad_peso VARCHAR(5) DEFAULT 'kg',
  moneda VARCHAR(10) DEFAULT 'USD',
  tema_color VARCHAR(50) DEFAULT 'emerald',
  activo TINYINT(1) DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS perfiles_usuario (
  id CHAR(36) PRIMARY KEY,
  clinica_id CHAR(36),
  rol VARCHAR(30) NOT NULL,
  nombre_completo VARCHAR(255) NOT NULL,
  correo VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255),
  telefono VARCHAR(50),
  dispositivo_autorizado_id VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS modulos_catalogo (
  id VARCHAR(64) PRIMARY KEY,
  nombre_es VARCHAR(120) NOT NULL,
  nombre_en VARCHAR(120) NOT NULL,
  es_gratuito TINYINT(1) DEFAULT 0,
  campos_personalizados_schema JSON
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS suscripciones_modulos (
  id CHAR(36) PRIMARY KEY,
  clinica_id CHAR(36) NOT NULL,
  modulo_id VARCHAR(64) NOT NULL,
  estado VARCHAR(30) NOT NULL,
  fecha_inicio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  fecha_fin TIMESTAMP NULL,
  UNIQUE KEY uniq_clinica_modulo (clinica_id, modulo_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS zonas_grupos (
  id CHAR(36) PRIMARY KEY,
  clinica_id CHAR(36) NOT NULL,
  nombre VARCHAR(255) NOT NULL,
  descripcion TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS tutores (
  id CHAR(36) PRIMARY KEY,
  clinica_id CHAR(36) NOT NULL,
  zona_id CHAR(36),
  propietario_auth_id CHAR(36),
  nombre_completo VARCHAR(255) NOT NULL,
  correo VARCHAR(255),
  telefono VARCHAR(50),
  direccion TEXT,
  codigo_postal VARCHAR(30),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS animales (
  id CHAR(36) PRIMARY KEY,
  clinica_id CHAR(36) NOT NULL,
  tutor_id CHAR(36) NOT NULL,
  nombre VARCHAR(255) NOT NULL,
  especie VARCHAR(100) NOT NULL,
  raza VARCHAR(120),
  sexo VARCHAR(30),
  edad_texto VARCHAR(60),
  peso_actual DECIMAL(8,2),
  caracteristicas TEXT,
  foto_url TEXT,
  fecha_ingreso DATE,
  fecha_ultimo_tratamiento TIMESTAMP NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS reproduccion_registros (
  id CHAR(36) PRIMARY KEY,
  animal_id CHAR(36) NOT NULL,
  clinica_id CHAR(36) NOT NULL,
  esta_prenada TINYINT(1) DEFAULT 0,
  metodo_concepcion VARCHAR(60),
  padre_nombre_o_id VARCHAR(255),
  observaciones_uterinas TEXT,
  fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS consultas (
  id CHAR(36) PRIMARY KEY,
  clinica_id CHAR(36) NOT NULL,
  animal_id CHAR(36) NOT NULL,
  veterinario_id CHAR(36),
  modulo_id VARCHAR(64) DEFAULT 'medicina_general',
  fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  urgencia_escala INT,
  peso_registro DECIMAL(8,2),
  frecuencia_cardiaca INT,
  frecuencia_respiratoria INT,
  temperatura_c DECIMAL(4,1),
  mucosas VARCHAR(60),
  pulso VARCHAR(30),
  motilidad_izq VARCHAR(30),
  motilidad_der VARCHAR(30),
  notas_clinicas TEXT,
  diagnostico_resumen_dueno TEXT,
  receta_medica TEXT,
  campos_extra JSON,
  total_cargos DECIMAL(10,2) DEFAULT 0.00,
  metodo_pago VARCHAR(60),
  estado_pago VARCHAR(30) DEFAULT 'pendiente',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS diagramas_anatomicos (
  id CHAR(36) PRIMARY KEY,
  consulta_id CHAR(36) NOT NULL,
  clinica_id CHAR(36) NOT NULL,
  origen VARCHAR(40),
  estado_generacion VARCHAR(30) NOT NULL DEFAULT 'pendiente',
  imagen_base_url TEXT,
  trazos_json JSON,
  imagen_final_marcada_url TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS evidencias_fotos (
  id CHAR(36) PRIMARY KEY,
  consulta_id CHAR(36) NOT NULL,
  clinica_id CHAR(36) NOT NULL,
  foto_url TEXT NOT NULL,
  descripcion TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS catalogo_insumos (
  id CHAR(36) PRIMARY KEY,
  clinica_id CHAR(36) NOT NULL,
  nombre VARCHAR(255) NOT NULL,
  costo_unitario DECIMAL(10,2) DEFAULT 0.00,
  stock_actual DECIMAL(10,2) DEFAULT 0.00,
  unidad VARCHAR(50) DEFAULT 'unidad'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS catalogo_tratamientos (
  id CHAR(36) PRIMARY KEY,
  clinica_id CHAR(36) NOT NULL,
  modulo_id VARCHAR(64),
  nombre VARCHAR(255) NOT NULL,
  precio_base DECIMAL(10,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS consulta_detalle_cargos (
  id CHAR(36) PRIMARY KEY,
  consulta_id CHAR(36) NOT NULL,
  tipo VARCHAR(30),
  referencia_id CHAR(36),
  descripcion VARCHAR(255) NOT NULL,
  cantidad DECIMAL(8,2) DEFAULT 1,
  precio_unitario DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  subtotal DECIMAL(10,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS vacunas_desparasitaciones (
  id CHAR(36) PRIMARY KEY,
  clinica_id CHAR(36) NOT NULL,
  animal_id CHAR(36) NOT NULL,
  tipo VARCHAR(30),
  producto VARCHAR(255) NOT NULL,
  fecha_aplicacion DATE NOT NULL,
  fecha_proxima_dosis DATE,
  notificado_dueno TINYINT(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS citas_recordatorios (
  id CHAR(36) PRIMARY KEY,
  clinica_id CHAR(36) NOT NULL,
  animal_id CHAR(36) NOT NULL,
  tutor_id CHAR(36) NOT NULL,
  fecha_cita TIMESTAMP NOT NULL,
  motivo VARCHAR(255) NOT NULL,
  responsable VARCHAR(255),
  costo_estimado DECIMAL(10,2) DEFAULT 0.00,
  estado VARCHAR(30) DEFAULT 'programada',
  notificacion_enviada TINYINT(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS reportes_pdf (
  id CHAR(36) PRIMARY KEY,
  consulta_id CHAR(36) NOT NULL,
  clinica_id CHAR(36) NOT NULL,
  animal_id CHAR(36) NOT NULL,
  pdf_url TEXT NOT NULL,
  enviado_por VARCHAR(30) DEFAULT 'ninguno',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS gastos_propietario (
  id CHAR(36) PRIMARY KEY,
  propietario_auth_id CHAR(36) NOT NULL,
  animal_id CHAR(36) NOT NULL,
  categoria VARCHAR(40),
  descripcion VARCHAR(255) NOT NULL,
  monto DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  fecha DATE NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS app_config (
  id INT PRIMARY KEY,
  version_code INT NOT NULL,
  latest_version VARCHAR(30) NOT NULL,
  apk_url TEXT NOT NULL,
  sha256 VARCHAR(128) DEFAULT '',
  changelog TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO app_config (id, version_code, latest_version, apk_url, sha256, changelog)
VALUES (1, 1, '1.0.0', 'https://veterinaria.ilionsystems.com/vetet.apk', '', 'Versión inicial VetET');
