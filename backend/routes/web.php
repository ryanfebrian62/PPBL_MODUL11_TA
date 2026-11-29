<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return response()->json([
        'app' => 'DailyNote API',
        'status' => 'running',
        'endpoint' => url('/api/catatan'),
    ]);
});
