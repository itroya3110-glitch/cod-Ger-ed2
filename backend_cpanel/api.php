<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

$configFile = __DIR__ . '/config.php';
if (!file_exists($configFile)) {
    http_response_code(500);
    echo json_encode(['error' => 'config.php no encontrado en el servidor']);
    exit;
}

$cfg = require $configFile;
try {
    $pdo = new PDO(
        "mysql:host={$cfg['host']};dbname={$cfg['db']};charset=utf8mb4",
        $cfg['user'],
        $cfg['pass'],
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
    );
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Error de conexión MySQL']);
    exit;
}

function readJsonBody(): array {
    $raw = file_get_contents('php://input');
    if (!$raw) return [];
    $decoded = json_decode($raw, true);
    return is_array($decoded) ? $decoded : [];
}

function uuidV4(): string {
    $data = random_bytes(16);
    $data[6] = chr((ord($data[6]) & 0x0f) | 0x40);
    $data[8] = chr((ord($data[8]) & 0x3f) | 0x80);
    return vsprintf('%s%s-%s-%s-%s-%s%s%s', str_split(bin2hex($data), 4));
}

$action = $_GET['action'] ?? 'health';

if ($action === 'health') {
    echo json_encode(['ok' => true, 'service' => 'vetet-cpanel-api', 'mysql' => 'connected']);
    exit;
}

if ($action === 'app_config') {
    $stmt = $pdo->query('SELECT version_code, latest_version, apk_url, sha256, changelog FROM app_config WHERE id = 1');
    $row = $stmt->fetch(PDO::FETCH_ASSOC);
    if (!$row || (int)($row['version_code'] ?? 0) < 2) {
        $row = [
            'version_code' => 2,
            'latest_version' => '1.0.2',
            'apk_url' => 'https://veterinaria.ilionsystems.com/vetet.apk',
            'sha256' => $row['sha256'] ?? '',
            'changelog' => 'v1.0.2: Logo EQUU TECH HD, Splash, Login MySQL, Clientes con múltiples mascotas.',
        ];
    }
    echo json_encode($row);
    exit;
}

if ($action === 'tutores') {
    if ($_SERVER['REQUEST_METHOD'] === 'GET') {
        $stmt = $pdo->query('SELECT id, clinica_id, nombre_completo, correo, telefono, direccion, codigo_postal, created_at FROM tutores ORDER BY created_at DESC LIMIT 100');
        echo json_encode(['items' => $stmt->fetchAll(PDO::FETCH_ASSOC)]);
        exit;
    }
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        $body = readJsonBody();
        $name = trim((string)($body['nombre_completo'] ?? ''));
        if ($name === '') {
            http_response_code(400);
            echo json_encode(['error' => 'nombre_completo es obligatorio']);
            exit;
        }
        $id = $body['id'] ?? uuidV4();
        $clinicaId = $body['clinica_id'] ?? '00000000-0000-0000-0000-000000000001';
        $stmt = $pdo->prepare(
            'INSERT INTO tutores (id, clinica_id, nombre_completo, correo, telefono, direccion, codigo_postal)
             VALUES (:id, :clinica_id, :nombre, :correo, :telefono, :direccion, :cp)'
        );
        $stmt->execute([
            ':id' => $id,
            ':clinica_id' => $clinicaId,
            ':nombre' => $name,
            ':correo' => $body['correo'] ?? null,
            ':telefono' => $body['telefono'] ?? null,
            ':direccion' => $body['direccion'] ?? null,
            ':cp' => $body['codigo_postal'] ?? null,
        ]);
        http_response_code(201);
        echo json_encode(['ok' => true, 'id' => $id]);
        exit;
    }
}

