<?php

// Run from the backend root. No HTTP requests, application boot or migrations.
use App\Utils\MasarCheckout;
use Illuminate\Broadcasting\BroadcastServiceProvider;
use Illuminate\Database\MySqlConnection;
use Illuminate\Filesystem\FilesystemServiceProvider;
use Illuminate\Foundation\Bootstrap\LoadConfiguration;
use Illuminate\Foundation\Bootstrap\LoadEnvironmentVariables;
use Illuminate\Support\ConfigurationUrlParser;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Facade;

if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}

ini_set('display_errors', '0');
ini_set('log_errors', '0');
$error = 'Run from the Laravel backend folder with Composer dependencies installed.';
try {
    require getcwd().'/vendor/autoload.php';
    $app = require getcwd().'/bootstrap/app.php';
    $app->register(FilesystemServiceProvider::class);
    $error = 'Cannot load Laravel settings. Check .env and the configuration cache.';
    // Laravel normally prints the offending line on a malformed .env.
    (new class extends LoadEnvironmentVariables {
        protected function writeErrorAndDie($e): never { throw $e; }
    })->bootstrap($app);
    (new LoadConfiguration())->bootstrap($app);

    $error = 'Expected one local MySQL connection to delivery_system. Check DB_HOST, DB_DATABASE, DATABASE_URL and cached config.';
    $database = $app['config']->get('database');
    $db = (new ConfigurationUrlParser())->parseConfiguration($database['connections'][$database['default']]);
    $port = filter_var($db['port'] ?? 3306, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1, 'max_range' => 65535]]);
    if (!in_array($db['driver'] ?? null, ['mysql', 'mariadb'], true)
        || !in_array($db['host'] ?? null, ['127.0.0.1', 'localhost'], true)
        || ($db['database'] ?? null) !== 'delivery_system' || !$port
        || isset($db['read']) || isset($db['write']) || !empty($db['unix_socket'])
        || !empty($db['prefix'])) {
        throw new RuntimeException();
    }

    $booking = $app['config']->get('masar_checkout.accept_requests') === true;
    if (in_array('--require-booking', $argv, true)) {
        $error = 'Local launch requires uncached Laravel settings, booking enabled and the file cache. Check backend main.';
        if ($app->configurationIsCached() || !$booking
            || $app['config']->get('cache.default') !== 'file'
            || $app['config']->get('cache.stores.file.driver') !== 'file') {
            throw new RuntimeException();
        }
    }

    $error = 'Local POST api/v1/masar/shipments/quotes missing. Check backend main and the Laravel route cache.';
    Facade::setFacadeApplication($app);
    if ($app->routesAreCached()) {
        require $app->getCachedRoutesPath();
    } else {
        $app->register(BroadcastServiceProvider::class);
        $app['router']->prefix('api')->group($app->basePath('routes/api.php'));
    }
    $routes = $app['router']->getRoutes();
    $routes->refreshNameLookups();
    $route = $routes->getByName('masar.quotes');
    if ($route?->uri() !== 'api/v1/masar/shipments/quotes' || !in_array('POST', $route->methods(), true)) {
        throw new RuntimeException();
    }

    $error = 'Cannot open local delivery_system. Check MySQL, pdo_mysql, the port and login credentials.';
    $pdo = new PDO("mysql:host={$db['host']};port=$port;dbname=delivery_system;charset=utf8mb4", $db['username'], $db['password']);
    $error = 'Cannot read rates. Check masar_rates, delivery_companies and branches against backend main.';
    $pdo->exec('START TRANSACTION READ ONLY');
    DB::swap(new MySqlConnection($pdo, 'delivery_system'));
    // Reuse the actual quote rules, including duplicate and branch exclusions.
    $rates = (new class {
        use MasarCheckout { flatRates as public eligibleRates; }
    })->eligibleRates();
    $home = $rates->filter(fn ($rate) => $rate->branch_id === null)->count();
    $branch = $rates->count() - $home;
    $pdo->exec('ROLLBACK');

    echo "Local delivery_system has $home home and $branch branch rates.", PHP_EOL;
    echo $booking
        ? 'Local booking requests are enabled.' : 'Local booking requests are disabled. Rates are for comparison only.', PHP_EOL;
    if (!$home && !$branch) {
        $error = 'No eligible rates. Check active OM carriers, active rates, service, ETA, prices and duplicate options.';
        throw new RuntimeException();
    }
    if (!$home) {
        echo 'For branch pickup, select a branch with active rates. Home delivery needs a rate with a NULL branch_id.', PHP_EOL;
    }
} catch (Throwable) {
    fwrite(STDERR, $error.PHP_EOL);
    exit(1);
}
