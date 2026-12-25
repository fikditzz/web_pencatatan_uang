<?php

ini_set('display_errors', '0');
ini_set('display_startup_errors', '0');
ini_set('log_errors', '1');
error_reporting(E_ALL);

const BATAS_NOMINAL = 9000000000000000;
const BATAS_ID = 4294967295;

final class ApiException extends RuntimeException
{
    public $status;
    public $allow;

    public function __construct(int $status, string $message, ?string $allow = null)
    {
        parent::__construct($message);
        $this->status = $status;
        $this->allow = $allow;
    }
}

function mulai_sesi(): void
{
    if (session_status() === PHP_SESSION_ACTIVE) {
        return;
    }

    $https = (!empty($_SERVER['HTTPS']) && strtolower((string) $_SERVER['HTTPS']) !== 'off')
        || (isset($_SERVER['SERVER_PORT']) && (int) $_SERVER['SERVER_PORT'] === 443);

    ini_set('session.use_strict_mode', '1');
    ini_set('session.use_only_cookies', '1');
    ini_set('session.cookie_httponly', '1');

    session_name('PENCATATAN_UANG_SESI');
    session_set_cookie_params([
        'lifetime' => 0,
        'path' => '/',
        'domain' => '',
        'secure' => $https,
        'httponly' => true,
        'samesite' => 'Lax',
    ]);

    session_start();
}

function akhiri_sesi(): void
{
    $_SESSION = [];

    if (ini_get('session.use_cookies')) {
        $params = session_get_cookie_params();
        setcookie(session_name(), '', [
            'expires' => time() - 42000,
            'path' => $params['path'] !== '' ? $params['path'] : '/',
            'domain' => (string) ($params['domain'] ?? ''),
            'secure' => (bool) ($params['secure'] ?? false),
            'httponly' => (bool) ($params['httponly'] ?? true),
            'samesite' => (string) ($params['samesite'] ?? 'Lax'),
        ]);
    }

    session_destroy();
}

function header_json(): void
{
    header('Content-Type: application/json; charset=UTF-8');
    header('X-Content-Type-Options: nosniff');
    header('Cache-Control: no-store, no-cache, must-revalidate');
    header('Pragma: no-cache');
}

function kirim_json(int $status, array $payload): void
{
    http_response_code($status);
    $json = json_encode(
        $payload,
        JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_INVALID_UTF8_SUBSTITUTE
    );

    if ($json === false) {
        http_response_code(500);
        $json = '{"status":"error","message":"Terjadi kesalahan pada server. Silakan coba lagi."}';
    }

    echo $json;
    exit;
}

function kirim_error(int $status, string $message): void
{
    kirim_json($status, ['status' => 'error', 'message' => $message]);
}

function jalankan_api(callable $handler): void
{
    header_json();
    mulai_sesi();

    try {
        $handler();
    } catch (ApiException $e) {
        if ($e->allow !== null) {
            header('Allow: ' . $e->allow);
        }
        kirim_error($e->status, $e->getMessage());
    } catch (Throwable $e) {
        error_log(sprintf(
            '[web_pencatatan_uang] %s: %s di %s:%d',
            get_class($e),
            $e->getMessage(),
            $e->getFile(),
            $e->getLine()
        ));
        kirim_error(500, 'Terjadi kesalahan pada server. Silakan coba lagi.');
    }
}

function wajib_metode(string $metode): void
{
    $metode = strtoupper($metode);
    $aktual = strtoupper((string) ($_SERVER['REQUEST_METHOD'] ?? 'GET'));

    if ($aktual !== $metode) {
        throw new ApiException(405, 'Metode HTTP tidak diizinkan. Gunakan ' . $metode . '.', $metode);
    }
}

function wajib_login(): int
{
    $userId = $_SESSION['user_id'] ?? null;

    if (!is_int($userId) || $userId < 1) {
        throw new ApiException(401, 'Silakan masuk terlebih dahulu.');
    }

    return $userId;
}

function baca_body_json(): array
{
    $contentType = (string) ($_SERVER['CONTENT_TYPE'] ?? $_SERVER['HTTP_CONTENT_TYPE'] ?? '');
    $mime = strtolower(trim(explode(';', $contentType)[0]));

    if ($mime !== 'application/json') {
        throw new ApiException(400, 'Content-Type harus application/json.');
    }

    $mentah = file_get_contents('php://input');
    if ($mentah === false || trim($mentah) === '' || !preg_match('/^\s*\{/', $mentah)) {
        throw new ApiException(400, 'Body JSON tidak valid. Gunakan objek JSON.');
    }

    $data = json_decode($mentah, true);
    if (json_last_error() !== JSON_ERROR_NONE || !is_array($data)) {
        throw new ApiException(400, 'Body JSON tidak valid. Gunakan objek JSON.');
    }

    return $data;
}