if ($action === 'consultas') {
    if ($_SERVER['REQUEST_METHOD'] === 'GET') {
        $stmt = $pdo->query('SELECT id, clinica_id, animal_id, urgencia_escala, peso_registro, frecuencia_cardiaca, frecuencia_respiratoria, temperatura_c, mucosas, pulso, motilidad_izq, motilidad_der, notas_clinicas, diagnostico_resumen_dueno, total_cargos, estado_pago, created_at FROM consultas ORDER BY created_at DESC LIMIT 100');
        echo json_encode(['items' => $stmt->fetchAll(PDO::FETCH_ASSOC)]);
        exit;
    }
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        $body = readJsonBody();
        $id = $body['id'] ?? uuidV4();
        $clinicaId = $body['clinica_id'] ?? '00000000-0000-0000-0000-000000000001';
        $animalId = $body['animal_id'] ?? '00000000-0000-0000-0000-000000000001';
        $stmt = $pdo->prepare(
            'INSERT INTO consultas (
                id, clinica_id, animal_id, urgencia_escala, peso_registro,
                frecuencia_cardiaca, frecuencia_respiratoria, temperatura_c,
                mucosas, pulso, motilidad_izq, motilidad_der,
                notas_clinicas, diagnostico_resumen_dueno, total_cargos, estado_pago
            ) VALUES (
                :id, :clinica_id, :animal_id, :urgencia, :peso,
                :fc, :fr, :temp,
                :mucosas, :pulso, :mot_izq, :mot_der,
                :notas, :diag, :total, :estado_pago
            )'
        );
        $stmt->execute([
            ':id' => $id,
            ':clinica_id' => $clinicaId,
            ':animal_id' => $animalId,
            ':urgencia' => $body['urgencia_escala'] ?? null,
            ':peso' => $body['peso_registro'] ?? null,
            ':fc' => $body['frecuencia_cardiaca'] ?? null,
            ':fr' => $body['frecuencia_respiratoria'] ?? null,
            ':temp' => $body['temperatura_c'] ?? null,
            ':mucosas' => $body['mucosas'] ?? null,
            ':pulso' => $body['pulso'] ?? null,
            ':mot_izq' => $body['motilidad_izq'] ?? null,
            ':mot_der' => $body['motilidad_der'] ?? null,
            ':notas' => $body['notas_clinicas'] ?? null,
            ':diag' => $body['diagnostico_resumen_dueno'] ?? null,
            ':total' => $body['total_cargos'] ?? 0.00,
            ':estado_pago' => $body['estado_pago'] ?? 'pendiente',
        ]);
        http_response_code(201);
        echo json_encode(['ok' => true, 'id' => $id]);
        exit;
    }
}

if ($action === 'auth_register' && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $body = readJsonBody();
    $fullName = trim((string)($body['nombre_completo'] ?? ''));
    $email = strtolower(trim((string)($body['correo'] ?? '')));
    $password = (string)($body['password'] ?? '');
    $role = trim((string)($body['rol'] ?? 'clinicAdmin'));
    $clinicName = trim((string)($body['nombre_clinica'] ?? ''));
    $phone = trim((string)($body['telefono'] ?? ''));

    $allowedRoles = ['superAdmin', 'clinicAdmin', 'veterinarian', 'reception', 'assistant'];
    if (!in_array($role, $allowedRoles, true)) {
        $role = 'clinicAdmin';
    }
    if ($fullName === '' || $email === '' || strlen($password) < 6) {
        http_response_code(400);
        echo json_encode(['error' => 'Nombre, correo y contraseña (mínimo 6 caracteres) son obligatorios']);
        exit;
    }

    $chk = $pdo->prepare('SELECT id FROM perfiles_usuario WHERE LOWER(correo) = LOWER(:correo) LIMIT 1');
    $chk->execute([':correo' => $email]);
    if ($chk->fetch()) {
        http_response_code(409);
        echo json_encode(['error' => 'El correo ya está registrado']);
        exit;
    }

    if ($clinicName !== '') {
        $clinicaId = uuidV4();
        $insClinic = $pdo->prepare('INSERT INTO clinicas (id, nombre_clinica) VALUES (:id, :nombre)');
        $insClinic->execute([':id' => $clinicaId, ':nombre' => $clinicName]);
    } else {
        $clinicaId = '00000000-0000-0000-0000-000000000001';
        $pdo->exec("INSERT IGNORE INTO clinicas (id, nombre_clinica) VALUES ('00000000-0000-0000-0000-000000000001', 'Clínica Central VetET')");
    }

    $userId = uuidV4();
    $hash = password_hash($password, PASSWORD_BCRYPT);
    $insUser = $pdo->prepare(
        'INSERT INTO perfiles_usuario (id, clinica_id, rol, nombre_completo, correo, password_hash, telefono)
         VALUES (:id, :clinica_id, :rol, :nombre, :correo, :hash, :telefono)'
    );
    $insUser->execute([
        ':id' => $userId,
        ':clinica_id' => $clinicaId,
        ':rol' => $role,
        ':nombre' => $fullName,
        ':correo' => $email,
        ':hash' => $hash,
        ':telefono' => $phone !== '' ? $phone : null,
    ]);

    http_response_code(201);
    echo json_encode([
        'ok' => true,
        'user' => [
            'id' => $userId,
            'clinica_id' => $clinicaId,
            'rol' => $role,
            'nombre_completo' => $fullName,
            'correo' => $email,
            'telefono' => $phone !== '' ? $phone : null,
        ],
    ]);
    exit;
}

