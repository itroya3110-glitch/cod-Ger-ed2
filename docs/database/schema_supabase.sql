-- ============================================================================
-- ESQUEMA BASE DE DATOS VETET: SAAS VETERINARIO + FUTURA APP PROPIETARIOS
-- Motor: PostgreSQL (Supabase)
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS clinicas (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  nombre_clinica TEXT NOT NULL,
  logo_url TEXT,
  direccion TEXT,
  telefono TEXT,
  sitio_web TEXT,
  idioma_preferido TEXT DEFAULT 'es' CHECK (idioma_preferido IN ('es', 'en')),
  unidad_peso TEXT DEFAULT 'kg' CHECK (unidad_peso IN ('kg', 'lb')),
  moneda TEXT DEFAULT 'USD',
  tema_color TEXT DEFAULT 'emerald',
  activo BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS perfiles_usuario (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  clinica_id UUID REFERENCES clinicas(id) ON DELETE SET NULL,
  rol TEXT NOT NULL CHECK (rol IN ('superadmin', 'veterinario', 'propietario')),
  nombre_completo TEXT NOT NULL,
  correo TEXT NOT NULL,
  telefono TEXT,
  dispositivo_autorizado_id TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS modulos_catalogo (
  id TEXT PRIMARY KEY,
  nombre_es TEXT NOT NULL,
  nombre_en TEXT NOT NULL,
  es_gratuito BOOLEAN DEFAULT FALSE,
  campos_personalizados_schema JSONB DEFAULT '[]'::jsonb
);

CREATE TABLE IF NOT EXISTS suscripciones_modulos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  clinica_id UUID NOT NULL REFERENCES clinicas(id) ON DELETE CASCADE,
  modulo_id TEXT NOT NULL REFERENCES modulos_catalogo(id),
  estado TEXT NOT NULL CHECK (estado IN ('activo', 'inactivo', 'vencido')),
  fecha_inicio TIMESTAMPTZ DEFAULT NOW(),
  fecha_fin TIMESTAMPTZ,
  UNIQUE (clinica_id, modulo_id)
);

CREATE TABLE IF NOT EXISTS zonas_grupos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  clinica_id UUID NOT NULL REFERENCES clinicas(id) ON DELETE CASCADE,
  nombre TEXT NOT NULL,
  descripcion TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS tutores (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  clinica_id UUID NOT NULL REFERENCES clinicas(id) ON DELETE CASCADE,
  zona_id UUID REFERENCES zonas_grupos(id) ON DELETE SET NULL,
  propietario_auth_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  nombre_completo TEXT NOT NULL,
  correo TEXT,
  telefono TEXT,
  direccion TEXT,
  codigo_postal TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS animales (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  clinica_id UUID NOT NULL REFERENCES clinicas(id) ON DELETE CASCADE,
  tutor_id UUID NOT NULL REFERENCES tutores(id) ON DELETE CASCADE,
  nombre TEXT NOT NULL,
  especie TEXT NOT NULL,
  raza TEXT,
  sexo TEXT CHECK (sexo IN ('macho', 'hembra', 'indeterminado')),
  edad_texto TEXT,
  peso_actual NUMERIC(8,2),
  caracteristicas TEXT,
  foto_url TEXT,
  fecha_ingreso DATE DEFAULT CURRENT_DATE,
  fecha_ultimo_tratamiento TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS reproduccion_registros (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  animal_id UUID NOT NULL REFERENCES animales(id) ON DELETE CASCADE,
  clinica_id UUID NOT NULL REFERENCES clinicas(id) ON DELETE CASCADE,
  esta_prenada BOOLEAN DEFAULT FALSE,
  metodo_concepcion TEXT CHECK (metodo_concepcion IN ('monta_natural', 'inseminacion_artificial', 'transferencia_embriones')),
  padre_nombre_o_id TEXT,
  observaciones_uterinas TEXT,
  fecha_registro TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS consultas (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  clinica_id UUID NOT NULL REFERENCES clinicas(id) ON DELETE CASCADE,
  animal_id UUID NOT NULL REFERENCES animales(id) ON DELETE CASCADE,
  veterinario_id UUID REFERENCES perfiles_usuario(id),
  modulo_id TEXT REFERENCES modulos_catalogo(id) DEFAULT 'medicina_general',
  fecha_hora TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  urgencia_escala INT CHECK (urgencia_escala BETWEEN 1 AND 10),
  peso_registro NUMERIC(8,2),
  frecuencia_cardiaca INT,
  frecuencia_respiratoria INT,
  temperatura_c NUMERIC(4,1),
  mucosas TEXT,
  pulso TEXT CHECK (pulso IN ('presente', 'ausente')),
  motilidad_izq TEXT CHECK (motilidad_izq IN ('ausente', 'disminuido', 'normal', 'aumentado')),
  motilidad_der TEXT CHECK (motilidad_der IN ('ausente', 'disminuido', 'normal', 'aumentado')),
  notas_clinicas TEXT,
  diagnostico_resumen_dueno TEXT,
  receta_medica TEXT,
  campos_extra JSONB DEFAULT '{}'::jsonb,
  total_cargos NUMERIC(10,2) DEFAULT 0.00,
  metodo_pago TEXT,
  estado_pago TEXT DEFAULT 'pendiente' CHECK (estado_pago IN ('pagado', 'pendiente')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS diagramas_anatomicos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  consulta_id UUID NOT NULL REFERENCES consultas(id) ON DELETE CASCADE,
  clinica_id UUID NOT NULL REFERENCES clinicas(id) ON DELETE CASCADE,
  origen TEXT CHECK (origen IN ('manual_usuario', 'ia_openai', 'ia_gemini')),
  estado_generacion TEXT NOT NULL DEFAULT 'pendiente' CHECK (estado_generacion IN ('generado', 'no_generado', 'pendiente')),
  imagen_base_url TEXT,
  trazos_json JSONB DEFAULT '[]'::jsonb,
  imagen_final_marcada_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS evidencias_fotos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  consulta_id UUID NOT NULL REFERENCES consultas(id) ON DELETE CASCADE,
  clinica_id UUID NOT NULL REFERENCES clinicas(id) ON DELETE CASCADE,
  foto_url TEXT NOT NULL,
  descripcion TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS catalogo_insumos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  clinica_id UUID NOT NULL REFERENCES clinicas(id) ON DELETE CASCADE,
  nombre TEXT NOT NULL,
  costo_unitario NUMERIC(10,2) DEFAULT 0.00,
  stock_actual NUMERIC(10,2) DEFAULT 0.00,
  unidad TEXT DEFAULT 'unidad'
);

CREATE TABLE IF NOT EXISTS catalogo_tratamientos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  clinica_id UUID NOT NULL REFERENCES clinicas(id) ON DELETE CASCADE,
  modulo_id TEXT REFERENCES modulos_catalogo(id),
  nombre TEXT NOT NULL,
  precio_base NUMERIC(10,2) NOT NULL DEFAULT 0.00
);

CREATE TABLE IF NOT EXISTS consulta_detalle_cargos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  consulta_id UUID NOT NULL REFERENCES consultas(id) ON DELETE CASCADE,
  tipo TEXT CHECK (tipo IN ('tratamiento', 'insumo')),
  referencia_id UUID,
  descripcion TEXT NOT NULL,
  cantidad NUMERIC(8,2) DEFAULT 1,
  precio_unitario NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  subtotal NUMERIC(10,2) NOT NULL DEFAULT 0.00
);

CREATE TABLE IF NOT EXISTS vacunas_desparasitaciones (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  clinica_id UUID NOT NULL REFERENCES clinicas(id) ON DELETE CASCADE,
  animal_id UUID NOT NULL REFERENCES animales(id) ON DELETE CASCADE,
  tipo TEXT CHECK (tipo IN ('vacuna', 'desparasitacion')),
  producto TEXT NOT NULL,
  fecha_aplicacion DATE NOT NULL DEFAULT CURRENT_DATE,
  fecha_proxima_dosis DATE,
  notificado_dueno BOOLEAN DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS citas_recordatorios (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  clinica_id UUID NOT NULL REFERENCES clinicas(id) ON DELETE CASCADE,
  animal_id UUID NOT NULL REFERENCES animales(id) ON DELETE CASCADE,
  tutor_id UUID NOT NULL REFERENCES tutores(id) ON DELETE CASCADE,
  fecha_cita TIMESTAMPTZ NOT NULL,
  motivo TEXT NOT NULL,
  responsable TEXT,
  costo_estimado NUMERIC(10,2) DEFAULT 0.00,
  estado TEXT DEFAULT 'programada' CHECK (estado IN ('programada', 'completada', 'cancelada')),
  notificacion_enviada BOOLEAN DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS reportes_pdf (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  consulta_id UUID NOT NULL REFERENCES consultas(id) ON DELETE CASCADE,
  clinica_id UUID NOT NULL REFERENCES clinicas(id) ON DELETE CASCADE,
  animal_id UUID NOT NULL REFERENCES animales(id) ON DELETE CASCADE,
  pdf_url TEXT NOT NULL,
  enviado_por TEXT CHECK (enviado_por IN ('whatsapp', 'correo', 'ninguno')) DEFAULT 'ninguno',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS gastos_propietario (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  propietario_auth_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  animal_id UUID NOT NULL REFERENCES animales(id) ON DELETE CASCADE,
  categoria TEXT CHECK (categoria IN ('veterinario', 'alimentacion', 'insumos', 'otro')),
  descripcion TEXT NOT NULL,
  monto NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  fecha DATE NOT NULL DEFAULT CURRENT_DATE
);

-- Config remota para Auto-Update APK
CREATE TABLE IF NOT EXISTS app_config (
  id INT PRIMARY KEY DEFAULT 1,
  version_code INT NOT NULL,
  latest_version TEXT NOT NULL,
  apk_url TEXT NOT NULL,
  sha256 TEXT DEFAULT '',
  changelog TEXT DEFAULT ''
);

GRANT SELECT ON app_config TO anon, authenticated;

ALTER TABLE tutores ENABLE ROW LEVEL SECURITY;
ALTER TABLE animales ENABLE ROW LEVEL SECURITY;
ALTER TABLE consultas ENABLE ROW LEVEL SECURITY;
ALTER TABLE reportes_pdf ENABLE ROW LEVEL SECURITY;
