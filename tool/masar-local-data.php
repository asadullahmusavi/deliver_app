<?php

// Called from the Laravel project root. Both operations require an explicit flag.
if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}

ini_set('display_errors', '0');
ini_set('log_errors', '0');
const ARCHIVE = 'delivery_before_b9e84b2d4f16';

function checkLocalSchema(PDO $db): void
{
    $required = [
        'delivery_companies' => 'id name country status pickup_type price_per_order standard_time vip_price_per_order vip_time',
        'branches' => 'id name city iso status',
        'shipments' => 'id user_id delivery_company_id delivery_method delivery_picked_up_method customer_payment_id tp_remarks product_details branch_id',
        'customer_payments' => 'id user_id status donation requested_at',
        'users' => 'id code parent_code reward_points free_shipments',
    ];
    $missing = [];
    foreach ($required as $table => $columns) {
        $available = $db->query("SELECT COLUMN_NAME FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = '$table'")->fetchAll(PDO::FETCH_COLUMN);
        foreach (array_diff(explode(' ', $columns), $available) as $field) {
            $missing[] = "$table.$field";
        }
    }
    if ($missing) {
        fwrite(STDERR, 'Missing fields: '.implode(', ', $missing).PHP_EOL);
        throw new RuntimeException();
    }
    if ((int) $db->query("SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()
            AND TABLE_NAME IN ('users','delivery_companies') AND ENGINE = 'InnoDB'")->fetchColumn() !== 2) {
        fwrite(STDERR, "The local update requires transactional users and delivery_companies tables.\n");
        throw new RuntimeException();
    }
}

// Keep the exact set of methods. Never expand a single service or discard an unknown value.
function pickupMethods(?string $value): ?array
{
    $value = trim((string) $value);
    $items = json_decode($value);
    if (json_last_error() !== JSON_ERROR_NONE) {
        if (str_starts_with($value, '[') && str_ends_with($value, ']')) {
            $value = substr($value, 1, -1);
        }
        $items = explode(',', $value);
    }
    if (is_string($items)) {
        $items = [$items];
    }
    if (!is_array($items) || !$items) {
        return null;
    }
    $methods = [];
    foreach ($items as $item) {
        if (!is_string($item)) {
            return null;
        }
        $method = strtolower(trim($item, " \r\n\t'\""));
        if ($method === 'branch_pickup') {
            $method = 'branch_picked_up';
        }
        if (!in_array($method, ['home_delivery', 'branch_picked_up'], true)) {
            return null;
        }
        $methods[$method] = true;
    }
    return array_keys($methods);
}

function updateMasarData(PDO $db): void
{
    $db->beginTransaction();
    $companies = $db->query("SELECT id, status, pickup_type, price_per_order, standard_time, vip_price_per_order, vip_time
        FROM delivery_companies WHERE country = 'OM' ORDER BY id FOR UPDATE")->fetchAll(PDO::FETCH_ASSOC);
    $update = $db->prepare('UPDATE delivery_companies SET pickup_type = ? WHERE id = ?');
    $changed = 0;
    foreach ($companies as $company) {
        $methods = pickupMethods($company['pickup_type']);
        if (!$methods) {
            echo "Company {$company['id']} has an empty or unknown pickup_type. Left unchanged.\n";
        } elseif (json_decode($company['pickup_type']) !== $methods) {
            $update->execute([json_encode($methods, JSON_THROW_ON_ERROR), $company['id']]);
            $changed += $update->rowCount();
        }
        if ($company['status'] === 'active') {
            foreach (['standard' => 'price_per_order', 'vip' => 'vip_price_per_order'] as $service => $column) {
                if (!preg_match('/^\d{1,8}(?:\.\d{1,2}0?)?$/D', (string) $company[$column])
                    || (int) $company[$service.'_time'] < 1) {
                    echo "Company {$company['id']} needs a valid $service price and time. Left unchanged.\n";
                }
            }
        }
    }

    // Avoid assigning a new code to a pre-existing referral, even an orphaned one.
    $blank = $db->query("SELECT id FROM users WHERE code IS NULL OR TRIM(code) = '' ORDER BY id FOR UPDATE")
        ->fetchAll(PDO::FETCH_COLUMN);
    $inUse = $db->prepare('SELECT 1 FROM users WHERE code = ? OR parent_code = ? LIMIT 1');
    $assign = $db->prepare('UPDATE users SET code = ? WHERE id = ?');
    foreach ($blank as $id) {
        do {
            $code = bin2hex(random_bytes(4));
            $inUse->execute([$code, $code]);
        } while ($inUse->fetchColumn());
        $assign->execute([$code, $id]);
    }
    $db->commit();
    echo "Updated $changed pickup settings and ".count($blank)." blank user codes in delivery_system.\n";
}

function checkArchiveLinks(PDO $db): void
{
    $query = $db->prepare('SELECT 1 FROM information_schema.KEY_COLUMN_USAGE
        WHERE TABLE_SCHEMA <> REFERENCED_TABLE_SCHEMA AND (TABLE_SCHEMA = ? OR REFERENCED_TABLE_SCHEMA = ?) LIMIT 1');
    $query->execute([ARCHIVE, ARCHIVE]);
    if ($query->fetchColumn()) {
        fwrite(STDERR, "Archive linked to another database by a foreign key. Kept both databases.\n");
        throw new RuntimeException();
    }
}

function dumpTool(): string
{
    $dirs = [dirname(PHP_BINARY, 2).'/mysql/bin', 'C:/xampp/mysql/bin', 'D:/xampp/mysql/bin',
        ...explode(PATH_SEPARATOR, (string) getenv('PATH'))];
    foreach ($dirs as $dir) {
        if (!$dir || !is_dir($dir)) {
            continue;
        }
        foreach (['mysqldump', 'mariadb-dump'] as $tool) {
            $path = $dir.'/'.$tool.(PHP_OS_FAMILY === 'Windows' ? '.exe' : '');
            if (is_file($path) && is_executable($path)) {
                return $path;
            }
        }
    }
    fwrite(STDERR, "Add the MySQL or MariaDB bin folder to PATH before removing the archive.\n");
    throw new RuntimeException();
}

function archiveBackup(PDO $db, int $port, string $login, string $password): string
{
    $base = getenv('LOCALAPPDATA');
    if (!$base || !is_dir($base) || str_starts_with($base, '\\\\') || !realpath($base)) {
        throw new RuntimeException();
    }
    $base = realpath($base);
    $dir = $base.DIRECTORY_SEPARATOR.'Masar'.DIRECTORY_SEPARATOR.'Backups';
    foreach ([getcwd(), dirname(__DIR__)] as $project) {
        if (str_starts_with(strtolower($dir.DIRECTORY_SEPARATOR), strtolower($project.DIRECTORY_SEPARATOR))) {
            throw new RuntimeException();
        }
    }
    if (preg_match('~/(?:htdocs|wwwroot|public_html)/~i', str_replace('\\', '/', $dir))
        || (!is_dir($dir) && !mkdir($dir, 0700, true)) || realpath($dir) !== $dir) {
        throw new RuntimeException();
    }
    $path = $dir.DIRECTORY_SEPARATOR.ARCHIVE.'-'.date('Ymd-His').'-'.bin2hex(random_bytes(5)).'.sql';
    $args = [dumpTool(), '--no-defaults', '--host=127.0.0.1', '--protocol=TCP', "--port=$port", "--user=$login",
        '--single-transaction', '--skip-lock-tables', '--skip-extended-insert', '--hex-blob',
        '--triggers', '--routines', '--events', '--databases', ARCHIVE];
    // Give the dump tool its password through the child environment only.
    $env = ['MYSQL_PWD' => $password] + array_intersect_key(getenv(), array_flip(['SystemRoot', 'SYSTEMROOT', 'TEMP', 'TMP', 'PATH']));
    $stream = fopen($path.'.part', 'x+b');
    if (!$stream) {
        throw new RuntimeException();
    }
    try {
        $process = proc_open($args, [['pipe', 'r'], $stream, ['pipe', 'w']], $pipes, null, $env, ['bypass_shell' => true]);
        if (!is_resource($process)) {
            throw new RuntimeException();
        }
        fclose($pipes[0]);
        stream_get_contents($pipes[2]);
        fclose($pipes[2]);
        if (proc_close($process) !== 0 || !fsync($stream) || !rewind($stream)) {
            throw new RuntimeException();
        }
        // A complete dump must select this database, contain each table and match every row count.
        $selected = false;
        $counts = [];
        $last = '';
        while (($line = fgets($stream)) !== false) {
            $last = trim($line);
            if ($last === 'USE `'.ARCHIVE.'`;') {
                $selected = true;
            } elseif (preg_match('/^CREATE TABLE `([^`]+)` /', $line, $match)) {
                $counts[$match[1]] = 0;
            } elseif (preg_match('/^INSERT INTO `([^`]+)` /', $line, $match) && isset($counts[$match[1]])) {
                $counts[$match[1]]++;
            }
        }
        if (!$selected || !str_starts_with($last, '-- Dump completed on ')) {
            throw new RuntimeException();
        }
        $tables = $db->query("SELECT TABLE_NAME FROM information_schema.TABLES
            WHERE TABLE_SCHEMA = '".ARCHIVE."' AND TABLE_TYPE = 'BASE TABLE'")->fetchAll(PDO::FETCH_COLUMN);
        foreach ($tables as $table) {
            $name = str_replace('`', '``', $table);
            $rows = $db->query('SELECT COUNT(*) FROM `'.ARCHIVE.'`.`'.$name.'`')->fetchColumn();
            if (($counts[$table] ?? null) !== (int) $rows) {
                throw new RuntimeException();
            }
        }
    } finally {
        fclose($stream);
    }
    if (!rename($path.'.part', $path)) {
        throw new RuntimeException();
    }
    return $path;
}

$error = 'Run from the Laravel backend with --update or --remove-archive.';
try {
    $flags = array_slice($argv, 1);
    if (!$flags || array_diff($flags, ['--update', '--remove-archive']) || !is_file('artisan')) {
        throw new RuntimeException();
    }
    require getcwd().'/vendor/autoload.php';
    $error = 'Expected APP_ENV=local and a local MySQL delivery_system in the Laravel .env. Check DB_HOST, DB_PORT and database URL overrides.';
    $env = Dotenv\Dotenv::createArrayBacked(getcwd())->load();
    $port = filter_var($env['DB_PORT'] ?? 3306, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1, 'max_range' => 65535]]);
    if (($env['APP_ENV'] ?? '') !== 'local' || ($env['DB_CONNECTION'] ?? '') !== 'mysql'
        || !in_array($env['DB_HOST'] ?? '', ['127.0.0.1', 'localhost'], true)
        || ($env['DB_DATABASE'] ?? '') !== 'delivery_system' || !$port || empty($env['DB_USERNAME'])
        || !empty($env['DATABASE_URL']) || !empty($env['DB_URL']) || !empty($env['DB_SOCKET'])) {
        throw new RuntimeException();
    }
    foreach (['APP_ENV', 'DB_CONNECTION', 'DB_HOST', 'DB_PORT', 'DB_DATABASE', 'DB_USERNAME', 'DB_PASSWORD', 'DATABASE_URL', 'DB_URL', 'DB_SOCKET'] as $key) {
        if (getenv($key) !== false && getenv($key) !== ($env[$key] ?? '')) {
            throw new RuntimeException();
        }
    }
    $error = "Cannot open local delivery_system on port $port. Check PHP pdo_mysql, MySQL and .env.";
    $db = new PDO("mysql:host=127.0.0.1;port=$port;dbname=delivery_system;charset=utf8mb4",
        $env['DB_USERNAME'], $env['DB_PASSWORD'] ?? '', [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
    if (!$db->query("SELECT DATABASE() = 'delivery_system' AND @@port = $port AND @@foreign_key_checks = 1")->fetchColumn()) {
        throw new RuntimeException();
    }
    $error = 'Check the existing local schema. No migrations were run.';
    checkLocalSchema($db);
    if (in_array('--update', $flags, true)) {
        $error = 'The local Masar update failed. Check the company pickup settings and users.code.';
        $db->exec("SET SESSION sql_mode = 'STRICT_ALL_TABLES'");
        updateMasarData($db);
    }
    if (in_array('--remove-archive', $flags, true)) {
        $error = 'Archive backup or verification failed. No DROP was issued. Check LOCALAPPDATA, MySQL permissions and mysqldump.';
        $exists = $db->prepare('SELECT 1 FROM information_schema.SCHEMATA WHERE SCHEMA_NAME = ?');
        $exists->execute([ARCHIVE]);
        if ($exists->fetchColumn()) {
            checkArchiveLinks($db);
            $backup = archiveBackup($db, $port, $env['DB_USERNAME'], $env['DB_PASSWORD'] ?? '');
            echo "Verified archive backup at $backup\n";
            checkArchiveLinks($db);
            $error = 'Archive deletion could not be verified. Check MySQL and the saved backup.';
            $db->exec('DROP DATABASE `delivery_before_b9e84b2d4f16`');
            $exists->execute([ARCHIVE]);
            if ($exists->fetchColumn()) {
                throw new RuntimeException();
            }
            echo 'Removed '.ARCHIVE.PHP_EOL;
        } else {
            echo 'No visible '.ARCHIVE." archive on this server. Skipping.\n";
        }
    }
} catch (Throwable) {
    if (isset($db) && $db->inTransaction()) {
        $db->rollBack();
    }
    fwrite(STDERR, $error.PHP_EOL);
    exit(1);
}