if ($action === 'auth_login' && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $body = readJsonBody();
    $email = strtolower(trim((string)($body['correo'] ?? '')));
    $password = (string)($body['password'] ?? '');
    if ($email === '' || $password === '') {
        http_response_code(400);
        echo json_encode(['error' => 'Correo y contraseña obligatorios']);
        exit;
    }

    $count = (int)$pdo->query('SELECT COUNT(*) FROM perfiles_usuario')->fetchColumn();
    if ($count === 0) {
        $defaultClinicId = '00000000-0000-0000-0000-000000000001';
        $pdo->exec("INSERT IGNORE INTO clinicas (id, nombre_clinica) VALUES ('00000000-0000-0000-0000-000000000001', 'Clínica Central VetET')");
        $seedHash = password_hash('VetET2026!', PASSWORD_BCRYPT);
        $seedStmt = $pdo->prepare(
            'INSERT INTO perfiles_usuario (id, clinica_id, rol, nombre_completo, correo, password_hash)
             VALUES (:id, :clinica_id, :rol, :nombre, :correo, :hash)'
        );
        $seedStmt->execute([
            ':id' => uuidV4(),
            ':clinica_id' => $defaultClinicId,
            ':rol' => 'superAdmin',
            ':nombre' => 'Administrador VetET',
            ':correo' => 'admin@vetet.app',
            ':hash' => $seedHash,
        ]);
    }

    $stmt = $pdo->prepare('SELECT id, clinica_id, rol, nombre_completo, correo, password_hash, telefono FROM perfiles_usuario WHERE LOWER(correo) = LOWER(:correo) LIMIT 1');
    $stmt->execute([':correo' => $email]);
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$user || !password_verify($password, (string)($user['password_hash'] ?? ''))) {
        http_response_code(401);
        echo json_encode(['error' => 'Credenciales inválidas']);
        exit;
    }

    unset($user['password_hash']);
    echo json_encode(['ok' => true, 'user' => $user]);
    exit;
}

if ($action === 'animales') {
    if ($_SERVER['REQUEST_METHOD'] === 'GET') {
        $tutorId = trim((string)($_GET['tutor_id'] ?? ''));
        if ($tutorId !== '') {
            $stmt = $pdo->prepare('SELECT id, clinica_id, tutor_id, nombre, especie, raza, sexo, edad_texto, peso_actual, caracteristicas, foto_url, fecha_ingreso, fecha_ultimo_tratamiento, created_at FROM animales WHERE tutor_id = :tutor_id ORDER BY created_at DESC LIMIT 200');
            $stmt->execute([':tutor_id' => $tutorId]);
        } else {
            $stmt = $pdo->query('SELECT id, clinica_id, tutor_id, nombre, especie, raza, sexo, edad_texto, peso_actual, caracteristicas, foto_url, fecha_ingreso, fecha_ultimo_tratamiento, created_at FROM animales ORDER BY created_at DESC LIMIT 200');
        }
        echo json_encode(['items' => $stmt->fetchAll(PDO::FETCH_ASSOC)]);
        exit;
    }
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        $body = readJsonBody();
        $nombre = trim((string)($body['nombre'] ?? ''));
        $especie = trim((string)($body['especie'] ?? ''));
        if ($nombre === '' || $especie === '') {
            http_response_code(400);
            echo json_encode(['error' => 'nombre y especie son obligatorios']);
            exit;
        }
        $id = $body['id'] ?? uuidV4();
        $clinicaId = $body['clinica_id'] ?? '00000000-0000-0000-0000-000000000001';
        $tutorId = $body['tutor_id'] ?? '00000000-0000-0000-0000-000000000001';
        $stmt = $pdo->prepare(
            'INSERT INTO animales (id, clinica_id, tutor_id, nombre, especie, raza, sexo, edad_texto, peso_actual, caracteristicas, foto_url, fecha_ingreso, fecha_ultimo_tratamiento)
             VALUES (:id, :clinica_id, :tutor_id, :nombre, :especie, :raza, :sexo, :edad_texto, :peso_actual, :caracteristicas, :foto_url, COALESCE(:fecha_ingreso, CURDATE()), :fecha_ultimo_tratamiento)'
        );
        $stmt->execute([
            ':id' => $id,
            ':clinica_id' => $clinicaId,
            ':tutor_id' => $tutorId,
            ':nombre' => $nombre,
            ':especie' => $especie,
            ':raza' => $body['raza'] ?? null,
            ':sexo' => $body['sexo'] ?? null,
            ':edad_texto' => $body['edad_texto'] ?? null,
            ':peso_actual' => $body['peso_actual'] ?? null,
            ':caracteristicas' => $body['caracteristicas'] ?? null,
            ':foto_url' => $body['foto_url'] ?? null,
            ':fecha_ingreso' => $body['fecha_ingreso'] ?? null,
            ':fecha_ultimo_tratamiento' => $body['fecha_ultimo_tratamiento'] ?? null,
        ]);
        http_response_code(201);
        echo json_encode(['ok' => true, 'id' => $id]);
        exit;
    }
}

http_response_code(404);
echo json_encode(['error' => 'Acción no soportada']);
