<?php

/*
| Entry point Laravel untuk Vercel (runtime komunitas vercel-php).
| Semua request diarahkan ke file ini oleh vercel.json, lalu diteruskan
| ke front controller Laravel (public/index.php).
|
| Filesystem Vercel bersifat read-only kecuali /tmp, sehingga folder
| storage yang dibutuhkan Laravel dibuat di /tmp.
*/

foreach (['/tmp/storage/framework/views', '/tmp/storage/framework/cache', '/tmp/storage/logs'] as $dir) {
    if (! is_dir($dir)) {
        mkdir($dir, 0755, true);
    }
}

// Entry point fisik ada di /api/index.php. Tanpa baris di bawah, Laravel
// menganggap "/api" sebagai base path sehingga /api/catatan terbaca /catatan.
$_SERVER['SCRIPT_NAME'] = '/index.php';
$_SERVER['PHP_SELF'] = '/index.php';
$_SERVER['SCRIPT_FILENAME'] = __DIR__.'/../public/index.php';

require __DIR__.'/../public/index.php';