function validasi_teks(array $data, string $key, string $label, int $min, int $max): string
{
    $nilai = $data[$key] ?? null;
    if (!is_string($nilai)) {
        throw new ApiException(400, $label . ' wajib diisi.');
    }

    $nilai = trim($nilai);
    $panjang = function_exists('mb_strlen') ? mb_strlen($nilai, 'UTF-8') : strlen($nilai);

    if ($panjang < $min) {
        throw new ApiException(400, $min <= 1 ? $label . ' wajib diisi.' : $label . ' minimal ' . $min . ' karakter.');
    }

    if ($panjang > $max) {
        throw new ApiException(400, $label . ' maksimal ' . $max . ' karakter.');
    }

    return $nilai;
}

function validasi_bulat_positif(array $data, string $key, string $label, int $maks = BATAS_NOMINAL): int
{
    $nilai = $data[$key] ?? null;
    if (!is_int($nilai) || $nilai < 1) {
        throw new ApiException(400, $label . ' harus bilangan bulat lebih dari 0.');
    }

    if ($nilai > $maks) {
        throw new ApiException(400, $label . ' terlalu besar.');
    }

    return $nilai;
}

function validasi_id(array $data, string $key, string $label): int
{
    return validasi_bulat_positif($data, $key, $label, BATAS_ID);
}

function tanggal_valid(string $nilai): bool
{
    if (!preg_match('/^(\d{4})-(\d{2})-(\d{2})$/', $nilai, $m)) {
        return false;
    }

    $tahun = (int) $m[1];
    return $tahun >= 1000 && $tahun <= 9999 && checkdate((int) $m[2], (int) $m[3], $tahun);
}

function validasi_tanggal(array $data, string $key, string $label): string
{
    $nilai = $data[$key] ?? null;
    if ($nilai === null || $nilai === '') {
        throw new ApiException(400, $label . ' wajib diisi.');
    }

    if (!is_string($nilai) || !tanggal_valid($nilai)) {
        throw new ApiException(400, $label . ' harus menggunakan format YYYY-MM-DD yang valid.');
    }

    return $nilai;
}

function validasi_email(array $data, string $key = 'email'): string
{
    $nilai = $data[$key] ?? null;
    if (!is_string($nilai)) {
        throw new ApiException(400, 'Masukkan alamat email yang valid.');
    }

    $nilai = strtolower(trim($nilai));
    if ($nilai === '' || strlen($nilai) > 150 || filter_var($nilai, FILTER_VALIDATE_EMAIL) === false) {
        throw new ApiException(400, 'Masukkan alamat email yang valid.');
    }

    return $nilai;
}

function validasi_jenis(array $data): string
{
    $jenis = $data['jenis'] ?? null;
    if (!is_string($jenis) || !in_array($jenis, ['pemasukan', 'pengeluaran'], true)) {
        throw new ApiException(400, 'Jenis transaksi harus pemasukan atau pengeluaran.');
    }

    return $jenis;
}

function kategori_ada(PDO $pdo, int $kategoriId): bool
{
    $stmt = $pdo->prepare('SELECT id FROM kategori WHERE id = ? LIMIT 1');
    $stmt->execute([$kategoriId]);

    return $stmt->fetchColumn() !== false;
}

function validasi_query_id($nilai, string $nama): int
{
    if (!is_string($nilai) || !preg_match('/^[0-9]{1,10}$/', $nilai)) {
        throw new ApiException(400, 'Parameter ' . $nama . ' tidak valid.');
    }

    $angka = (int) $nilai;
    if ($angka < 1 || $angka > BATAS_ID) {
        throw new ApiException(400, 'Parameter ' . $nama . ' tidak valid.');
    }

    return $angka;
}

function validasi_query_tanggal($nilai, string $nama): ?string
{
    if ($nilai === null || $nilai === '') {
        return null;
    }

    if (!is_string($nilai) || !tanggal_valid($nilai)) {
        throw new ApiException(400, 'Parameter ' . $nama . ' harus berformat YYYY-MM-DD yang valid.');
    }

    return $nilai;
}
